package com.polysneaker.polysneaker.dto;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class LookbookDto {
    private Integer id;
    private String title;
    private String slug;
    private String description;         // mô tả dài (cũ)
    private String shortDescription;    // mô tả ngắn: hiện ở danh sách + banner
    private String introduction;        // chỉ có khi đọc chi tiết (findPublicDetail)
    private String story;               // chỉ có khi đọc chi tiết
    private String coverImageUrl;       // đã tính sẵn: ảnh bìa, không có thì ảnh đầu tiên
    private String bannerImageUrl;      // chỉ có khi đọc chi tiết
    private String videoUrl;            // chỉ có khi đọc chi tiết
    private String releaseLabel;        // mùa / thời gian phát hành
    private boolean featured;
    private int sortOrder;
    private boolean active;
    private String status;              // DRAFT / PUBLISHED / ARCHIVED
    /** Trạng thái hiển thị thực tế: LIVE / DRAFT / ARCHIVED / SCHEDULED (hẹn giờ) / EXPIRED (hết hạn). */
    private String state;
    private String publishAtText;       // dd/MM/yyyy HH:mm hoặc null
    private String unpublishAtText;
    private int photoCount;
    private int productCount;           // số sản phẩm thuộc bộ sưu tập (cột "Sản phẩm" ở trang admin)
    private String seoTitle;            // chỉ có khi đọc chi tiết
    private String seoDescription;
    private String ogImageUrl;
}