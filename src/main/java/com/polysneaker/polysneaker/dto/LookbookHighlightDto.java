package com.polysneaker.polysneaker.dto;

import lombok.Getter;
import lombok.Setter;

/** Một điểm nổi bật của bộ sưu tập (dùng cho cả form admin và trang khách). */
@Getter
@Setter
public class LookbookHighlightDto {
    private String title;
    private String description;
}