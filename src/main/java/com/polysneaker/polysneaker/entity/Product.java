package com.polysneaker.polysneaker.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "Products")
@Getter
@Setter
public class Product {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "ProductId")
    private Integer id;

    @Column(name = "ProductName", nullable = false, length = 200)
    private String name;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "CategoryId")
    private Category category;

    @Column(name = "MainImageUrl", length = 500)
    private String mainImageUrl;

    // Giá duy nhất của sản phẩm (DB v12 đã bỏ OriginalPrice và DiscountPercent)
    @Column(name = "SalePrice", nullable = false)
    private BigDecimal salePrice;

    // ADULT = giày người lớn (mặc định), KIDS = giày trẻ em
    @Column(name = "Audience", nullable = false, length = 10)
    private String audience = "ADULT";

    // ----- Nhãn tự động (không còn cột Badge). Đổi 3 con số này để chỉnh độ khó của nhãn -----
    // public để AdminReviewService dùng chung, thống kê "sản phẩm yêu thích" luôn khớp với nhãn ngoài trang khách
    public static final int BEST_SELLER_MIN_SOLD = 20;                                   // đã bán từ 20 đôi
    public static final BigDecimal FAVORITE_MIN_RATING = new BigDecimal("4.5");          // điểm từ 4.5 sao
    public static final int FAVORITE_MIN_REVIEWS = 1;                                    // và có ít nhất 5 lượt đánh giá

    @Column(name = "AvgRating", nullable = false)
    private BigDecimal avgRating = BigDecimal.ZERO;

    @Column(name = "ReviewCount", nullable = false)
    private int reviewCount;

    @Column(name = "IsActive", nullable = false)
    private boolean active = true;

    // Có giá trị mặc định GETDATE() trong DB -> chỉ đọc
    @Column(name = "CreatedAt", insertable = false, updatable = false)
    private LocalDateTime createdAt;

    @OneToMany(mappedBy = "product", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("size ASC")
    private List<ProductDetail> details = new ArrayList<>();

    /** Tổng tồn kho của các size đang bán (dùng cho trang admin) */
    public int getTotalStock() {
        return details.stream()
                .filter(ProductDetail::isActive)
                .mapToInt(ProductDetail::getStockQuantity)
                .sum();
    }

    /** Tổng số đôi đã bán của mọi size (SoldQuantity chỉ tăng khi admin bấm "Thanh toán thành công") */
    public int getTotalSold() {
        return details.stream()
                .mapToInt(ProductDetail::getSoldQuantity)   // nếu IDE báo đỏ dòng này: gửi em ProductDetail.java
                .sum();
    }

    /**
     * Nhãn "Bán chạy" (xanh lá, góc TRÁI ảnh): đã bán từ BEST_SELLER_MIN_SOLD đôi.
     * JSP dùng: ${p.bestSeller}
     */
    public boolean isBestSeller() {
        return getTotalSold() >= BEST_SELLER_MIN_SOLD;
    }

    /**
     * Nhãn "Yêu thích" (đỏ cam, góc PHẢI ảnh): điểm trung bình từ FAVORITE_MIN_RATING
     * và có ít nhất FAVORITE_MIN_REVIEWS lượt đánh giá. JSP dùng: ${p.favorite}
     * (AvgRating chỉ tính các đánh giá đang hiện, xem dbo.sp_RefreshProductRating)
     */
    public boolean isFavorite() {
        return reviewCount >= FAVORITE_MIN_REVIEWS
                && avgRating != null
                && avgRating.compareTo(FAVORITE_MIN_RATING) >= 0;
    }

    /**
     * Cách cũ: chỉ trả về 1 nhãn. Giữ lại để các JSP chưa sửa vẫn chạy.
     * Sau khi đổi hết JSP sang ${p.bestSeller} / ${p.favorite} thì xóa hàm này.
     */
    @Deprecated
    public String getBadge() {
        if (isBestSeller()) {
            return "Bán chạy";
        }
        if (isFavorite()) {
            return "Yêu thích";
        }
        return null;
    }

    /** Giày trẻ em? (dùng trong JSP: ${p.kids}) */
    public boolean isKids() {
        return "KIDS".equals(audience);
    }

    /** DB chưa có cột SKU nên tạo mã hiển thị từ ProductId, ví dụ PS-007 */
    public String getSku() {
        return id == null ? "" : String.format("PS-%03d", id);
    }
}