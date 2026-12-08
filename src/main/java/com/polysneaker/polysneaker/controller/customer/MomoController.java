package com.polysneaker.polysneaker.controller.customer;

import com.polysneaker.polysneaker.security.CurrentUser;
import com.polysneaker.polysneaker.service.exception.ShopException;
import com.polysneaker.polysneaker.service.orders.MomoService;
import com.polysneaker.polysneaker.service.orders.OrderService;

import jakarta.servlet.http.HttpSession;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import org.springframework.web.server.ResponseStatusException;

import java.util.Map;

/**
 * Trang thanh toán MoMo giả lập: /pay/momo/{orderId}
 * Đơn MOMO được tạo ở /checkout, sau đó khách tới đây để trả tiền từ ví.
 * Chỉ chủ đơn mới vào được; tắt cả trang bằng app.momo.fake-enabled=false.
 */
@Controller
@RequestMapping("/pay/momo")
public class MomoController {

    private final MomoService momoService;
    private final OrderService orderService;

    public MomoController(MomoService momoService, OrderService orderService) {
        this.momoService = momoService;
        this.orderService = orderService;
    }

    @GetMapping("/{orderId}")
    public String page(@PathVariable("orderId") int orderId,
                       HttpSession session, Model model) {

        CurrentUser u = CurrentUser.from(session);
        if (u == null) {
            return "redirect:/login";
        }
        if (!momoService.isEnabled()) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND);
        }

        Map<String, Object> order = orderService.myOrder(u.accountId(), orderId);
        if (order == null) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND);
        }

        // Chỉ đơn MoMo chưa trả tiền và chưa hủy mới cần trang này
        boolean needPay = "MOMO".equals(order.get("PaymentMethod"))
                && "UNPAID".equals(order.get("PaymentStatus"))
                && !"CANCELLED".equals(order.get("Status"));
        if (!needPay) {
            return "redirect:/orders/" + orderId + "/success";
        }

        long amount = ((Number) order.get("TotalAmount")).longValue();
        long balance = momoService.balance(u.accountId());

        model.addAttribute("order", order);
        model.addAttribute("lines", orderService.orderLines(orderId));
        model.addAttribute("username", u.username());
        model.addAttribute("amount", amount);
        model.addAttribute("balance", balance);
        model.addAttribute("enough", balance >= amount);

        return "customer/payment/momo";
    }

    @PostMapping("/{orderId}")
    public String pay(@PathVariable("orderId") int orderId,
                      HttpSession session, RedirectAttributes ra) {

        CurrentUser u = CurrentUser.from(session);
        if (u == null) {
            return "redirect:/login";
        }
        if (!momoService.isEnabled()) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND);
        }

        try {
            momoService.pay(u.accountId(), orderId);
        } catch (ShopException e) {
            ra.addFlashAttribute("error", e.getMessage());
            return "redirect:/pay/momo/" + orderId;
        }

        return "redirect:/orders/" + orderId + "/success";
    }
}