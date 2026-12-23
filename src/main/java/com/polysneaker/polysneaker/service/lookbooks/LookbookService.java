package com.polysneaker.polysneaker.service.lookbooks;

import com.polysneaker.polysneaker.dto.LookbookDto;
import com.polysneaker.polysneaker.dto.LookbookForm;
import com.polysneaker.polysneaker.dto.LookbookHighlightDto;
import com.polysneaker.polysneaker.dto.LookbookItemForm;
import com.polysneaker.polysneaker.dto.LookbookPhotoDto;
import com.polysneaker.polysneaker.dto.LookbookProductDto;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowCallbackHandler;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.sql.Types;
import java.text.Normalizer;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.regex.Pattern;

/**
 * Bộ sưu tập (Lookbook): bảng Lookbooks + LookbookItems (ảnh) + LookbookProducts (sản phẩm)
 * + LookbookHighlights (điểm nổi bật). Cần chạy script SQL v17 trước.
 */
@Service
public class LookbookService {

    public static final int MAX_PHOTOS = 24;
    public static final int MAX_HIGHLIGHTS = 12;

    private static final Set<String> STATUSES = Set.of("DRAFT", "PUBLISHED", "ARCHIVED");
    private static final Pattern SLUG = Pattern.compile("^[a-z][a-z0-9]*(-[a-z0-9]+)*$");
    private static final DateTimeFormatter SHOW = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    // Nhãn sản phẩm tự tính. ĐỔI các số này cho KHỚP với Product.getBadge() của dự án.
    private static final int BEST_SELLER_MIN_SOLD = 20;
    private static final BigDecimal FAVORITE_MIN_RATING = new BigDecimal("4.5");
    private static final int FAVORITE_MIN_REVIEWS = 5;

    /** Điều kiện được phép công khai (khách thấy). */
    private static final String PUBLIC_COND = """
             l.IsActive = 1 AND l.Status = 'PUBLISHED'
             AND (l.PublishAt IS NULL OR l.PublishAt <= GETDATE())
             AND (l.UnpublishAt IS NULL OR l.UnpublishAt > GETDATE())
            """;

    private static final String LIST_SELECT = """
            SELECT l.LookbookId, l.Title, l.Slug, l.Description, l.ShortDescription, l.CoverImageUrl,
                   l.ReleaseLabel, l.IsFeatured, l.SortOrder, l.IsActive, l.Status, l.PublishAt, l.UnpublishAt,
                   (SELECT COUNT(*) FROM LookbookItems i WHERE i.LookbookId = l.LookbookId) AS PhotoCount,
                   (SELECT COUNT(*) FROM vw_LookbookProducts v WHERE v.LookbookId = l.LookbookId) AS ProductCount,
                   (SELECT TOP 1 i.ImageUrl FROM LookbookItems i WHERE i.LookbookId = l.LookbookId
                     ORDER BY i.SortOrder, i.LookbookItemId) AS FirstImage
            """;

    private static final String DETAIL_EXTRA = """
            , l.Introduction, l.Story, l.BannerImageUrl, l.VideoUrl, l.SeoTitle, l.SeoDescription, l.OgImageUrl
            """;

    private static final String FROM = " FROM Lookbooks l ";

    private static final String LIST_SQL = LIST_SELECT + FROM;
    private static final String DETAIL_SQL = LIST_SELECT + DETAIL_EXTRA + FROM;

    private final JdbcTemplate jdbc;

    public LookbookService(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    // =====================================================================
    // ĐỌC (admin + khách)
    // =====================================================================

    @Transactional(readOnly = true)
    public List<LookbookDto> findAllForAdmin() {
        return jdbc.query(LIST_SQL + " ORDER BY l.SortOrder, l.LookbookId", LookbookService::mapLookbook);
    }

    /** Danh sách cho khách: chỉ bộ sưu tập được phép công khai. */
    @Transactional(readOnly = true)
    public List<LookbookDto> findActive() {
        return jdbc.query(LIST_SQL + " WHERE " + PUBLIC_COND + " ORDER BY l.SortOrder, l.LookbookId",
                LookbookService::mapLookbook);
    }

    /** Chi tiết cho khách (đủ giới thiệu, câu chuyện, banner, video, SEO). Rỗng nếu chưa/không còn công khai. */
    @Transactional(readOnly = true)
    public Optional<LookbookDto> findPublicDetail(Integer id) {
        return jdbc.query(DETAIL_SQL + " WHERE " + PUBLIC_COND + " AND l.LookbookId = ?",
                LookbookService::mapDetail, id).stream().findFirst();
    }

    @Transactional(readOnly = true)
    public Optional<LookbookDto> findPublicDetailBySlug(String slug) {
        return jdbc.query(DETAIL_SQL + " WHERE " + PUBLIC_COND + " AND l.Slug = ?",
                LookbookService::mapDetail, slug).stream().findFirst();
    }

    /** Giữ tên cũ cho code đang gọi findActiveById. */
    @Transactional(readOnly = true)
    public Optional<LookbookDto> findActiveById(Integer id) {
        return findPublicDetail(id);
    }

    /** Các ảnh của bộ sưu tập kèm sản phẩm gắn vào (chỉ sản phẩm đang bán). */
    @Transactional(readOnly = true)
    public List<LookbookPhotoDto> photosOf(Integer lookbookId) {
        return jdbc.query("""
                SELECT i.LookbookItemId, i.ImageUrl, i.Caption, i.AltText,
                       p.ProductId, p.ProductName, p.SalePrice
                FROM LookbookItems i
                LEFT JOIN Products p ON p.ProductId = i.ProductId AND p.IsActive = 1
                WHERE i.LookbookId = ?
                ORDER BY i.SortOrder, i.LookbookItemId
                """, (rs, n) -> {
            LookbookPhotoDto d = new LookbookPhotoDto();
            d.setId(rs.getInt("LookbookItemId"));
            d.setImageUrl(rs.getString("ImageUrl"));
            d.setCaption(rs.getString("Caption"));
            d.setAltText(rs.getString("AltText"));
            int pid = rs.getInt("ProductId");
            if (!rs.wasNull()) {
                d.setProductId(pid);
                d.setProductName(rs.getString("ProductName"));
                d.setSalePrice(rs.getBigDecimal("SalePrice"));
            }
            return d;
        }, lookbookId);
    }

    /**
     * Sản phẩm thuộc bộ sưu tập = sản phẩm admin đã chọn + sản phẩm gắn trên ảnh (view vw_LookbookProducts),
     * chỉ sản phẩm đang bán, đúng thứ tự.
     */
    @Transactional(readOnly = true)
    public List<LookbookProductDto> productsOf(Integer lookbookId) {
        return jdbc.query("""
                SELECT v.ProductId, v.ProductName, v.MainImageUrl, v.SalePrice, v.Audience,
                       v.AvgRating, v.ReviewCount,
                       ISNULL((SELECT SUM(pd.SoldQuantity) FROM ProductDetails pd WHERE pd.ProductId = v.ProductId), 0) AS Sold
                FROM vw_LookbookProducts v
                WHERE v.LookbookId = ?
                ORDER BY v.SortOrder, v.ProductId
                """, (rs, n) -> {
            LookbookProductDto d = new LookbookProductDto();
            d.setProductId(rs.getInt("ProductId"));
            d.setProductName(rs.getString("ProductName"));
            d.setMainImageUrl(rs.getString("MainImageUrl"));
            d.setSalePrice(rs.getBigDecimal("SalePrice"));
            d.setAudience(rs.getString("Audience"));
            BigDecimal rating = rs.getBigDecimal("AvgRating");
            int reviews = rs.getInt("ReviewCount");
            d.setAvgRating(rating);
            d.setReviewCount(reviews);
            d.setBadge(badgeOf(rs.getInt("Sold"), rating, reviews));
            return d;
        }, lookbookId);
    }

    @Transactional(readOnly = true)
    public List<LookbookHighlightDto> highlightsOf(Integer lookbookId) {
        return jdbc.query("""
                SELECT Title, Description FROM LookbookHighlights
                WHERE LookbookId = ? ORDER BY SortOrder, HighlightId
                """, (rs, n) -> {
            LookbookHighlightDto h = new LookbookHighlightDto();
            h.setTitle(rs.getString("Title"));
            h.setDescription(rs.getString("Description"));
            return h;
        }, lookbookId);
    }

    /** Danh sách sản phẩm cho ô chọn ở form admin. */
    @Transactional(readOnly = true)
    public List<Map<String, Object>> productOptions() {
        return jdbc.queryForList("""
                SELECT ProductId AS id,
                       CASE WHEN IsActive = 1 THEN ProductName ELSE ProductName + N' (đang ẩn)' END AS name
                FROM Products ORDER BY ProductName
                """);
    }

    // =====================================================================
    // FORM ADMIN
    // =====================================================================

    @Transactional(readOnly = true)
    public LookbookForm toForm(Integer id) {
        List<LookbookForm> rows = jdbc.query("""
                SELECT LookbookId, Title, Slug, ShortDescription, Description, ReleaseLabel, IsFeatured, SortOrder,
                       Introduction, Story, CoverImageUrl, BannerImageUrl, OgImageUrl, VideoUrl,
                       Status, IsActive, PublishAt, UnpublishAt, SeoTitle, SeoDescription
                FROM Lookbooks WHERE LookbookId = ?
                """, (rs, n) -> {
            LookbookForm f = new LookbookForm();
            f.setId(rs.getInt("LookbookId"));
            f.setTitle(rs.getString("Title"));
            f.setSlug(rs.getString("Slug"));
            f.setShortDescription(rs.getString("ShortDescription"));
            f.setDescription(rs.getString("Description"));
            f.setReleaseLabel(rs.getString("ReleaseLabel"));
            f.setFeatured(rs.getBoolean("IsFeatured"));
            f.setSortOrder(rs.getInt("SortOrder"));
            f.setIntroduction(rs.getString("Introduction"));
            f.setStory(rs.getString("Story"));
            f.setCoverImageUrl(rs.getString("CoverImageUrl"));
            f.setBannerImageUrl(rs.getString("BannerImageUrl"));
            f.setOgImageUrl(rs.getString("OgImageUrl"));
            f.setVideoUrl(rs.getString("VideoUrl"));
            f.setStatus(rs.getString("Status"));
            f.setActive(rs.getBoolean("IsActive"));
            f.setPublishAt(toInput(rs.getTimestamp("PublishAt")));
            f.setUnpublishAt(toInput(rs.getTimestamp("UnpublishAt")));
            f.setSeoTitle(rs.getString("SeoTitle"));
            f.setSeoDescription(rs.getString("SeoDescription"));
            return f;
        }, id);
        if (rows.isEmpty()) {
            throw new IllegalArgumentException("Không tìm thấy bộ sưu tập");
        }
        LookbookForm form = rows.get(0);

        jdbc.query("""
                SELECT ImageUrl, Caption, AltText, ProductId FROM LookbookItems
                WHERE LookbookId = ? ORDER BY SortOrder, LookbookItemId
                """, (RowCallbackHandler) rs -> {
            LookbookItemForm it = new LookbookItemForm();
            it.setImageUrl(rs.getString("ImageUrl"));
            it.setCaption(rs.getString("Caption"));
            it.setAltText(rs.getString("AltText"));
            int pid = rs.getInt("ProductId");
            it.setProductId(rs.wasNull() ? null : pid);
            form.getItems().add(it);
        }, id);

        form.getProductIds().addAll(jdbc.queryForList(
                "SELECT ProductId FROM LookbookProducts WHERE LookbookId = ? ORDER BY SortOrder, ProductId",
                Integer.class, id));

        form.getHighlights().addAll(highlightsOf(id));
        return form;
    }

    @Transactional(readOnly = true)
    public Map<String, String> validate(LookbookForm f) {
        Map<String, String> errors = new LinkedHashMap<>();

        // ----- Tên -----
        String title = trim(f.getTitle());
        if (title.isEmpty()) {
            errors.put("title", "Vui lòng nhập tên bộ sưu tập.");
        } else if (title.length() > 150) {
            errors.put("title", "Tên bộ sưu tập tối đa 150 ký tự.");
        } else {
            Integer same = f.getId() == null
                    ? jdbc.queryForObject("SELECT COUNT(*) FROM Lookbooks WHERE Title = ?", Integer.class, title)
                    : jdbc.queryForObject("SELECT COUNT(*) FROM Lookbooks WHERE Title = ? AND LookbookId <> ?",
                            Integer.class, title, f.getId());
            if (same != null && same > 0) {
                errors.put("title", "Đã có bộ sưu tập tên \"" + title + "\", hãy đặt tên khác.");
            }
        }

        // ----- Slug (để trống thì tự tạo) -----
        String slug = trim(f.getSlug()).toLowerCase();
        if (!slug.isEmpty()) {
            if (slug.length() > 160 || !SLUG.matcher(slug).matches()) {
                errors.put("slug", "Slug chỉ gồm chữ thường không dấu, số, gạch ngang, và phải bắt đầu bằng chữ cái.");
            } else if (slugTaken(slug, f.getId())) {
                errors.put("slug", "Slug \"" + slug + "\" đã được dùng, hãy chọn slug khác.");
            }
        }

        // ----- Độ dài các trường chữ -----
        limit(errors, "shortDescription", f.getShortDescription(), 300, "Mô tả ngắn tối đa 300 ký tự.");
        limit(errors, "description", f.getDescription(), 1000, "Mô tả tối đa 1000 ký tự.");
        limit(errors, "releaseLabel", f.getReleaseLabel(), 60, "Mùa / thời gian tối đa 60 ký tự.");
        limit(errors, "introduction", f.getIntroduction(), 5000, "Giới thiệu tối đa 5000 ký tự.");
        limit(errors, "story", f.getStory(), 5000, "Câu chuyện tối đa 5000 ký tự.");
        limit(errors, "coverImageUrl", f.getCoverImageUrl(), 500, "Đường dẫn ảnh bìa quá dài.");
        limit(errors, "bannerImageUrl", f.getBannerImageUrl(), 500, "Đường dẫn ảnh banner quá dài.");
        limit(errors, "ogImageUrl", f.getOgImageUrl(), 500, "Đường dẫn ảnh chia sẻ quá dài.");
        limit(errors, "seoTitle", f.getSeoTitle(), 160, "SEO Title tối đa 160 ký tự.");
        limit(errors, "seoDescription", f.getSeoDescription(), 320, "SEO Description tối đa 320 ký tự.");

        if (f.getSortOrder() != null && (f.getSortOrder() < 0 || f.getSortOrder() > 9999)) {
            errors.put("sortOrder", "Thứ tự từ 0 đến 9999.");
        }

        // ----- Video -----
        String video = trim(f.getVideoUrl());
        if (!video.isEmpty()) {
            if (video.length() > 500) {
                errors.put("videoUrl", "Đường dẫn video tối đa 500 ký tự.");
            } else if (!video.regionMatches(true, 0, "http://", 0, 7) && !video.regionMatches(true, 0, "https://", 0, 8)) {
                errors.put("videoUrl", "Link video phải bắt đầu bằng http:// hoặc https://.");
            }
        }

        // ----- Xuất bản -----
        String status = trim(f.getStatus());
        if (!status.isEmpty() && !STATUSES.contains(status)) {
            errors.put("status", "Trạng thái không hợp lệ.");
        }
        try {
            LocalDateTime from = parseInput(f.getPublishAt());
            LocalDateTime to = parseInput(f.getUnpublishAt());
            if (from != null && to != null && !to.isAfter(from)) {
                errors.put("unpublishAt", "Thời gian kết thúc phải sau thời gian bắt đầu.");
            }
        } catch (DateTimeParseException e) {
            errors.put("publishAt", "Thời gian bắt đầu / kết thúc không đúng định dạng.");
        }

        // ----- Ảnh -----
        int photos = 0;
        for (LookbookItemForm it : f.getItems()) {
            if (it == null || it.getImageUrl() == null || it.getImageUrl().isBlank()) continue;
            photos++;
            if (it.getCaption() != null && it.getCaption().trim().length() > 300) {
                errors.put("caption", "Chú thích ảnh tối đa 300 ký tự.");
            }
            if (it.getAltText() != null && it.getAltText().trim().length() > 200) {
                errors.put("altText", "Alt text của ảnh tối đa 200 ký tự.");
            }
        }
        if (photos > MAX_PHOTOS) {
            errors.put("items", "Một bộ sưu tập tối đa " + MAX_PHOTOS + " ảnh.");
        }

        // ----- Điểm nổi bật -----
        int hl = 0;
        for (LookbookHighlightDto h : f.getHighlights()) {
            if (h == null || trim(h.getTitle()).isEmpty()) continue;
            hl++;
            if (trim(h.getTitle()).length() > 100) {
                errors.put("highlights", "Tiêu đề điểm nổi bật tối đa 100 ký tự.");
            }
            if (trim(h.getDescription()).length() > 300) {
                errors.put("highlights", "Mô tả điểm nổi bật tối đa 300 ký tự.");
            }
        }
        if (hl > MAX_HIGHLIGHTS) {
            errors.put("highlights", "Tối đa " + MAX_HIGHLIGHTS + " điểm nổi bật.");
        }
        return errors;
    }

    @Transactional
    public void save(LookbookForm f) {
        String title = f.getTitle().trim();
        String status = STATUSES.contains(trim(f.getStatus())) ? trim(f.getStatus()) : "DRAFT";
        boolean isActive = "PUBLISHED".equals(status);          // IsActive luôn khớp với Status
        int sort = f.getSortOrder() == null ? 0 : f.getSortOrder();

        String slugIn = trim(f.getSlug()).toLowerCase();
        String slug = slugIn.isEmpty() ? uniqueSlug(slugify(title), f.getId()) : slugIn;

        Timestamp publishAt = toTimestamp(parseInput(f.getPublishAt()));
        Timestamp unpublishAt = toTimestamp(parseInput(f.getUnpublishAt()));

        Object[] args = {
                title, slug, blankToNull(f.getDescription()), blankToNull(f.getShortDescription()),
                blankToNull(f.getIntroduction()), blankToNull(f.getStory()),
                blankToNull(f.getCoverImageUrl()), blankToNull(f.getBannerImageUrl()), blankToNull(f.getVideoUrl()),
                blankToNull(f.getReleaseLabel()), f.isFeatured(), sort, isActive, status,
                publishAt, unpublishAt,
                blankToNull(f.getSeoTitle()), blankToNull(f.getSeoDescription()), blankToNull(f.getOgImageUrl())
        };
        int[] types = {
                Types.NVARCHAR, Types.VARCHAR, Types.NVARCHAR, Types.NVARCHAR,
                Types.NVARCHAR, Types.NVARCHAR,
                Types.NVARCHAR, Types.NVARCHAR, Types.NVARCHAR,
                Types.NVARCHAR, Types.BIT, Types.INTEGER, Types.BIT, Types.VARCHAR,
                Types.TIMESTAMP, Types.TIMESTAMP,
                Types.NVARCHAR, Types.NVARCHAR, Types.NVARCHAR
        };

        Integer id = f.getId();
        if (id == null) {
            id = jdbc.queryForObject(
                    "INSERT INTO Lookbooks (Title, Slug, Description, ShortDescription, Introduction, Story, "
                            + "CoverImageUrl, BannerImageUrl, VideoUrl, ReleaseLabel, IsFeatured, SortOrder, IsActive, Status, "
                            + "PublishAt, UnpublishAt, SeoTitle, SeoDescription, OgImageUrl) "
                            + "OUTPUT INSERTED.LookbookId VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)",
                    args, types, Integer.class);
        } else {
            Object[] updArgs = java.util.Arrays.copyOf(args, args.length + 1);
            updArgs[args.length] = id;
            int[] updTypes = java.util.Arrays.copyOf(types, types.length + 1);
            updTypes[types.length] = Types.INTEGER;

            int n = jdbc.update(
                    "UPDATE Lookbooks SET Title = ?, Slug = ?, Description = ?, ShortDescription = ?, Introduction = ?, Story = ?, "
                            + "CoverImageUrl = ?, BannerImageUrl = ?, VideoUrl = ?, ReleaseLabel = ?, IsFeatured = ?, SortOrder = ?, "
                            + "IsActive = ?, Status = ?, PublishAt = ?, UnpublishAt = ?, SeoTitle = ?, SeoDescription = ?, "
                            + "OgImageUrl = ?, UpdatedAt = GETDATE() WHERE LookbookId = ?",
                    updArgs, updTypes);
            if (n == 0) {
                throw new IllegalArgumentException("Không tìm thấy bộ sưu tập");
            }
            jdbc.update("DELETE FROM LookbookItems WHERE LookbookId = ?", id);        // ghi lại toàn bộ ảnh theo thứ tự mới
        }
        jdbc.update("DELETE FROM LookbookProducts WHERE LookbookId = ?", id);
        jdbc.update("DELETE FROM LookbookHighlights WHERE LookbookId = ?", id);

        Set<Integer> validProducts = new HashSet<>(jdbc.queryForList("SELECT ProductId FROM Products", Integer.class));

        // ----- Ảnh: đúng thứ tự trên form (bỏ ảnh trống, trùng; sản phẩm không tồn tại thì bỏ gắn) -----
        Set<String> seen = new HashSet<>();
        int order = 1;
        for (LookbookItemForm it : f.getItems()) {
            if (it == null || it.getImageUrl() == null) continue;
            String img = it.getImageUrl().trim();
            if (img.isEmpty() || img.length() > 500 || !seen.add(img)) continue;

            Integer pid = it.getProductId();
            if (pid != null && !validProducts.contains(pid)) pid = null;

            jdbc.update(
                    "INSERT INTO LookbookItems (LookbookId, ProductId, ImageUrl, Caption, AltText, SortOrder) VALUES (?, ?, ?, ?, ?, ?)",
                    new Object[]{id, pid, img, blankToNull(it.getCaption()), blankToNull(it.getAltText()), order++},
                    new int[]{Types.INTEGER, Types.INTEGER, Types.NVARCHAR, Types.NVARCHAR, Types.NVARCHAR, Types.INTEGER});
        }

        // ----- Sản phẩm thuộc bộ sưu tập (thứ tự = thứ tự trong danh sách chọn) -----
        Set<Integer> seenProducts = new HashSet<>();
        int po = 1;
        for (Integer pid : f.getProductIds()) {
            if (pid == null || !validProducts.contains(pid) || !seenProducts.add(pid)) continue;
            jdbc.update("INSERT INTO LookbookProducts (LookbookId, ProductId, SortOrder) VALUES (?, ?, ?)", id, pid, po++);
        }

        // ----- Điểm nổi bật -----
        int ho = 1;
        for (LookbookHighlightDto h : f.getHighlights()) {
            if (h == null || trim(h.getTitle()).isEmpty()) continue;
            jdbc.update(
                    "INSERT INTO LookbookHighlights (LookbookId, Title, Description, SortOrder) VALUES (?, ?, ?, ?)",
                    new Object[]{id, trim(h.getTitle()), blankToNull(h.getDescription()), ho++},
                    new int[]{Types.INTEGER, Types.NVARCHAR, Types.NVARCHAR, Types.INTEGER});
        }
    }

    @Transactional
    public void delete(Integer id) {
        jdbc.update("DELETE FROM Lookbooks WHERE LookbookId = ?", id);   // ảnh, sản phẩm, điểm nổi bật xóa theo (CASCADE)
    }

    // =====================================================================
    // TIỆN ÍCH
    // =====================================================================

    private static LookbookDto mapLookbook(ResultSet rs, int rowNum) throws SQLException {
        LookbookDto d = new LookbookDto();
        d.setId(rs.getInt("LookbookId"));
        d.setTitle(rs.getString("Title"));
        d.setSlug(rs.getString("Slug"));
        d.setDescription(rs.getString("Description"));
        d.setShortDescription(rs.getString("ShortDescription"));
        String cover = rs.getString("CoverImageUrl");
        if (cover == null || cover.isBlank()) {
            cover = rs.getString("FirstImage");        // không có ảnh bìa thì lấy ảnh đầu tiên
        }
        d.setCoverImageUrl(cover);
        d.setReleaseLabel(rs.getString("ReleaseLabel"));
        d.setFeatured(rs.getBoolean("IsFeatured"));
        d.setSortOrder(rs.getInt("SortOrder"));
        d.setActive(rs.getBoolean("IsActive"));
        d.setPhotoCount(rs.getInt("PhotoCount"));
        d.setProductCount(rs.getInt("ProductCount"));

        String status = rs.getString("Status");
        Timestamp pa = rs.getTimestamp("PublishAt");
        Timestamp ua = rs.getTimestamp("UnpublishAt");
        d.setStatus(status);
        d.setPublishAtText(pa == null ? null : pa.toLocalDateTime().format(SHOW));
        d.setUnpublishAtText(ua == null ? null : ua.toLocalDateTime().format(SHOW));
        d.setState(stateOf(status, pa, ua));
        return d;
    }

    private static LookbookDto mapDetail(ResultSet rs, int rowNum) throws SQLException {
        LookbookDto d = mapLookbook(rs, rowNum);
        d.setIntroduction(rs.getString("Introduction"));
        d.setStory(rs.getString("Story"));
        d.setBannerImageUrl(rs.getString("BannerImageUrl"));
        d.setVideoUrl(rs.getString("VideoUrl"));
        d.setSeoTitle(rs.getString("SeoTitle"));
        d.setSeoDescription(rs.getString("SeoDescription"));
        d.setOgImageUrl(rs.getString("OgImageUrl"));
        return d;
    }

    private static String stateOf(String status, Timestamp pa, Timestamp ua) {
        if ("ARCHIVED".equals(status)) return "ARCHIVED";
        if (!"PUBLISHED".equals(status)) return "DRAFT";
        LocalDateTime now = LocalDateTime.now();
        if (pa != null && pa.toLocalDateTime().isAfter(now)) return "SCHEDULED";
        if (ua != null && !ua.toLocalDateTime().isAfter(now)) return "EXPIRED";
        return "LIVE";
    }

    private static String badgeOf(int sold, BigDecimal rating, int reviews) {
        if (sold >= BEST_SELLER_MIN_SOLD) return "Bán chạy";
        if (rating != null && reviews >= FAVORITE_MIN_REVIEWS && rating.compareTo(FAVORITE_MIN_RATING) >= 0) {
            return "Được yêu thích";
        }
        return null;
    }

    private boolean slugTaken(String slug, Integer excludeId) {
        Integer c = excludeId == null
                ? jdbc.queryForObject("SELECT COUNT(*) FROM Lookbooks WHERE Slug = ?", Integer.class, slug)
                : jdbc.queryForObject("SELECT COUNT(*) FROM Lookbooks WHERE Slug = ? AND LookbookId <> ?",
                        Integer.class, slug, excludeId);
        return c != null && c > 0;
    }

    private String uniqueSlug(String base, Integer excludeId) {
        String slug = base;
        int n = 2;
        while (slugTaken(slug, excludeId)) {
            slug = base + "-" + n++;
        }
        return slug;
    }

    /** "Thu Đông 2026" -> "thu-dong-2026". Luôn bắt đầu bằng chữ cái. */
    public static String slugify(String s) {
        String t = Normalizer.normalize(s == null ? "" : s.toLowerCase(), Normalizer.Form.NFD)
                .replaceAll("\\p{M}", "")
                .replace('đ', 'd')
                .replaceAll("[^a-z0-9]+", "-")
                .replaceAll("^-+|-+$", "");
        if (t.isEmpty() || !Character.isLetter(t.charAt(0))) {
            t = t.isEmpty() ? "bo-suu-tap" : "bo-suu-tap-" + t;
        }
        return t.length() > 150 ? t.substring(0, 150).replaceAll("-+$", "") : t;
    }

    private static void limit(Map<String, String> errors, String key, String value, int max, String msg) {
        if (value != null && value.trim().length() > max) errors.put(key, msg);
    }

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }

    private static String blankToNull(String s) {
        return (s == null || s.isBlank()) ? null : s.trim();
    }

    /** Ô datetime-local gửi "2026-12-17T10:00" (hoặc kèm giây). Trống = null. */
    private static LocalDateTime parseInput(String s) {
        String t = trim(s);
        return t.isEmpty() ? null : LocalDateTime.parse(t);
    }

    private static Timestamp toTimestamp(LocalDateTime t) {
        return t == null ? null : Timestamp.valueOf(t);
    }

    private static String toInput(Timestamp ts) {
        return ts == null ? null : ts.toLocalDateTime().withSecond(0).withNano(0).toString();
    }
}