package com.polysneaker.polysneaker.controller.admin;

import com.polysneaker.polysneaker.security.CurrentUser;
import com.polysneaker.polysneaker.service.admin.AdminCustomerService;
import jakarta.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.Map;

/** Trang admin: danh sách tài khoản khách hàng, khóa (ban) / mở khóa. */
@Controller
@RequestMapping("/admin/customers")
public class AdminCustomerController {

    private final AdminCustomerService service;

    public AdminCustomerController(AdminCustomerService service) {
        this.service = service;
    }

    @GetMapping
    public String index(@ModelAttribute("filter") CustomerFilter filter,
                        HttpSession session,
                        Model model) {
        if (!canManage(session)) {
            return "redirect:/login";
        }
        Map<String, Object> data = service.customers(filter.getStatus(), filter.getQ(), filter.getPage());

        model.addAttribute("overview", service.overview());
        model.addAttribute("customers", data.get("customers"));
        model.addAttribute("totalRows", data.get("total"));
        model.addAttribute("totalPages", data.get("totalPages"));
        model.addAttribute("currentPage", data.get("page"));
        return "admin/customers/customers";
    }

    @PostMapping("/status")
    public String status(@RequestParam("accountId") int accountId,
                         @RequestParam("active") boolean active,
                         @ModelAttribute CustomerFilter filter,
                         HttpSession session,
                         RedirectAttributes ra) {
        CurrentUser admin = CurrentUser.from(session);
        if (admin == null || !admin.isManager()) {
            return "redirect:/login";
        }
        try {
            String name = service.setActive(accountId, active, admin);
            ra.addFlashAttribute("msg", active
                    ? "Đã mở khóa tài khoản " + name + "."
                    : "Đã khóa tài khoản " + name + ". Khách không đăng nhập hoặc mua hàng được nữa.");
        } catch (IllegalArgumentException e) {
            ra.addFlashAttribute("error", e.getMessage());
        }
        return back(filter);
    }

    /** Chỉ ADMIN / BOD (CurrentUser.MANAGER_ROLES) được vào. */
    private static boolean canManage(HttpSession session) {
        CurrentUser u = CurrentUser.from(session);
        return u != null && u.isManager();
    }

    private static String back(CustomerFilter filter) {
        return "redirect:/admin/customers?" + filter.toQuery();
    }
}