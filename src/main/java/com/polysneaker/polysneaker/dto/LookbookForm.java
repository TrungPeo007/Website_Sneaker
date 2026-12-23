package com.polysneaker.polysneaker.dto;

import lombok.Getter;
import lombok.Setter;

import java.util.ArrayList;
import java.util.List;

@Getter
@Setter
public class LookbookForm {
    private Integer id;                  // null = thêm mới, có giá trị = sửa

    // Cơ bản
    private String title;
    private String slug;                 // để trống thì tự tạo từ tên
    private String shortDescription;
    private String description;
    private String releaseLabel;
    private boolean featured;
    private Integer sortOrder = 0;

    // Nội dung
    private String introduction;
    private String story;
    private List<LookbookHighlightDto> highlights = new ArrayList<>();

    // Hình ảnh + video
    private String coverImageUrl;        // để trống thì dùng ảnh đầu tiên
    private String bannerImageUrl;
    private String ogImageUrl;
    private String videoUrl;
    private List<LookbookItemForm> items = new ArrayList<>();

    // Sản phẩm
    private List<Integer> productIds = new ArrayList<>();   // id các sản phẩm thuộc bộ sưu tập (ô tick trong form)

    // Xuất bản
    private String status = "DRAFT";     // DRAFT / PUBLISHED / ARCHIVED
    private String publishAt;            // yyyy-MM-ddTHH:mm (ô datetime-local), trống = không giới hạn
    private String unpublishAt;
    private boolean active;              // chỉ để đọc: IsActive tự suy ra từ status (PUBLISHED = 1)

    // SEO
    private String seoTitle;
    private String seoDescription;
}