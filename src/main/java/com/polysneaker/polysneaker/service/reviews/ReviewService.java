package com.polysneaker.polysneaker.service.reviews;

import com.polysneaker.polysneaker.service.exception.ShopException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.sql.Timestamp;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Đánh giá sản phẩm (sao + bình luận) cho khách.
 * Dùng JdbcTemplate giống ProductService (phần ảnh phụ), đọc / ghi thẳng bảng dbo.Reviews.
 * Cần đã chạy script SQL v14 (v13: cột IsVisible, AdminReply, RepliedAt, UpdatedAt và thủ tục
 * dbo.sp_RefreshProductRating; v14: bỏ ràng buộc 1 tài khoản / 1 sản phẩm / 1 đánh giá).
 *
 * Quy tắc: 1 tài khoản đánh giá bao nhiêu lần cũng được. Mỗi lần gửi là 1 dòng mới
 * (có CreatedAt riêng). Khách chỉ xóa được đánh giá của chính mình.
 */
@Service
public class ReviewService {

    private static final int PAGE_SIZE = 5;          // mỗi lần hiện 5 đánh giá
    private static final int MAX_COMMENT = 1000;     // cột Comment trong DB dài tối đa 1000 ký tự
    private static final DateTimeFormatter DATE_FORMAT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    private final JdbcTemplate jdbcTemplate;

    public ReviewService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    // ---------- Đọc ----------

    /** Điểm trung bình + số đánh giá + số lượng từng mức sao (chỉ tính đánh giá đang hiện). */
    @Transactional(readOnly = true)
    public Map<String, Object> summary(int productId) {
        int[] counts = new int[6];   // dùng vị trí 1..5
        List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                "SELECT Rating, COUNT(*) AS Total FROM dbo.Reviews "
                        + "WHERE ProductId = ? AND IsVisible = 1 GROUP BY Rating",
                productId);
        for (Map<String, Object> row : rows) {
            int rating = number(row.get("Rating"));
            if (rating >= 1 && rating <= 5) {
                counts[rating] = number(row.get("Total"));
            }
        }

        int total = 0;
        int sum = 0;
        for (int star = 1; star <= 5; star++) {
            total += counts[star];
            sum += counts[star] * star;
        }
        double average = total == 0 ? 0 : Math.round(sum * 10.0 / total) / 10.0;

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("average", average);
        result.put("total", total);
        // Thứ tự: 5 sao, 4 sao, 3 sao, 2 sao, 1 sao
        result.put("counts", List.of(counts[5], counts[4], counts[3], counts[2], counts[1]));
        return result;
    }

    /** Một trang đánh giá (mới nhất trước). star = 0 là tất cả, 1..5 là lọc theo số sao. */
    @Transactional(readOnly = true)
    public Map<String, Object> page(int productId, int star, int page, Integer currentAccountId) {
        int safePage = Math.max(page, 0);

        StringBuilder sql = new StringBuilder(
                "SELECT r.ReviewId, r.AccountId, r.Rating, r.Comment, r.CreatedAt, r.UpdatedAt, "
                        + "r.AdminReply, r.RepliedAt, a.Username "
                        + "FROM dbo.Reviews r JOIN dbo.Accounts a ON a.AccountId = r.AccountId "
                        + "WHERE r.ProductId = ? AND r.IsVisible = 1");
        List<Object> args = new ArrayList<>();
        args.add(productId);
        if (star >= 1 && star <= 5) {
            sql.append(" AND r.Rating = ?");
            args.add(star);
        }
        sql.append(" ORDER BY r.CreatedAt DESC, r.ReviewId DESC OFFSET ? ROWS FETCH NEXT ? ROWS ONLY");
        args.add(safePage * PAGE_SIZE);
        args.add(PAGE_SIZE + 1);   // lấy dư 1 dòng để biết còn trang sau hay không

        List<Map<String, Object>> rows = jdbcTemplate.queryForList(sql.toString(), args.toArray());
        boolean hasMore = rows.size() > PAGE_SIZE;

        List<Map<String, Object>> reviews = new ArrayList<>();
        for (int i = 0; i < rows.size() && i < PAGE_SIZE; i++) {
            Map<String, Object> row = rows.get(i);
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("id", number(row.get("ReviewId")));
            item.put("name", (String.valueOf(row.get("Username"))));
            item.put("mine", currentAccountId != null && currentAccountId == number(row.get("AccountId")));
            item.put("rating", number(row.get("Rating")));
            item.put("comment", row.get("Comment"));
            item.put("createdAt", formatDate(row.get("CreatedAt")));
            item.put("edited", row.get("UpdatedAt") != null);
            item.put("reply", row.get("AdminReply"));
            item.put("replyAt", formatDate(row.get("RepliedAt")));
            reviews.add(item);
        }

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("reviews", reviews);
        result.put("hasMore", hasMore);
        return result;
    }

    // ---------- Ghi ----------

    /** Thêm 1 đánh giá mới. Tài khoản đã đánh giá sản phẩm này rồi vẫn được đánh giá thêm. */
    @Transactional
    public void save(int productId, int accountId, int rating, String comment) {
        if (rating < 1 || rating > 5) {
            throw new ShopException("Vui lòng chọn từ 1 đến 5 sao.");
        }
        String text = comment == null ? "" : comment.trim();
        if (text.length() > MAX_COMMENT) {
            throw new ShopException("Bình luận tối đa " + MAX_COMMENT + " ký tự.");
        }
        String value = text.isEmpty() ? null : text;
        requireActiveProduct(productId);

        jdbcTemplate.update(
                "INSERT INTO dbo.Reviews (ProductId, AccountId, Rating, Comment) VALUES (?, ?, ?, ?)",
                productId, accountId, rating, value);
        refreshRating(productId);
    }

    /** Khách xóa 1 đánh giá của chính mình (theo ReviewId). */
    @Transactional
    public void deleteMine(int reviewId, int accountId) {
        List<Integer> products = jdbcTemplate.queryForList(
                "SELECT ProductId FROM dbo.Reviews WHERE ReviewId = ? AND AccountId = ?",
                Integer.class, reviewId, accountId);
        if (products.isEmpty()) {
            throw new ShopException("Không tìm thấy đánh giá của bạn để xóa.");
        }
        jdbcTemplate.update("DELETE FROM dbo.Reviews WHERE ReviewId = ? AND AccountId = ?", reviewId, accountId);
        refreshRating(products.get(0));
    }

    /** Tính lại AvgRating + ReviewCount của sản phẩm (nhãn "Được yêu thích" dựa vào hai cột này). */
    private void refreshRating(int productId) {
        jdbcTemplate.update("EXEC dbo.sp_RefreshProductRating ?", productId);
    }

    private void requireActiveProduct(int productId) {
        Integer found = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM dbo.Products WHERE ProductId = ? AND IsActive = 1",
                Integer.class, productId);
        if (found == null || found == 0) {
            throw new ShopException("Sản phẩm không tồn tại hoặc đã ngừng bán.");
        }
    }

    // ---------- helpers ----------

    private static int number(Object value) {
        return value instanceof Number n ? n.intValue() : 0;
    }

    // private static String maskName(String name) {
    //     if (name == null || name.isBlank()) {
    //         return "Khách hàng";
    //     }
    //     String n = name.trim();
    //     if (n.length() <= 2) {
    //         return n.charAt(0) + "***";
    //     }
    //     return n.charAt(0) + "*****" + n.charAt(n.length() - 1);
    // }

    private static String formatDate(Object value) {
        if (value instanceof Timestamp t) {
            return t.toLocalDateTime().format(DATE_FORMAT);
        }
        return null;
    }
}