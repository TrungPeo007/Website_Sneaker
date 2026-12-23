package com.polysneaker.polysneaker.dto;

import lombok.Getter;
import lombok.Setter;

import java.math.BigDecimal;

/** Sản phẩm thuộc một bộ sưu tập (trang chi tiết bộ sưu tập). Chỉ một giá: salePrice. */
@Getter
@Setter
public class LookbookProductDto {
    private Integer productId;
    private String productName;
    private String mainImageUrl;
    private BigDecimal salePrice;
    private String audience;        // ADULT / KIDS
    private BigDecimal avgRating;
    private int reviewCount;
    private String badge;           // "Bán chạy" / "Được yêu thích" hoặc null
}