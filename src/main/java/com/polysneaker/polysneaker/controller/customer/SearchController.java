package com.polysneaker.polysneaker.controller.customer;

import com.polysneaker.polysneaker.repository.CategoryRepository;
import com.polysneaker.polysneaker.repository.ProductRepository;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

@Controller
public class SearchController {

    private final ProductRepository productRepository;
    private final CategoryRepository categoryRepository;

    public SearchController(ProductRepository productRepository, CategoryRepository categoryRepository) {
        this.productRepository = productRepository;
        this.categoryRepository = categoryRepository;
    }

    @GetMapping("/search")
    public String search(@RequestParam(required = false) Integer category,
                         @RequestParam(required = false) String keyword,
                         @RequestParam(required = false) String audience,
                         Model model) {
        String kw = keyword == null ? "" : keyword.trim();

        // Không nhập gì và không chọn gợi ý thì về trang sản phẩm thường
        if (kw.isEmpty() && category == null) {
            return "redirect:/shop";
        }

        String aud = normalizeAudience(audience);

        model.addAttribute("activeMenu", "shop");
        model.addAttribute("searchMode", true);
        model.addAttribute("products", productRepository.searchForShop(category, aud, kw));
        model.addAttribute("keyword", kw);
        model.addAttribute("currentAudience", aud == null ? "" : aud);
        if (category != null) {
            categoryRepository.findById(category)
                    .ifPresent(c -> model.addAttribute("currentCategory", c));
        }
        return "customer/products/shop";
    }

    private static String normalizeAudience(String value) {
        if (value == null) return null;
        String v = value.trim().toUpperCase();
        return ("ADULT".equals(v) || "KIDS".equals(v)) ? v : null;
    }
}