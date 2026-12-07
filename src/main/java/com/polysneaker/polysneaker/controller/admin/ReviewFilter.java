package com.polysneaker.polysneaker.controller.admin;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

/**
 * Gom các bộ lọc của trang /admin/reviews để redirect-after-POST giữ nguyên bộ
 * lọc + trang đang xem.
 */
public class ReviewFilter {

    private int minReviews = 1; // bảng Top: số đánh giá tối thiểu
    private String audience = ""; // "", ADULT, KIDS
    private String sort = "love"; // love | reviews | comments | avg
    private int star = 0; // danh sách: 0 = tất cả, 1..5
    private String status = ""; // "", visible, hidden, unreplied, spam
    private String q = ""; // từ khóa
    private int page = 0;

    public int getMinReviews() {
        return Math.max(minReviews, 1);
    }

    public void setMinReviews(int minReviews) {
        this.minReviews = minReviews;
    }

    public String getAudience() {
        return "ADULT".equals(audience) || "KIDS".equals(audience) ? audience : "";
    }

    public void setAudience(String audience) {
        this.audience = audience == null ? "" : audience;
    }

    public String getSort() {
        return switch (sort == null ? "" : sort) {
            case "reviews", "comments", "avg" -> sort;
            default -> "love";
        };
    }

    public void setSort(String sort) {
        this.sort = sort;
    }

    public int getStar() {
        return star >= 1 && star <= 5 ? star : 0;
    }

    public void setStar(int star) {
        this.star = star;
    }

    public String getStatus() {
        return switch (status == null ? "" : status) {
            case "visible", "hidden", "unreplied", "spam" -> status;
            default -> "";
        };
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getQ() {
        return q == null ? "" : q.trim();
    }

    public void setQ(String q) {
        this.q = q;
    }

    public int getPage() {
        return Math.max(page, 0);
    }

    public void setPage(int page) {
        this.page = page;
    }

    /** Query string không có page (dùng cho link phân trang). */
    public String getQueryWithoutPage() {
        return "minReviews=" + getMinReviews()
                + "&audience=" + getAudience()
                + "&sort=" + getSort()
                + "&star=" + getStar()
                + "&status=" + getStatus()
                + "&q=" + URLEncoder.encode(getQ(), StandardCharsets.UTF_8);
    }

    /** Query string đầy đủ (dùng cho redirect sau POST). */
    public String toQuery() {
        return getQueryWithoutPage() + "&page=" + getPage();
    }
}