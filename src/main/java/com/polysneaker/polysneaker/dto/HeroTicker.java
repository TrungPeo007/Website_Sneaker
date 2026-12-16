package com.polysneaker.polysneaker.dto;

/** Một dòng chữ chạy ở đáy banner (bảng dbo.HeroTickers). */
public class HeroTicker {

    private int id;
    private String content;
    private int sortOrder;
    private boolean active = true;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
    public int getSortOrder() { return sortOrder; }
    public void setSortOrder(int sortOrder) { this.sortOrder = sortOrder; }
    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }
}