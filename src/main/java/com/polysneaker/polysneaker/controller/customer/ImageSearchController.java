package com.polysneaker.polysneaker.controller.customer;

import com.polysneaker.polysneaker.service.imagesearch.ImageSearchService;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.multipart.MultipartFile;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.util.List;

@Controller
public class ImageSearchController {

    private final ImageSearchService imageSearchService;

    public ImageSearchController(ImageSearchService imageSearchService) {
        this.imageSearchService = imageSearchService;
    }

    @PostMapping("/search/image")
    public String searchByImage(@RequestParam("image") MultipartFile image, Model model) {
        model.addAttribute("activeMenu", "shop");
        model.addAttribute("imageMode", true);
        model.addAttribute("keyword", "");
        model.addAttribute("currentAudience", "");

        try {
            BufferedImage img = image.isEmpty() ? null : ImageIO.read(image.getInputStream());
            if (img == null) {
                model.addAttribute("products", List.of());
                model.addAttribute("imageError", "Không đọc được ảnh. Hãy chọn file JPG, PNG hoặc GIF.");
            } else {
                var result = imageSearchService.findSimilar(img, 12);
                model.addAttribute("products", result.products());
                model.addAttribute("palette", result.palette());
            }
        } catch (Exception e) {
            model.addAttribute("products", List.of());
            model.addAttribute("imageError", "Có lỗi khi xử lý ảnh, anh thử ảnh khác nhé.");
        }
        return "customer/products/shop";
    }
}