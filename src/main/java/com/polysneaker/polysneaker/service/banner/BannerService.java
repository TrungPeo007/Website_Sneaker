package com.polysneaker.polysneaker.service.banner;

import com.polysneaker.polysneaker.dto.HeroSlide;
import com.polysneaker.polysneaker.dto.HeroTicker;
import jakarta.servlet.ServletContext;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.regex.Pattern;

/** Quản lý slideshow + chữ chạy ở banner trang chủ (JdbcTemplate, giống phần Lookbook). */
@Service
public class BannerService {

    private static final Pattern HEX = Pattern.compile("^#[0-9A-Fa-f]{6}$");
    /** Đường dẫn / URL an toàn: không có nháy, ngoặc, khoảng trắng... để nhúng vào CSS và HTML. */
    private static final Pattern SAFE_URL = Pattern.compile("^[A-Za-z0-9._~:/?#@!$&*+,;=%-]+$");
    private static final String UPLOAD_WEB_PATH = "/static/assets/images/banners/";

    private static final RowMapper<HeroSlide> SLIDE_MAPPER = (rs, i) -> {
        HeroSlide s = new HeroSlide();
        s.setId(rs.getInt("SlideId"));
        s.setTabLabel(rs.getString("TabLabel"));
        s.setTag(rs.getString("Tag"));
        s.setTitle1(rs.getString("Title1"));
        s.setTitle2(rs.getString("Title2"));
        s.setSubtitle(rs.getString("Subtitle"));
        s.setBtn1Text(rs.getString("Btn1Text"));
        s.setBtn1Url(rs.getString("Btn1Url"));
        s.setBtn2Text(rs.getString("Btn2Text"));
        s.setBtn2Url(rs.getString("Btn2Url"));
        s.setImageUrl(rs.getString("ImageUrl"));
        s.setBgImageUrl(rs.getString("BgImageUrl"));
        s.setBigWord(rs.getString("BigWord"));
        s.setBadgeText(rs.getString("BadgeText"));
        s.setColorDark(rs.getString("ColorDark"));
        s.setColorLight(rs.getString("ColorLight"));
        s.setColorAccent(rs.getString("ColorAccent"));
        s.setImageRotate(rs.getInt("ImageRotate"));
        s.setImageFlip(rs.getBoolean("ImageFlip"));
        s.setSortOrder(rs.getInt("SortOrder"));
        s.setActive(rs.getBoolean("IsActive"));
        return s;
    };

    private static final RowMapper<HeroTicker> TICKER_MAPPER = (rs, i) -> {
        HeroTicker t = new HeroTicker();
        t.setId(rs.getInt("TickerId"));
        t.setContent(rs.getString("Content"));
        t.setSortOrder(rs.getInt("SortOrder"));
        t.setActive(rs.getBoolean("IsActive"));
        return t;
    };

    private final JdbcTemplate jdbc;
    private final ServletContext servletContext;

    public BannerService(JdbcTemplate jdbc, ServletContext servletContext) {
        this.jdbc = jdbc;
        this.servletContext = servletContext;
    }

    // =====================================================================
    // SLIDES
    // =====================================================================
    public List<HeroSlide> findAllSlides() {
        return jdbc.query("SELECT * FROM dbo.HeroSlides ORDER BY SortOrder, SlideId", SLIDE_MAPPER);
    }

    /** Trang chủ chỉ lấy các slide đang bật. */
    public List<HeroSlide> findActiveSlides() {
        return jdbc.query("SELECT * FROM dbo.HeroSlides WHERE IsActive = 1 ORDER BY SortOrder, SlideId", SLIDE_MAPPER);
    }

    public HeroSlide findSlide(int id) {
        List<HeroSlide> list = jdbc.query("SELECT * FROM dbo.HeroSlides WHERE SlideId = ?", SLIDE_MAPPER, id);
        return list.isEmpty() ? null : list.get(0);
    }

    /**
     * Thêm mới (id = 0) hoặc cập nhật slide.
     * @return null nếu lưu được, ngược lại là câu báo lỗi để hiện cho admin.
     */
    public String saveSlide(HeroSlide s, MultipartFile imageFile, MultipartFile bgFile) throws IOException {
        s.setTitle1(clean(s.getTitle1()));
        s.setTitle2(blankToNull(s.getTitle2()));
        s.setTag(blankToNull(s.getTag()));
        s.setSubtitle(blankToNull(s.getSubtitle()));
        s.setBtn1Text(blankToNull(s.getBtn1Text()));
        s.setBtn1Url(blankToNull(s.getBtn1Url()));
        s.setBtn2Text(blankToNull(s.getBtn2Text()));
        s.setBtn2Url(blankToNull(s.getBtn2Url()));
        s.setImageUrl(blankToNull(s.getImageUrl()));
        s.setBgImageUrl(blankToNull(s.getBgImageUrl()));
        s.setBigWord(blankToNull(s.getBigWord()));
        s.setBadgeText(blankToNull(s.getBadgeText()));
        s.setTabLabel(blankToNull(s.getTabLabel()) != null ? clean(s.getTabLabel()) : s.getTitle1());

        boolean hasImage = imageFile != null && !imageFile.isEmpty();
        boolean hasBg = bgFile != null && !bgFile.isEmpty();

        String err = validate(s, hasImage, hasBg);
        if (err != null) return err;

        if (hasImage) s.setImageUrl(storeImage(imageFile));
        if (hasBg) s.setBgImageUrl(storeImage(bgFile));

        Object[] v = {
                s.getTabLabel(), s.getTag(), s.getTitle1(), s.getTitle2(), s.getSubtitle(),
                s.getBtn1Text(), s.getBtn1Url(), s.getBtn2Text(), s.getBtn2Url(),
                s.getImageUrl(), s.getBgImageUrl(), s.getBigWord(), s.getBadgeText(),
                s.getColorDark().toUpperCase(), s.getColorLight().toUpperCase(), s.getColorAccent().toUpperCase(),
                s.getImageRotate(), s.isImageFlip(), s.isActive()
        };

        if (s.getId() == 0) {
            Integer max = jdbc.queryForObject("SELECT ISNULL(MAX(SortOrder), 0) FROM dbo.HeroSlides", Integer.class);
            jdbc.update("""
                    INSERT INTO dbo.HeroSlides
                      (TabLabel, Tag, Title1, Title2, Subtitle, Btn1Text, Btn1Url, Btn2Text, Btn2Url,
                       ImageUrl, BgImageUrl, BigWord, BadgeText, ColorDark, ColorLight, ColorAccent,
                       ImageRotate, ImageFlip, IsActive, SortOrder)
                    VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)""",
                    append(v, (max == null ? 0 : max) + 1));
        } else {
            jdbc.update("""
                    UPDATE dbo.HeroSlides SET
                      TabLabel=?, Tag=?, Title1=?, Title2=?, Subtitle=?, Btn1Text=?, Btn1Url=?, Btn2Text=?, Btn2Url=?,
                      ImageUrl=?, BgImageUrl=?, BigWord=?, BadgeText=?, ColorDark=?, ColorLight=?, ColorAccent=?,
                      ImageRotate=?, ImageFlip=?, IsActive=?, UpdatedAt=GETDATE()
                    WHERE SlideId=?""",
                    append(v, s.getId()));
        }
        return null;
    }

    public void deleteSlide(int id) { jdbc.update("DELETE FROM dbo.HeroSlides WHERE SlideId = ?", id); }

    public void toggleSlide(int id) {
        jdbc.update("UPDATE dbo.HeroSlides SET IsActive = 1 - IsActive, UpdatedAt = GETDATE() WHERE SlideId = ?", id);
    }

    public void moveSlide(int id, int dir) { move("dbo.HeroSlides", "SlideId", id, dir); }

    private String validate(HeroSlide s, boolean hasImage, boolean hasBg) {
        if (s.getTitle1() == null || s.getTitle1().isEmpty()) return "Vui lòng nhập tiêu đề dòng 1.";
        if (s.getTitle1().length() > 80 || (s.getTitle2() != null && s.getTitle2().length() > 80))
            return "Tiêu đề tối đa 80 ký tự mỗi dòng.";
        if (s.getTabLabel().length() > 40) return "Tên tab tối đa 40 ký tự.";
        if (s.getTag() != null && s.getTag().length() > 60) return "Nhãn nhỏ tối đa 60 ký tự.";
        if (s.getSubtitle() != null && s.getSubtitle().length() > 300) return "Mô tả tối đa 300 ký tự.";
        if (s.getBigWord() != null && s.getBigWord().length() > 12) return "Chữ khổng lồ tối đa 12 ký tự.";
        if (s.getBadgeText() != null && s.getBadgeText().length() > 60) return "Chữ trên tem tối đa 60 ký tự.";

        if (!hasImage && s.getImageUrl() == null) return "Vui lòng chọn ảnh chính cho slide.";
        if (!hasImage && !isSafeUrl(s.getImageUrl())) return "Đường dẫn ảnh chính không hợp lệ (không dùng dấu cách, nháy, ngoặc).";
        if (!hasBg && s.getBgImageUrl() != null && !isSafeUrl(s.getBgImageUrl()))
            return "Đường dẫn ảnh nền không hợp lệ (không dùng dấu cách, nháy, ngoặc).";

        if (s.getBtn1Text() != null && !isLink(s.getBtn1Url())) return "Nút 1 cần đường dẫn bắt đầu bằng / hoặc https://";
        if (s.getBtn2Text() != null && !isLink(s.getBtn2Url())) return "Nút 2 cần đường dẫn bắt đầu bằng / hoặc https://";
        if (s.getBtn1Text() != null && s.getBtn1Text().length() > 40) return "Chữ nút tối đa 40 ký tự.";
        if (s.getBtn2Text() != null && s.getBtn2Text().length() > 40) return "Chữ nút tối đa 40 ký tự.";

        if (!isHex(s.getColorDark()) || !isHex(s.getColorLight()) || !isHex(s.getColorAccent()))
            return "Màu không hợp lệ.";
        if (s.getImageRotate() < -45 || s.getImageRotate() > 45) return "Góc nghiêng ảnh phải từ -45 đến 45 độ.";
        return null;
    }

    // =====================================================================
    // TICKERS (chữ chạy ở đáy)
    // =====================================================================
    public List<HeroTicker> findAllTickers() {
        return jdbc.query("SELECT * FROM dbo.HeroTickers ORDER BY SortOrder, TickerId", TICKER_MAPPER);
    }

    public List<HeroTicker> findActiveTickers() {
        return jdbc.query("SELECT * FROM dbo.HeroTickers WHERE IsActive = 1 ORDER BY SortOrder, TickerId", TICKER_MAPPER);
    }

    /** @return null nếu lưu được, ngược lại là câu báo lỗi. id = 0 là thêm mới. */
    public String saveTicker(int id, String content) {
        String c = clean(content);
        if (c.isEmpty()) return "Nội dung chữ chạy không được để trống.";
        if (c.length() > 120) return "Chữ chạy tối đa 120 ký tự.";
        if (id == 0) {
            Integer max = jdbc.queryForObject("SELECT ISNULL(MAX(SortOrder), 0) FROM dbo.HeroTickers", Integer.class);
            jdbc.update("INSERT INTO dbo.HeroTickers (Content, SortOrder) VALUES (?, ?)", c, (max == null ? 0 : max) + 1);
        } else {
            jdbc.update("UPDATE dbo.HeroTickers SET Content = ? WHERE TickerId = ?", c, id);
        }
        return null;
    }

    public void deleteTicker(int id) { jdbc.update("DELETE FROM dbo.HeroTickers WHERE TickerId = ?", id); }

    public void toggleTicker(int id) { jdbc.update("UPDATE dbo.HeroTickers SET IsActive = 1 - IsActive WHERE TickerId = ?", id); }

    public void moveTicker(int id, int dir) { move("dbo.HeroTickers", "TickerId", id, dir); }

    // =====================================================================
    // Helpers
    // =====================================================================
    /** Đổi chỗ với mục liền trước / liền sau rồi đánh số lại SortOrder 1..n. Tên bảng/cột chỉ là hằng số trong code. */
    private void move(String table, String idCol, int id, int dir) {
        List<Integer> ids = new ArrayList<>(
                jdbc.queryForList("SELECT " + idCol + " FROM " + table + " ORDER BY SortOrder, " + idCol, Integer.class));
        int from = ids.indexOf(id);
        int to = from + (dir < 0 ? -1 : 1);
        if (from < 0 || to < 0 || to >= ids.size()) return;
        Collections.swap(ids, from, to);
        for (int i = 0; i < ids.size(); i++) {
            jdbc.update("UPDATE " + table + " SET SortOrder = ? WHERE " + idCol + " = ?", i + 1, ids.get(i));
        }
    }

    /** Lưu ảnh hoặc video tải lên vào static/assets/images/banners và trả về đường dẫn web (/static/...). */
    private String storeImage(MultipartFile f) throws IOException {
        String type = f.getContentType() == null ? "" : f.getContentType().toLowerCase();
        boolean isImage = type.startsWith("image/");                       // gồm GIF, WebP động, APNG
        boolean isVideo = type.matches("video/(mp4|webm|ogg)");
        if (!isImage && !isVideo) {
            throw new IOException("File tải lên phải là ảnh (kể cả GIF, WebP động) hoặc video MP4 / WebM.");
        }
        String original = f.getOriginalFilename();
        String ext = "";
        int dot = original == null ? -1 : original.lastIndexOf('.');
        if (dot >= 0) ext = original.substring(dot + 1).toLowerCase().replaceAll("[^a-z0-9]", "");
        if (ext.isEmpty() || ext.length() > 5) ext = isVideo ? "mp4" : "img";

        String name = "banner-" + LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyyMMddHHmmss"))
                + "-" + (int) (Math.random() * 9000 + 1000) + "." + ext;

        byte[] data = f.getBytes();
        List<Path> dirs = uploadDirs();
        if (dirs.isEmpty()) throw new IOException("Không xác định được thư mục lưu ảnh banner.");
        for (Path dir : dirs) {
            Files.createDirectories(dir);
            Files.write(dir.resolve(name), data);
        }
        return UPLOAD_WEB_PATH + name;
    }

    /** Thư mục đang chạy (để thấy ảnh ngay) + thư mục nguồn src/main/webapp (để không mất khi chạy lại). */
    private List<Path> uploadDirs() {
        List<Path> dirs = new ArrayList<>();
        String real = servletContext.getRealPath(UPLOAD_WEB_PATH);
        if (real != null) dirs.add(Paths.get(real).toAbsolutePath().normalize());

        Path webapp = Paths.get(System.getProperty("user.dir"), "src", "main", "webapp");
        if (Files.isDirectory(webapp.resolve("static"))) {
            Path dev = webapp.resolve("static").resolve("assets").resolve("images").resolve("banners")
                    .toAbsolutePath().normalize();
            if (!dirs.contains(dev)) dirs.add(dev);
        }
        return dirs;
    }

    private static boolean isHex(String c) { return c != null && HEX.matcher(c).matches(); }

    private static boolean isSafeUrl(String u) {
        if (u == null || !SAFE_URL.matcher(u).matches()) return false;
        // có dấu ':' thì chỉ cho http(s)://, chặn javascript:, data: ...
        return !u.contains(":") || u.startsWith("http://") || u.startsWith("https://");
    }

    private static boolean isLink(String u) {
        if (u == null || !SAFE_URL.matcher(u).matches()) return false;
        return (u.startsWith("/") && !u.startsWith("//")) || u.startsWith("http://") || u.startsWith("https://");
    }

    private static String clean(String s) { return s == null ? "" : s.trim(); }

    private static String blankToNull(String s) {
        if (s == null) return null;
        String t = s.trim();
        return t.isEmpty() ? null : t;
    }

    private static Object[] append(Object[] a, Object extra) {
        Object[] r = new Object[a.length + 1];
        System.arraycopy(a, 0, r, 0, a.length);
        r[a.length] = extra;
        return r;
    }
}