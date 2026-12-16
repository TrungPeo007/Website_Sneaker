package com.polysneaker.polysneaker.dto;

import java.util.regex.Pattern;

/** Một slide của slideshow đầu trang chủ (bảng dbo.HeroSlides). */
public class HeroSlide {

    private int id;
    private String tabLabel;
    private String tag;
    private String title1;
    private String title2;
    private String subtitle;
    private String btn1Text;
    private String btn1Url;
    private String btn2Text;
    private String btn2Url;
    private String imageUrl;
    private String bgImageUrl;
    private String bigWord;
    private String badgeText;
    private String colorDark = "#140A03";
    private String colorLight = "#40200A";
    private String colorAccent = "#F7941D";
    private int imageRotate = -7;
    private boolean imageFlip;
    private int sortOrder;
    private boolean active = true;

    private static final Pattern VIDEO_EXT = Pattern.compile("\\.(mp4|webm|ogv|m4v)(\\?.*)?$", Pattern.CASE_INSENSITIVE);

    /** Ảnh chính là video (MP4 / WebM...)? Ảnh thường, GIF, WebP động vẫn là ảnh và tự chạy trong thẻ img. */
    public boolean isImageVideo() { return imageUrl != null && VIDEO_EXT.matcher(imageUrl).find(); }

    /** Ảnh nền là video? */
    public boolean isBgVideo() { return bgImageUrl != null && VIDEO_EXT.matcher(bgImageUrl).find(); }

    /** Màu ánh sáng phía sau giày, suy ra từ màu nhấn (JSP dùng ${s.glow}). */
    public String getGlow() {
        try {
            int r = Integer.parseInt(colorAccent.substring(1, 3), 16);
            int g = Integer.parseInt(colorAccent.substring(3, 5), 16);
            int b = Integer.parseInt(colorAccent.substring(5, 7), 16);
            return "rgba(" + r + "," + g + "," + b + ",.36)";
        } catch (Exception e) {
            return "rgba(247,148,29,.36)";
        }
    }

    /** Chữ chạy quanh tem tròn: lặp lại nếu quá ngắn để vòng tròn không bị thưa. */
    public String getRingText() {
        String t = badgeText == null ? "" : badgeText.trim();
        if (t.isEmpty()) return "";
        StringBuilder sb = new StringBuilder(t);
        while (sb.length() < 28) sb.append("  ").append(t);
        return sb.append(' ').toString();
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getTabLabel() { return tabLabel; }
    public void setTabLabel(String tabLabel) { this.tabLabel = tabLabel; }
    public String getTag() { return tag; }
    public void setTag(String tag) { this.tag = tag; }
    public String getTitle1() { return title1; }
    public void setTitle1(String title1) { this.title1 = title1; }
    public String getTitle2() { return title2; }
    public void setTitle2(String title2) { this.title2 = title2; }
    public String getSubtitle() { return subtitle; }
    public void setSubtitle(String subtitle) { this.subtitle = subtitle; }
    public String getBtn1Text() { return btn1Text; }
    public void setBtn1Text(String btn1Text) { this.btn1Text = btn1Text; }
    public String getBtn1Url() { return btn1Url; }
    public void setBtn1Url(String btn1Url) { this.btn1Url = btn1Url; }
    public String getBtn2Text() { return btn2Text; }
    public void setBtn2Text(String btn2Text) { this.btn2Text = btn2Text; }
    public String getBtn2Url() { return btn2Url; }
    public void setBtn2Url(String btn2Url) { this.btn2Url = btn2Url; }
    public String getImageUrl() { return imageUrl; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }
    public String getBgImageUrl() { return bgImageUrl; }
    public void setBgImageUrl(String bgImageUrl) { this.bgImageUrl = bgImageUrl; }
    public String getBigWord() { return bigWord; }
    public void setBigWord(String bigWord) { this.bigWord = bigWord; }
    public String getBadgeText() { return badgeText; }
    public void setBadgeText(String badgeText) { this.badgeText = badgeText; }
    public String getColorDark() { return colorDark; }
    public void setColorDark(String colorDark) { this.colorDark = colorDark; }
    public String getColorLight() { return colorLight; }
    public void setColorLight(String colorLight) { this.colorLight = colorLight; }
    public String getColorAccent() { return colorAccent; }
    public void setColorAccent(String colorAccent) { this.colorAccent = colorAccent; }
    public int getImageRotate() { return imageRotate; }
    public void setImageRotate(int imageRotate) { this.imageRotate = imageRotate; }
    public boolean isImageFlip() { return imageFlip; }
    public void setImageFlip(boolean imageFlip) { this.imageFlip = imageFlip; }
    public int getSortOrder() { return sortOrder; }
    public void setSortOrder(int sortOrder) { this.sortOrder = sortOrder; }
    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }
}