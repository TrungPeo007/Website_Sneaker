package com.polysneaker.polysneaker.controller.customer;

import com.polysneaker.polysneaker.dto.LoginUser;
import com.polysneaker.polysneaker.security.CurrentUser;
import com.polysneaker.polysneaker.service.Cart.Cart;
import com.polysneaker.polysneaker.service.Cart.CartService;
import com.polysneaker.polysneaker.service.discount.DiscountService;
import com.polysneaker.polysneaker.service.discount.DiscountService.DiscountException;
import com.polysneaker.polysneaker.service.exception.ShopException;
import com.polysneaker.polysneaker.service.orders.OrderService;

import jakarta.servlet.http.HttpSession;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Set;

@Controller
public class CheckoutController {

    private static final String STAFF_MSG =
            "Tài khoản quản trị không thể mua hàng. Hãy đăng nhập bằng tài khoản khách hàng.";

    private final CartService cartService;
    private final OrderService orderService;
    private final DiscountService discountService;

    public CheckoutController(
            CartService cartService,
            OrderService orderService,
            DiscountService discountService) {

        this.cartService = cartService;
        this.orderService = orderService;
        this.discountService = discountService;
    }

    /** true nếu đang đăng nhập bằng tài khoản nội bộ (ADMIN, BOD, kho...). Chỉ CUSTOMER mới được mua hàng. */
    private boolean isStaff(HttpSession session) {
        Object o = session.getAttribute(LoginUser.SESSION_KEY);
        return o instanceof LoginUser lu && !"CUSTOMER".equals(lu.getRole());
    }

    /**
     * Hiển thị trang thanh toán.
     */
    @GetMapping("/checkout")
    public String checkoutPage(
            @RequestParam(name = "items", required = false) String items,
            HttpSession session,
            Model model,
            RedirectAttributes ra) {

        CurrentUser u = CurrentUser.from(session);

        if (u == null) {
            return "redirect:/login";
        }

        // Tài khoản nội bộ không được thanh toán
        if (isStaff(session)) {
            ra.addFlashAttribute("error", STAFF_MSG);
            return "redirect:/";
        }

        Cart cart = cartService.load(
                u.accountId(),
                CartService.parseIds(items)
        );

        if (cart.items().isEmpty()) {
            ra.addFlashAttribute(
                    "error",
                    "Chưa có sản phẩm nào để thanh toán"
            );

            return "redirect:/cart";
        }

        fill(
                model,
                cart,
                orderService.checkoutForm(u.accountId()),
                u.accountId()
        );

        return "customer/checkout/checkout";
    }

    /**
     * Xử lý đặt hàng.
     */
    @PostMapping("/checkout")
    public String checkout(
            @RequestParam Map<String, String> p,
            HttpSession session,
            Model model,
            RedirectAttributes ra) {

        CurrentUser u = CurrentUser.from(session);

        if (u == null) {
            return "redirect:/login";
        }

        // Tài khoản nội bộ không được đặt hàng (chặn cả khi gửi form thủ công)
        if (isStaff(session)) {
            ra.addFlashAttribute("error", STAFF_MSG);
            return "redirect:/";
        }

        Set<Integer> ids = CartService.parseIds(
                p.get("items")
        );

        try {

            int orderId = orderService.placeOrder(
                    u.accountId(),
                    ids,
                    p
            );

            return "redirect:/orders/" + orderId + "/success";

        } catch (ShopException | DiscountException e) {

            Cart cart = cartService.load(
                    u.accountId(),
                    ids
            );

            if (cart.items().isEmpty()) {

                ra.addFlashAttribute(
                        "error",
                        e.getMessage()
                );

                return "redirect:/cart";
            }

            model.addAttribute(
                    "error",
                    e.getMessage()
            );

            fill(
                    model,
                    cart,
                    p,
                    u.accountId()
            );

            return "customer/checkout/checkout";
        }
    }

    /**
     * Đưa dữ liệu giỏ hàng và voucher sang checkout.jsp.
     */
    private void fill(
            Model model,
            Cart cart,
            Map<String, String> form,
            int accountId) {

        List<String> ids = new ArrayList<>();

        for (Map<String, Object> it : cart.items()) {

            ids.add(
                    String.valueOf(it.get("CartItemId"))
            );
        }

        model.addAttribute("items", cart.items());

        model.addAttribute(
                "itemIds",
                String.join(",", ids)
        );

        model.addAttribute(
                "subtotal",
                cart.subtotal()
        );

        model.addAttribute("f", form);

        // Danh sách voucher của tài khoản đang đăng nhập
        model.addAttribute(
                "vouchers",
                discountService.myVouchers(accountId)
        );
    }
}