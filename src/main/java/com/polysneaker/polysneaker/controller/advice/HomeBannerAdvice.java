package com.polysneaker.polysneaker.controller.advice;

import com.polysneaker.polysneaker.service.banner.BannerService;
import jakarta.servlet.http.HttpServletRequest;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DataAccessException;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ModelAttribute;

/**
 * Nạp dữ liệu banner cho TRANG CHỦ mà không phải sửa HomeController.
 * Chỉ chạy khi đường dẫn là "/", "/home" hoặc "/index"; trang khác bỏ qua ngay.
 * Nếu anh đặt trang chủ ở đường dẫn khác thì thêm vào danh sách bên dưới.
 */
@ControllerAdvice
public class HomeBannerAdvice {

    private static final Logger log = LoggerFactory.getLogger(HomeBannerAdvice.class);

    private final BannerService bannerService;

    public HomeBannerAdvice(BannerService bannerService) {
        this.bannerService = bannerService;
    }

    @ModelAttribute
    public void loadHeroBanner(HttpServletRequest request, Model model) {
        String path = request.getRequestURI().substring(request.getContextPath().length());
        if (!"/".equals(path) && !"/home".equals(path) && !"/index".equals(path)) return;

        try {
            model.addAttribute("heroSlides", bannerService.findActiveSlides());
            model.addAttribute("heroTickers", bannerService.findActiveTickers());
        } catch (DataAccessException e) {
            // Chưa chạy script SQL v16 thì trang chủ vẫn mở được, chỉ không có banner
            log.error("Không đọc được banner trang chủ (đã chạy script SQL v16 chưa?)", e);
        }
    }
}