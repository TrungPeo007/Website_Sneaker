package com.polysneaker.polysneaker.service.products;

import com.polysneaker.polysneaker.dto.ProductForm;
import com.polysneaker.polysneaker.entity.Category;
import com.polysneaker.polysneaker.entity.Product;
import com.polysneaker.polysneaker.entity.ProductDetail;
import com.polysneaker.polysneaker.repository.CategoryRepository;
import com.polysneaker.polysneaker.repository.ProductRepository;
import org.springframework.data.domain.PageRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

@Service
public class ProductService {

    private static final int MAX_GALLERY = 10; // [ẢNH PHỤ]

    private final ProductRepository productRepository;
    private final CategoryRepository categoryRepository;
    private final JdbcTemplate jdbcTemplate;

    public ProductService(ProductRepository productRepository,
            CategoryRepository categoryRepository,
            JdbcTemplate jdbcTemplate) {
        this.productRepository = productRepository;
        this.categoryRepository = categoryRepository;
        this.jdbcTemplate = jdbcTemplate;
    }

    // ---------- Đọc ----------
    @Transactional(readOnly = true)
    public List<Product> findAllForAdmin() {
        return productRepository.findAllForAdmin();
    }

    /** ProductId -> {branchQty: tồn các chi nhánh, avgCost: giá vốn bình quân}. */
    @Transactional(readOnly = true)
    public Map<Integer, Map<String, Object>> findStockInfo() {
        String sql = """
                SELECT d.ProductId AS productId,
                       SUM(ISNULL(b.Qty, 0)) AS branchQty,
                       COALESCE(
                           ROUND(SUM(d.AvgCost * (d.StockQuantity + ISNULL(b.Qty, 0)))
                               / NULLIF(SUM(CASE WHEN d.AvgCost IS NOT NULL
                                                 THEN d.StockQuantity + ISNULL(b.Qty, 0) END), 0), 0),
                           ROUND(AVG(d.AvgCost), 0)) AS avgCost
                FROM dbo.ProductDetails d
                LEFT JOIN (SELECT ProductDetailId, SUM(Quantity) AS Qty
                           FROM dbo.BranchStocks GROUP BY ProductDetailId) b
                       ON b.ProductDetailId = d.ProductDetailId
                GROUP BY d.ProductId
                """;
        Map<Integer, Map<String, Object>> out = new HashMap<>();
        for (Map<String, Object> row : jdbcTemplate.queryForList(sql)) {
            out.put(((Number) row.get("productId")).intValue(), row);
        }
        return out;
    }

    @Transactional(readOnly = true)
    public List<Product> findHomeProducts(int limit) {
        return productRepository.findForHome(PageRequest.of(0, limit));
    }

    @Transactional(readOnly = true)
    public List<Product> findHomeByAudience(String audience) {
        return productRepository.findForHomeByAudience(audience, PageRequest.of(0, 12));
    }

    @Transactional(readOnly = true)
    public List<Category> findSelectableCategories() {
        return categoryRepository.findByParentIsNotNullAndActiveTrueOrderByNameAsc();
    }

    @Transactional(readOnly = true)
    public ProductForm toForm(Integer id) {
        Product p = productRepository.findDetailById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy sản phẩm"));

        ProductForm f = new ProductForm();
        f.setId(p.getId());
        f.setName(p.getName());
        f.setCategoryId(p.getCategory().getId());
        f.setMainImageUrl(p.getMainImageUrl());
        f.setSalePrice(p.getSalePrice());
        f.setAudience(p.getAudience());
        f.setActive(p.isActive());
        for (ProductDetail d : p.getDetails()) {
            if (!d.isActive())
                continue; // size đã ngừng bán
            f.getSizes().add(d.getSize());
            if (isBlank(f.getDescription()))
                f.setDescription(d.getDescription());
            if (isBlank(f.getMaterial()))
                f.setMaterial(d.getMaterial());
            if (isBlank(f.getSpecifications()))
                f.setSpecifications(d.getSpecifications());
        }
        f.setGalleryImages(loadGallery(p.getId(), p.getMainImageUrl()));
        return f;
    }

    // ---------- Kiểm tra dữ liệu ----------
    @Transactional(readOnly = true)
    public Map<String, String> validate(ProductForm f) {
        Map<String, String> errors = new LinkedHashMap<>();

        if (f.getName() == null || f.getName().isBlank()) {
            errors.put("name", "Vui lòng nhập tên sản phẩm.");
        } else if (f.getName().trim().length() > 200) {
            errors.put("name", "Tên sản phẩm tối đa 200 ký tự.");
        }
        if (f.getCategoryId() == null || !categoryRepository.existsById(f.getCategoryId())) {
            errors.put("categoryId", "Vui lòng chọn danh mục.");
        }
        if (f.getSalePrice() == null || f.getSalePrice().signum() < 0) {
            errors.put("salePrice", "Vui lòng nhập giá sản phẩm hợp lệ.");
        }
        if (!"ADULT".equals(f.getAudience()) && !"KIDS".equals(f.getAudience())) {
            errors.put("audience", "Vui lòng chọn đối tượng: người lớn hoặc trẻ em.");
        }
        if (f.getMaterial() != null && f.getMaterial().trim().length() > 500) {
            errors.put("material", "Chất liệu tối đa 500 ký tự.");
        }
        if (f.getSpecifications() != null && f.getSpecifications().length() > 20_000) {
            errors.put("specifications", "Thông số kỹ thuật quá dài (tối đa 20.000 ký tự).");
        }
        if (f.getGalleryImages() != null) {
            long count = f.getGalleryImages().stream().filter(s -> s != null && !s.isBlank()).count();
            if (count > MAX_GALLERY) {
                errors.put("galleryImages", "Chỉ được tối đa " + MAX_GALLERY + " ảnh phụ.");
            }
        }

        for (BigDecimal size : f.getSizes()) {
            if (size != null && (size.signum() <= 0 || size.compareTo(new BigDecimal("99.9")) > 0)) {
                errors.put("sizes", "Size phải lớn hơn 0 và nhỏ hơn 100.");
            }
        }
        Set<BigDecimal> wanted = wantedSizes(f);
        if (wanted.isEmpty()) {
            errors.put("sizes", "Vui lòng nhập ít nhất 1 size.");
        }

        // Không cho bỏ size còn hàng ở bất kỳ đâu
        if (f.getId() != null) {
            productRepository.findDetailById(f.getId()).ifPresent(p -> {
                for (ProductDetail d : p.getDetails()) {
                    if (d.isActive() && !wanted.contains(normalize(d.getSize()))
                            && d.getStockQuantity() + stockOutsideCentral(d.getId()) > 0) {
                        errors.put("sizes", "Size " + d.getSize().stripTrailingZeros().toPlainString()
                                + " còn hàng trong kho hoặc chi nhánh, chưa xóa được.");
                    }
                }
            });
        }
        return errors;
    }

    // ---------- Thêm / Sửa ----------
    @Transactional
    public void save(ProductForm f) {
        Product p = (f.getId() == null)
                ? new Product()
                : productRepository.findDetailById(f.getId())
                        .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy sản phẩm"));

        p.setName(f.getName().trim());
        p.setCategory(categoryRepository.getReferenceById(f.getCategoryId()));
        p.setMainImageUrl(blankToNull(f.getMainImageUrl()));
        p.setSalePrice(f.getSalePrice());
        p.setAudience(f.getAudience());
        p.setActive(f.isActive());

        Set<BigDecimal> wanted = wantedSizes(f);

        // Size bị bỏ: đã có lịch sử thì chỉ ngừng bán, chưa có thì xóa hẳn
        for (ProductDetail d : new ArrayList<>(p.getDetails())) {
            if (wanted.contains(normalize(d.getSize())))
                continue;
            if (hasHistory(d.getId())) {
                d.setActive(false);
            } else {
                p.getDetails().remove(d);
            }
        }

        String desc = blankToNull(f.getDescription());
        String material = blankToNull(f.getMaterial());
        String specs = blankToNull(f.getSpecifications());
        for (BigDecimal size : wanted) {
            ProductDetail detail = p.getDetails().stream()
                    .filter(d -> d.getSize().compareTo(size) == 0)
                    .findFirst()
                    .orElse(null);
            if (detail == null) {
                detail = new ProductDetail();
                detail.setProduct(p);
                detail.setSize(size);
                detail.setStockQuantity(0); // hàng vào kho bằng phiếu nhập
                p.getDetails().add(detail);
            }
            // size cũ: KHÔNG đụng tới tồn kho và số đã bán
            detail.setActive(true);
            detail.setDescription(desc);
            detail.setMaterial(material);
            detail.setSpecifications(specs);
        }

        Product saved = productRepository.save(p);
        replaceGallery(saved.getId(), f.getGalleryImages(), saved.getMainImageUrl());
    }

    // ---------- Xóa ----------
    @Transactional
    public void delete(Integer id) {
        productRepository.deleteById(id); // đã có lịch sử kho/đơn thì DB chặn, hãy ẩn sản phẩm
    }

    // ---------- Size ----------
    private static BigDecimal normalize(BigDecimal size) {
        return size.setScale(1, RoundingMode.HALF_UP);
    }

    private static Set<BigDecimal> wantedSizes(ProductForm f) {
        Set<BigDecimal> out = new LinkedHashSet<>();
        for (BigDecimal size : f.getSizes()) {
            if (size != null)
                out.add(normalize(size));
        }
        return out;
    }

    private int stockOutsideCentral(Integer detailId) {
        Integer n = jdbcTemplate.queryForObject("""
                SELECT ISNULL((SELECT SUM(Quantity) FROM dbo.BranchStocks WHERE ProductDetailId = ?), 0)
                     + ISNULL((SELECT SUM(td.Quantity) FROM dbo.StockTransferDetails td
                               JOIN dbo.StockTransfers t ON t.TransferId = td.TransferId
                               WHERE t.Status = 'IN_TRANSIT' AND td.ProductDetailId = ?), 0)
                """, Integer.class, detailId, detailId);
        return n == null ? 0 : n;
    }

    private boolean hasHistory(Integer detailId) {
        Integer n = jdbcTemplate.queryForObject("""
                SELECT CASE WHEN EXISTS (SELECT 1 FROM dbo.OrderDetails WHERE ProductDetailId = ?)
                              OR EXISTS (SELECT 1 FROM dbo.StockMovements WHERE ProductDetailId = ?)
                              OR EXISTS (SELECT 1 FROM dbo.StockReceiptDetails WHERE ProductDetailId = ?)
                              OR EXISTS (SELECT 1 FROM dbo.StockTransferDetails WHERE ProductDetailId = ?)
                              OR EXISTS (SELECT 1 FROM dbo.BranchStocks WHERE ProductDetailId = ?)
                            THEN 1 ELSE 0 END
                """, Integer.class, detailId, detailId, detailId, detailId, detailId);
        return n != null && n == 1;
    }

    // ---------- [ẢNH PHỤ] đọc / ghi bảng ProductImages ----------
    private List<String> loadGallery(Integer productId, String mainImage) {
        String main = mainImage == null ? "" : mainImage.trim();
        List<String> out = new ArrayList<>();
        List<String> rows = jdbcTemplate.queryForList(
                "SELECT ImageUrl FROM ProductImages WHERE ProductId = ? ORDER BY SortOrder, ImageId",
                String.class, productId);
        for (String u : rows) {
            if (u == null || u.isBlank())
                continue;
            String v = u.trim();
            if (!v.equals(main))
                out.add(v);
        }
        return out;
    }

    /** Ghi lại toàn bộ ảnh phụ theo đúng thứ tự trên form: xóa hết cũ rồi chèn lại. */
    private void replaceGallery(Integer productId, List<String> names, String mainImage) {
        jdbcTemplate.update("DELETE FROM ProductImages WHERE ProductId = ?", productId);
        if (names == null)
            return;

        Set<String> seen = new HashSet<>();
        if (mainImage != null && !mainImage.isBlank()) {
            seen.add(mainImage.trim());
        }
        int order = 1;
        for (String n : names) {
            if (n == null)
                continue;
            String v = n.trim();
            if (v.isEmpty() || v.length() > 500 || !seen.add(v))
                continue;
            jdbcTemplate.update(
                    "INSERT INTO ProductImages (ProductId, ImageUrl, SortOrder) VALUES (?, ?, ?)",
                    productId, v, order++);
        }
    }

    private static boolean isBlank(String s) {
        return s == null || s.isBlank();
    }

    private static String blankToNull(String s) {
        return (s == null || s.isBlank()) ? null : s.trim();
    }
}