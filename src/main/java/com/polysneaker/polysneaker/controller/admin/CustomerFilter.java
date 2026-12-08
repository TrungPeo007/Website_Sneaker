package com.polysneaker.polysneaker.controller.admin;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

/** Bộ lọc của trang /admin/customers (trạng thái, từ khóa, số trang bắt đầu từ 0). */
public class CustomerFilter {

    private String status = "";
    private String q = "";
    private int page = 0;

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status == null ? "" : status;
    }

    public String getQ() {
        return q;
    }

    public void setQ(String q) {
        this.q = q == null ? "" : q.trim();
    }

    public int getPage() {
        return page;
    }

    public void setPage(int page) {
        this.page = Math.max(0, page);
    }

    /** Dùng cho link phân trang: ${filter.queryWithoutPage} */
    public String getQueryWithoutPage() {
        return "status=" + enc(status) + "&q=" + enc(q);
    }

    public String toQuery() {
        return getQueryWithoutPage() + "&page=" + page;
    }

    private static String enc(String s) {
        return URLEncoder.encode(s, StandardCharsets.UTF_8);
    }
}