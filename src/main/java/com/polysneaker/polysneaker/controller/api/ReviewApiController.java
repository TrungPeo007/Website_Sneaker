package com.polysneaker.polysneaker.controller.api;

import com.polysneaker.polysneaker.security.CurrentUser;
import com.polysneaker.polysneaker.service.exception.ShopException;
import com.polysneaker.polysneaker.service.reviews.ReviewService;
import jakarta.servlet.http.HttpSession;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.LinkedHashMap;
import java.util.Map;

/**
 * Đánh giá sản phẩm cho khách (trang /products/{id}).
 * Xem đánh giá: ai cũng xem được. Gửi / xóa: phải đăng nhập bằng tài khoản CUSTOMER.
 * Chưa đăng nhập thì trả về login = true để trang hiện popup "Bạn cần đăng nhập"
 * (cùng kiểu trả lời với CartApiController).
 *
 * 1 tài khoản đánh giá bao nhiêu lần cũng được: mỗi lần gửi là 1 đánh giá mới.
 * Mỗi đánh giá của chính mình có "mine" = true để trang hiện nút Xóa.
 */
@RestController
@RequestMapping("/api/reviews")
public class ReviewApiController {

    private final ReviewService reviewService;

    public ReviewApiController(ReviewService reviewService) {
        this.reviewService = reviewService;
    }

    // =====================================================
    // GET: tổng quan + một trang đánh giá
    // =====================================================
    @GetMapping
    public Map<String, Object> list(@RequestParam("productId") int productId,
                                    @RequestParam(name = "star", defaultValue = "0") int star,
                                    @RequestParam(name = "page", defaultValue = "0") int page,
                                    HttpSession session) {
        CurrentUser user = CurrentUser.from(session);
        Integer accountId = user == null ? null : user.accountId();

        Map<String, Object> pageData = reviewService.page(productId, star, page, accountId);

        Map<String, Object> res = new LinkedHashMap<>();
        res.put("ok", true);
        res.put("loggedIn", user != null);
        res.put("canReview", user != null && isCustomer(user));
        res.put("summary", reviewService.summary(productId));
        res.put("reviews", pageData.get("reviews"));
        res.put("hasMore", pageData.get("hasMore"));
        return res;
    }

    // =====================================================
    // POST: gửi 1 đánh giá mới (đánh giá nhiều lần được)
    // =====================================================
    @PostMapping("/save")
    public Map<String, Object> save(@RequestParam("productId") int productId,
                                    @RequestParam("rating") int rating,
                                    @RequestParam(name = "comment", defaultValue = "") String comment,
                                    HttpSession session) {
        CurrentUser user = CurrentUser.from(session);
        if (user == null) {
            return notLoggedIn();
        }
        if (!isCustomer(user)) {
            return result(false, "Chỉ tài khoản khách hàng mới đánh giá được sản phẩm.");
        }
        try {
            reviewService.save(productId, user.accountId(), rating, comment);
            return result(true, "Cảm ơn bạn đã đánh giá!");
        } catch (ShopException e) {
            return result(false, e.getMessage());
        }
    }

    // =====================================================
    // POST: xóa 1 đánh giá của chính mình (theo reviewId)
    // =====================================================
    @PostMapping("/delete")
    public Map<String, Object> delete(@RequestParam("reviewId") int reviewId,
                                      HttpSession session) {
        CurrentUser user = CurrentUser.from(session);
        if (user == null) {
            return notLoggedIn();
        }
        try {
            reviewService.deleteMine(reviewId, user.accountId());
            return result(true, "Đã xóa đánh giá của bạn.");
        } catch (ShopException e) {
            return result(false, e.getMessage());
        }
    }

    // ---------- helpers ----------

    private static boolean isCustomer(CurrentUser user) {
        return "CUSTOMER".equalsIgnoreCase(user.role());
    }

    private static Map<String, Object> notLoggedIn() {
        Map<String, Object> res = new LinkedHashMap<>();
        res.put("ok", false);
        res.put("login", true);
        res.put("message", "Bạn cần đăng nhập để đánh giá sản phẩm.");
        return res;
    }

    private static Map<String, Object> result(boolean ok, String message) {
        Map<String, Object> res = new LinkedHashMap<>();
        res.put("ok", ok);
        res.put("login", false);
        res.put("message", message);
        return res;
    }
}