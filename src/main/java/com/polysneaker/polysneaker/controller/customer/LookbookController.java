package com.polysneaker.polysneaker.controller.customer;

import com.polysneaker.polysneaker.dto.LookbookDto;
import com.polysneaker.polysneaker.service.lookbooks.LookbookService;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;

/**
 * Bộ sưu tập cho khách (không cần đăng nhập):
 *   /lookbooks              danh sách
 *   /lookbooks/{id}         chi tiết theo id (số)
 *   /lookbooks/{slug}       chi tiết theo slug (bắt đầu bằng chữ cái, vd: thu-dong-2026)
 * Chỉ bộ sưu tập đang được phép công khai (Published, trong khoảng thời gian hiển thị).
 */
@Controller
public class LookbookController {

    private static final int RELATED_LIMIT = 3;

    private final LookbookService service;

    public LookbookController(LookbookService service) {
        this.service = service;
    }

    @GetMapping("/lookbooks")
    public String list(Model model) {
        model.addAttribute("lookbooks", service.findActive());
        return "customer/lookbooks/lookbooks";
    }

    @GetMapping("/lookbooks/{id:\\d+}")
    public String detailById(@PathVariable Integer id, Model model) {
        return render(service.findPublicDetail(id).orElse(null), model);
    }

    @GetMapping("/lookbooks/{slug:[a-z][a-z0-9-]*}")
    public String detailBySlug(@PathVariable String slug, Model model) {
        return render(service.findPublicDetailBySlug(slug).orElse(null), model);
    }

    private String render(LookbookDto lb, Model model) {
        if (lb == null) return "redirect:/lookbooks";       // không có, đang nháp, lưu trữ hoặc ngoài thời gian hiển thị

        Integer id = lb.getId();
        model.addAttribute("lookbook", lb);
        model.addAttribute("photos", service.photosOf(id));
        model.addAttribute("products", service.productsOf(id));
        model.addAttribute("highlights", service.highlightsOf(id));
        model.addAttribute("others", service.findActive().stream()
                .filter(x -> !x.getId().equals(id))
                .limit(RELATED_LIMIT)
                .toList());
        return "customer/lookbooks/lookbook-detail";
    }
}