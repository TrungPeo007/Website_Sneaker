package com.polysneaker.polysneaker.controller.customer;

import com.polysneaker.polysneaker.repository.CategoryRepository;
import com.polysneaker.polysneaker.repository.ProductRepository;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

@Controller
public class ShopController {

    private final ProductRepository productRepository;
    private final CategoryRepository categoryRepository;

    public ShopController(ProductRepository productRepository, CategoryRepository categoryRepository) {
        this.productRepository = productRepository;
        this.categoryRepository = categoryRepository;
    }

    @GetMapping("/shop")
    public String shop(@RequestParam(required = false) Integer category,
                       @RequestParam(required = false) String keyword,
                       @RequestParam(required = false) String audience,
                       Model model) {
        String kw = keyword == null ? "" : keyword.trim();
        String aud = normalizeAudience(audience);   // "ADULT", "KIDS" hoặc null (tất cả)

        model.addAttribute("activeMenu", "shop");   // để header tô sáng mục "Sản Phẩm"
        model.addAttribute("products", productRepository.searchForShop(category, aud, kw));
        model.addAttribute("keyword", kw);
        model.addAttribute("currentAudience", aud == null ? "" : aud);
        if (category != null) {
            categoryRepository.findById(category)
                    .ifPresent(c -> model.addAttribute("currentCategory", c));
        }
        return "customer/products/shop";
    }

    /** Chỉ nhận ADULT hoặc KIDS (không phân biệt hoa thường), giá trị lạ thì coi như "tất cả". */
    private static String normalizeAudience(String value) {
        if (value == null) return null;
        String v = value.trim().toUpperCase();
        return ("ADULT".equals(v) || "KIDS".equals(v)) ? v : null;
    }
}