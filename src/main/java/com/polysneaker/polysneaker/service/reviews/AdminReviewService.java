package com.polysneaker.polysneaker.service.reviews;

import com.polysneaker.polysneaker.entity.Product;
import com.polysneaker.polysneaker.service.exception.ShopException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Thống kê + quản lý đánh giá cho admin (xem, ẩn / hiện, trả lời, sửa nội dung, xóa).
 * Không cần thêm bảng / view: chỉ dùng dbo.Reviews, dbo.Products, dbo.Categories, dbo.vw_ReviewAdmin (v13)
 * và thủ tục dbo.sp_RefreshProductRating.
 */
@Service
public class AdminReviewService {

    private static final int PAGE_SIZE = 10;
    private static final int MAX_TEXT = 1000;

    /** Một tài khoản đánh giá cùng 1 sản phẩm từ chừng này lần trở lên thì bị đánh dấu nghi spam. */
    public static final int SPAM_THRESHOLD = 3;

    private final JdbcTemplate jdbc;

    public AdminReviewService(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    // =====================================================
    // THỐNG KÊ
    // =====================================================

    @Transactional(readOnly = true)
    public Map<String, Object> overview() {
        Map<String, Object> o = new LinkedHashMap<>(jdbc.queryForMap("""
                SELECT
                  COUNT(*) AS TotalReviews,
                  ISNULL(SUM(CASE WHEN IsVisible = 1 THEN 1 ELSE 0 END), 0) AS VisibleReviews,
                  ISNULL(SUM(CASE WHEN IsVisible = 0 THEN 1 ELSE 0 END), 0) AS HiddenReviews,
                  ISNULL(SUM(CASE WHEN IsVisible = 1 AND Comment IS NOT NULL
                                   AND LEN(LTRIM(RTRIM(Comment))) > 0 THEN 1 ELSE 0 END), 0) AS TotalComments,
                  ISNULL(SUM(CASE WHEN IsVisible = 1 AND AdminReply IS NULL THEN 1 ELSE 0 END), 0) AS Unreplied,
                  ISNULL(CAST(ROUND(AVG(CASE WHEN IsVisible = 1 THEN CAST(Rating AS DECIMAL(4,2)) END), 1)
                              AS DECIMAL(2,1)), 0) AS AvgRating,
                  COUNT(DISTINCT CASE WHEN IsVisible = 1 THEN ProductId END) AS RatedProducts
                FROM dbo.Reviews
                """));

        // Sản phẩm yêu thích: cùng điều kiện với nhãn "Yêu thích" trong Product.isFavorite()
        Integer favorites = jdbc.queryForObject("""
                SELECT COUNT(*) FROM (
                    SELECT p.ProductId
                    FROM dbo.Products p
                    JOIN dbo.Reviews r ON r.ProductId = p.ProductId AND r.IsVisible = 1
                    WHERE p.IsActive = 1
                    GROUP BY p.ProductId
                    HAVING COUNT(*) >= ? AND ROUND(AVG(CAST(r.Rating AS DECIMAL(4,2))), 1) >= ?
                ) x
                """, Integer.class, Product.FAVORITE_MIN_REVIEWS, Product.FAVORITE_MIN_RATING);

        // Đánh giá nghi spam: tài khoản đánh giá cùng 1 sản phẩm từ SPAM_THRESHOLD lần trở lên
        Integer spam = jdbc.queryForObject("""
                SELECT COUNT(*) FROM (
                    SELECT COUNT(*) OVER (PARTITION BY ProductId, AccountId) AS n FROM dbo.Reviews
                ) x WHERE n >= ?
                """, Integer.class, SPAM_THRESHOLD);

        o.put("FavoriteProducts", favorites == null ? 0 : favorites);
        o.put("FavoriteMinReviews", Product.FAVORITE_MIN_REVIEWS);
        o.put("FavoriteMinRating", Product.FAVORITE_MIN_RATING);
        o.put("SpamSuspects", spam == null ? 0 : spam);
        o.put("SpamThreshold", SPAM_THRESHOLD);
        return o;
    }

    /** Top sản phẩm. sort: love | reviews | comments | avg. audience: "" | ADULT | KIDS. */
    @Transactional(readOnly = true)
    public List<Map<String, Object>> topProducts(int minReviews, String audience, String sort, int limit) {
        String order = switch (sort) {
            case "reviews" -> "ReviewCount DESC, AvgRating DESC";
            case "comments" -> "CommentCount DESC, AvgRating DESC";
            case "avg" -> "AvgRating DESC, ReviewCount DESC";
            default -> "LoveScore DESC, ReviewCount DESC";
        };

        List<Object> args = new ArrayList<>();
        args.add(limit);                                   // TOP (?)
        StringBuilder sql = new StringBuilder("""
                SELECT TOP (?)
                    p.ProductId, p.ProductName, c.CategoryName, p.Audience,
                    COUNT(r.ReviewId) AS ReviewCount,
                    ISNULL(SUM(CASE WHEN r.Comment IS NOT NULL AND LEN(LTRIM(RTRIM(r.Comment))) > 0
                                    THEN 1 ELSE 0 END), 0) AS CommentCount,
                    ISNULL(CAST(ROUND(AVG(CAST(r.Rating AS DECIMAL(4,2))), 1) AS DECIMAL(2,1)), 0) AS AvgRating,
                    ISNULL(SUM(CASE WHEN r.Rating = 5 THEN 1 ELSE 0 END), 0) AS Star5,
                    ISNULL(SUM(CASE WHEN r.Rating = 4 THEN 1 ELSE 0 END), 0) AS Star4,
                    ISNULL(SUM(CASE WHEN r.Rating = 3 THEN 1 ELSE 0 END), 0) AS Star3,
                    ISNULL(SUM(CASE WHEN r.Rating = 2 THEN 1 ELSE 0 END), 0) AS Star2,
                    ISNULL(SUM(CASE WHEN r.Rating = 1 THEN 1 ELSE 0 END), 0) AS Star1,
                    CAST((ISNULL(SUM(CAST(r.Rating AS INT)), 0) + 3 * MAX(g.GlobalAvg))
                         / (COUNT(r.ReviewId) + 3.0) AS DECIMAL(6,3)) AS LoveScore,
                    MAX(r.CreatedAt) AS LastReviewAt
                FROM dbo.Products p
                JOIN dbo.Categories c ON c.CategoryId = p.CategoryId
                CROSS JOIN (SELECT ISNULL(AVG(CAST(Rating AS DECIMAL(9,4))), 0) AS GlobalAvg
                            FROM dbo.Reviews WHERE IsVisible = 1) g
                LEFT JOIN dbo.Reviews r ON r.ProductId = p.ProductId AND r.IsVisible = 1
                WHERE p.IsActive = 1
                """);
        if (audience != null && !audience.isEmpty()) {
            sql.append(" AND p.Audience = ?");
            args.add(audience);
        }
        sql.append(" GROUP BY p.ProductId, p.ProductName, c.CategoryName, p.Audience");
        sql.append(" HAVING COUNT(r.ReviewId) >= ?");
        args.add(minReviews);
        sql.append(" ORDER BY ").append(order).append(", p.ProductName");

        List<Map<String, Object>> rows = jdbc.queryForList(sql.toString(), args.toArray());
        for (Map<String, Object> row : rows) {
            int count = number(row.get("ReviewCount"));
            BigDecimal avg = row.get("AvgRating") instanceof BigDecimal b ? b : BigDecimal.ZERO;
            row.put("Favorite", count >= Product.FAVORITE_MIN_REVIEWS
                    && avg.compareTo(Product.FAVORITE_MIN_RATING) >= 0);
        }
        return rows;
    }

    // =====================================================
    // DANH SÁCH ĐÁNH GIÁ
    // =====================================================

    /** Trả về: reviews, total, totalPages, page (trang thực tế sau khi chặn vượt quá). */
    @Transactional(readOnly = true)
    public Map<String, Object> reviews(int star, String status, String q, int page) {
        // SameCount = số đánh giá của cùng tài khoản cho cùng sản phẩm (dùng để bắt spam)
        String from = " FROM (SELECT v.*, COUNT(*) OVER (PARTITION BY v.ProductId, v.AccountId) AS SameCount"
                + " FROM dbo.vw_ReviewAdmin v) t";

        StringBuilder where = new StringBuilder(" WHERE 1 = 1");
        List<Object> args = new ArrayList<>();
        if (star >= 1 && star <= 5) {
            where.append(" AND Rating = ?");
            args.add(star);
        }
        switch (status) {
            case "visible" -> where.append(" AND IsVisible = 1");
            case "hidden" -> where.append(" AND IsVisible = 0");
            case "unreplied" -> where.append(" AND IsVisible = 1 AND AdminReply IS NULL");
            case "spam" -> {
                where.append(" AND SameCount >= ?");
                args.add(SPAM_THRESHOLD);
            }
            default -> { }
        }
        if (q != null && !q.isBlank()) {
            where.append(" AND (ProductName LIKE ? OR Username LIKE ? OR Comment LIKE ?)");
            String like = "%" + q.trim() + "%";
            args.add(like);
            args.add(like);
            args.add(like);
        }

        Integer totalObj = jdbc.queryForObject("SELECT COUNT(*)" + from + where, Integer.class, args.toArray());
        int total = totalObj == null ? 0 : totalObj;
        int totalPages = Math.max((total + PAGE_SIZE - 1) / PAGE_SIZE, 1);
        int safePage = Math.min(Math.max(page, 0), totalPages - 1);

        List<Object> listArgs = new ArrayList<>(args);
        listArgs.add(safePage * PAGE_SIZE);
        listArgs.add(PAGE_SIZE);
        List<Map<String, Object>> rows = jdbc.queryForList(
                "SELECT *" + from + where
                        + " ORDER BY CreatedAt DESC, ReviewId DESC OFFSET ? ROWS FETCH NEXT ? ROWS ONLY",
                listArgs.toArray());

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("reviews", rows);
        result.put("total", total);
        result.put("totalPages", totalPages);
        result.put("page", safePage);
        return result;
    }

    // =====================================================
    // THAO TÁC
    // =====================================================

    /** Ẩn / hiện 1 đánh giá. Đánh giá bị ẩn không tính vào điểm trung bình. */
    @Transactional
    public void setVisible(int reviewId, boolean visible) {
        int productId = productIdOf(reviewId);
        jdbc.update("UPDATE dbo.Reviews SET IsVisible = ? WHERE ReviewId = ?", visible ? 1 : 0, reviewId);
        refreshRating(productId);
    }

    /** Shop trả lời đánh giá. Để trống = xóa câu trả lời. */
    @Transactional
    public void reply(int reviewId, String text) {
        String t = clean(text, "Câu trả lời");
        productIdOf(reviewId);   // kiểm tra đánh giá còn tồn tại
        if (t.isEmpty()) {
            jdbc.update("UPDATE dbo.Reviews SET AdminReply = NULL, RepliedAt = NULL WHERE ReviewId = ?", reviewId);
        } else {
            jdbc.update("UPDATE dbo.Reviews SET AdminReply = ?, RepliedAt = GETDATE() WHERE ReviewId = ?",
                    t, reviewId);
        }
    }

    /** Admin sửa nội dung bình luận (xóa chữ tục, link quảng cáo...). Không đổi số sao, không đánh dấu "đã sửa". */
    @Transactional
    public void editComment(int reviewId, String text) {
        String t = clean(text, "Bình luận");
        productIdOf(reviewId);
        jdbc.update("UPDATE dbo.Reviews SET Comment = ? WHERE ReviewId = ?", t.isEmpty() ? null : t, reviewId);
    }

    /** Xóa hẳn 1 đánh giá. */
    @Transactional
    public void delete(int reviewId) {
        int productId = productIdOf(reviewId);
        jdbc.update("DELETE FROM dbo.Reviews WHERE ReviewId = ?", reviewId);
        refreshRating(productId);
    }

    /** Ẩn mọi đánh giá của CÙNG tài khoản cho CÙNG sản phẩm với đánh giá này (xử lý spam một lượt). */
    @Transactional
    public int hideSameAccount(int reviewId) {
        List<Map<String, Object>> rows = jdbc.queryForList(
                "SELECT ProductId, AccountId FROM dbo.Reviews WHERE ReviewId = ?", reviewId);
        if (rows.isEmpty()) {
            throw new ShopException("Không tìm thấy đánh giá.");
        }
        int productId = number(rows.get(0).get("ProductId"));
        int accountId = number(rows.get(0).get("AccountId"));
        int changed = jdbc.update(
                "UPDATE dbo.Reviews SET IsVisible = 0 WHERE ProductId = ? AND AccountId = ? AND IsVisible = 1",
                productId, accountId);
        refreshRating(productId);
        return changed;
    }

    // ---------- helpers ----------

    private static String clean(String text, String label) {
        String t = text == null ? "" : text.trim();
        if (t.length() > MAX_TEXT) {
            throw new ShopException(label + " tối đa " + MAX_TEXT + " ký tự.");
        }
        return t;
    }

    private int productIdOf(int reviewId) {
        List<Integer> ids = jdbc.queryForList(
                "SELECT ProductId FROM dbo.Reviews WHERE ReviewId = ?", Integer.class, reviewId);
        if (ids.isEmpty()) {
            throw new ShopException("Không tìm thấy đánh giá (có thể đã bị xóa).");
        }
        return ids.get(0);
    }

    private void refreshRating(int productId) {
        jdbc.update("EXEC dbo.sp_RefreshProductRating ?", productId);
    }

    private static int number(Object value) {
        return value instanceof Number n ? n.intValue() : 0;
    }
}