package com.polysneaker.polysneaker.controller.admin;

import com.polysneaker.polysneaker.service.exception.ShopException;
import com.polysneaker.polysneaker.service.reviews.AdminReviewService;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.Map;

/** Trang admin: thống kê đánh giá, xếp hạng sản phẩm yêu thích, quản lý (ẩn / hiện / trả lời / sửa / xóa) đánh giá. */
@Controller
@RequestMapping("/admin/reviews")
public class AdminReviewController {

    private static final int TOP_LIMIT = 10;

    private final AdminReviewService service;

    public AdminReviewController(AdminReviewService service) {
        this.service = service;
    }

    @GetMapping
    public String index(@ModelAttribute("filter") ReviewFilter filter, Model model) {
        Map<String, Object> data = service.reviews(
                filter.getStar(), filter.getStatus(), filter.getQ(), filter.getPage());

        model.addAttribute("overview", service.overview());
        model.addAttribute("top", service.topProducts(
                filter.getMinReviews(), filter.getAudience(), filter.getSort(), TOP_LIMIT));
        model.addAttribute("reviews", data.get("reviews"));
        model.addAttribute("totalRows", data.get("total"));
        model.addAttribute("totalPages", data.get("totalPages"));
        model.addAttribute("currentPage", data.get("page"));
        return "admin/reviews/reviews";
    }

    @PostMapping("/visibility")
    public String visibility(@RequestParam("reviewId") int reviewId,
                             @RequestParam("visible") boolean visible,
                             @ModelAttribute ReviewFilter filter,
                             RedirectAttributes ra) {
        try {
            service.setVisible(reviewId, visible);
            ra.addFlashAttribute("msg", visible
                    ? "Đã hiện lại đánh giá."
                    : "Đã ẩn đánh giá (không còn tính vào điểm trung bình).");
        } catch (ShopException e) {
            ra.addFlashAttribute("error", e.getMessage());
        }
        return back(filter);
    }

    @PostMapping("/reply")
    public String reply(@RequestParam("reviewId") int reviewId,
                        @RequestParam(name = "reply", defaultValue = "") String reply,
                        @ModelAttribute ReviewFilter filter,
                        RedirectAttributes ra) {
        try {
            service.reply(reviewId, reply);
            ra.addFlashAttribute("msg", reply.isBlank() ? "Đã xóa câu trả lời." : "Đã lưu câu trả lời.");
        } catch (ShopException e) {
            ra.addFlashAttribute("error", e.getMessage());
        }
        return back(filter);
    }

    @PostMapping("/edit")
    public String edit(@RequestParam("reviewId") int reviewId,
                       @RequestParam(name = "comment", defaultValue = "") String comment,
                       @ModelAttribute ReviewFilter filter,
                       RedirectAttributes ra) {
        try {
            service.editComment(reviewId, comment);
            ra.addFlashAttribute("msg", "Đã cập nhật nội dung bình luận.");
        } catch (ShopException e) {
            ra.addFlashAttribute("error", e.getMessage());
        }
        return back(filter);
    }

    @PostMapping("/delete")
    public String delete(@RequestParam("reviewId") int reviewId,
                         @ModelAttribute ReviewFilter filter,
                         RedirectAttributes ra) {
        try {
            service.delete(reviewId);
            ra.addFlashAttribute("msg", "Đã xóa đánh giá.");
        } catch (ShopException e) {
            ra.addFlashAttribute("error", e.getMessage());
        }
        return back(filter);
    }

    @PostMapping("/hide-same")
    public String hideSame(@RequestParam("reviewId") int reviewId,
                           @ModelAttribute ReviewFilter filter,
                           RedirectAttributes ra) {
        try {
            int n = service.hideSameAccount(reviewId);
            ra.addFlashAttribute("msg", "Đã ẩn " + n + " đánh giá của tài khoản này cho sản phẩm.");
        } catch (ShopException e) {
            ra.addFlashAttribute("error", e.getMessage());
        }
        return back(filter);
    }

    private static String back(ReviewFilter filter) {
        return "redirect:/admin/reviews?" + filter.toQuery() + "#reviews";
    }
}