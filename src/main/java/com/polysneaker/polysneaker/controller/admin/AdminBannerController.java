package com.polysneaker.polysneaker.controller.admin;

import com.polysneaker.polysneaker.dto.HeroSlide;
import com.polysneaker.polysneaker.service.banner.BannerService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

/**
 * Admin > Banner: quản lý slideshow đầu trang chủ + chữ chạy ở đáy.
 * Nhớ để /admin/** được interceptor chỉ cho ADMIN vào (giống các trang admin khác).
 */
@Controller
@RequestMapping("/admin/banners")
public class AdminBannerController {

    private static final Logger log = LoggerFactory.getLogger(AdminBannerController.class);

    // Tên view = đường dẫn tính từ /WEB-INF/views/, bỏ đuôi .jsp (đổi ở đây nếu anh đặt file chỗ khác)
    private static final String VIEW_LIST = "admin/banners/banners";
    private static final String VIEW_FORM = "admin/banners/banner-slide-form";
    private static final String REDIRECT_LIST = "redirect:/admin/banners";

    private final BannerService bannerService;

    public AdminBannerController(BannerService bannerService) {
        this.bannerService = bannerService;
    }

    // ---------- Trang chính: danh sách slide + chữ chạy ----------
    @GetMapping
    public String list(Model model) {
        model.addAttribute("slides", bannerService.findAllSlides());
        model.addAttribute("tickers", bannerService.findAllTickers());
        return VIEW_LIST;
    }

    // ---------- Slide: form thêm / sửa ----------
    @GetMapping("/slides/new")
    public String newSlide(Model model) {
        model.addAttribute("slide", new HeroSlide());
        return VIEW_FORM;
    }

    @GetMapping("/slides/{id}/edit")
    public String editSlide(@PathVariable int id, Model model, RedirectAttributes ra) {
        HeroSlide slide = bannerService.findSlide(id);
        if (slide == null) {
            ra.addFlashAttribute("error", "Không tìm thấy slide.");
            return REDIRECT_LIST;
        }
        model.addAttribute("slide", slide);
        return VIEW_FORM;
    }

    @PostMapping("/slides/save")
    public String saveSlide(@ModelAttribute("slide") HeroSlide slide,
                            @RequestParam(value = "imageFile", required = false) MultipartFile imageFile,
                            @RequestParam(value = "bgFile", required = false) MultipartFile bgFile,
                            Model model,
                            RedirectAttributes ra) {
        boolean isNew = slide.getId() == 0;
        try {
            String err = bannerService.saveSlide(slide, imageFile, bgFile);
            if (err != null) {
                model.addAttribute("error", err);
                return VIEW_FORM;
            }
        } catch (Exception e) {
            log.error("Lưu slide banner thất bại", e);
            model.addAttribute("error", "Không lưu được slide: " + e.getMessage());
            return VIEW_FORM;
        }
        ra.addFlashAttribute("success", isNew ? "Đã thêm slide mới." : "Đã cập nhật slide.");
        return REDIRECT_LIST;
    }

    @PostMapping("/slides/{id}/toggle")
    public String toggleSlide(@PathVariable int id, RedirectAttributes ra) {
        bannerService.toggleSlide(id);
        ra.addFlashAttribute("success", "Đã đổi trạng thái hiển thị của slide.");
        return REDIRECT_LIST;
    }

    @PostMapping("/slides/{id}/move")
    public String moveSlide(@PathVariable int id, @RequestParam int dir) {
        bannerService.moveSlide(id, dir);
        return REDIRECT_LIST;
    }

    @PostMapping("/slides/{id}/delete")
    public String deleteSlide(@PathVariable int id, RedirectAttributes ra) {
        bannerService.deleteSlide(id);
        ra.addFlashAttribute("success", "Đã xóa slide.");
        return REDIRECT_LIST;
    }

    // ---------- Chữ chạy ở đáy ----------
    @PostMapping("/tickers/save")
    public String saveTicker(@RequestParam(defaultValue = "0") int id,
                             @RequestParam(defaultValue = "") String content,
                             RedirectAttributes ra) {
        String err = bannerService.saveTicker(id, content);
        if (err != null) ra.addFlashAttribute("error", err);
        else ra.addFlashAttribute("success", id == 0 ? "Đã thêm dòng chữ chạy." : "Đã lưu dòng chữ chạy.");
        return REDIRECT_LIST;
    }

    @PostMapping("/tickers/{id}/toggle")
    public String toggleTicker(@PathVariable int id) {
        bannerService.toggleTicker(id);
        return REDIRECT_LIST;
    }

    @PostMapping("/tickers/{id}/move")
    public String moveTicker(@PathVariable int id, @RequestParam int dir) {
        bannerService.moveTicker(id, dir);
        return REDIRECT_LIST;
    }

    @PostMapping("/tickers/{id}/delete")
    public String deleteTicker(@PathVariable int id, RedirectAttributes ra) {
        bannerService.deleteTicker(id);
        ra.addFlashAttribute("success", "Đã xóa dòng chữ chạy.");
        return REDIRECT_LIST;
    }
}