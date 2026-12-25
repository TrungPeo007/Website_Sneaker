package com.polysneaker.polysneaker.controller.warehouse;

import com.polysneaker.polysneaker.dto.LoginUser;
import com.polysneaker.polysneaker.service.warehouse.SupplyService;

import jakarta.servlet.http.HttpSession;
import org.springframework.dao.DataAccessException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.List;
import java.util.function.Consumer;

/** Hai phía của luồng cấp hàng: /branch (quản lý chi nhánh) và /warehouse/supply (kho). */
@Controller
public class SupplyController {

    private final SupplyService supply;
    private final JdbcTemplate jdbc;

    public SupplyController(SupplyService supply, JdbcTemplate jdbc) {
        this.supply = supply;
        this.jdbc = jdbc;
    }

    private LoginUser user(HttpSession session, String... roles) {
        Object o = session.getAttribute(LoginUser.SESSION_KEY);
        return o instanceof LoginUser u && List.of(roles).contains(u.getRole()) ? u : null;
    }

    private String act(LoginUser u, String back, RedirectAttributes ra, Consumer<LoginUser> action) {
        if (u == null) return "redirect:/login";
        try {
            action.accept(u);
            ra.addFlashAttribute("success", "Đã cập nhật.");
        } catch (IllegalArgumentException e) {
            ra.addFlashAttribute("error", e.getMessage());
        } catch (DataAccessException e) {
            ra.addFlashAttribute("error", e.getMostSpecificCause().getMessage());
        }
        return "redirect:" + back;
    }

    // ---------- Chi nhánh ----------
    @GetMapping("/branch")
    public String branch(HttpSession session, Model model) {
        LoginUser u = user(session, "CENTER_MANAGER");
        if (u == null) return "redirect:/login";
        int branchId = supply.branchOf(u.getId());
        model.addAttribute("branchName", jdbc.queryForObject(
                "SELECT BranchName FROM Branches WHERE BranchId = ?", String.class, branchId));
        model.addAttribute("variants", jdbc.queryForList(
                "SELECT d.ProductDetailId, d.Sku, p.ProductName, d.Size, ISNULL(b.Quantity, 0) AS Here "
                        + "FROM ProductDetails d JOIN Products p ON p.ProductId = d.ProductId "
                        + "LEFT JOIN BranchStocks b ON b.ProductDetailId = d.ProductDetailId AND b.BranchId = ? "
                        + "WHERE d.IsActive = 1 ORDER BY p.ProductName, d.Size", branchId));
        model.addAttribute("transfers", supply.transfers(branchId));
        model.addAttribute("lines", supply.lines(branchId));
        return "branch/requests";
    }

    @PostMapping("/branch/requests")
    public String request(@RequestParam List<Integer> detailId, @RequestParam List<Integer> quantity,
            @RequestParam(required = false) String note, HttpSession s, RedirectAttributes ra) {
        return act(user(s, "CENTER_MANAGER"), "/branch", ra,
                u -> supply.request(u.getId(), detailId, quantity, note));
    }

    @PostMapping("/branch/requests/{id}/receive")
    public String receive(@PathVariable int id, @RequestParam List<Integer> detailId,
            @RequestParam List<Integer> good, @RequestParam List<Integer> damaged,
            @RequestParam(required = false) String note, HttpSession s, RedirectAttributes ra) {
        return act(user(s, "CENTER_MANAGER"), "/branch", ra,
                u -> supply.receive(id, u.getId(), detailId, good, damaged, note));
    }

    @PostMapping("/branch/requests/{id}/cancel")
    public String cancelRequest(@PathVariable int id, HttpSession s, RedirectAttributes ra) {
        return act(user(s, "CENTER_MANAGER"), "/branch", ra,
                u -> supply.cancel(id, "REQUESTED", supply.branchOf(u.getId())));
    }

    // ---------- Kho ----------
    @GetMapping("/warehouse/supply")
    public String warehouse(HttpSession session, Model model) {
        LoginUser u = user(session, "WAREHOUSE", "WAREHOUSE_MANAGER");
        if (u == null) return "redirect:/login";
        model.addAttribute("role", u.getRole());
        model.addAttribute("transfers", supply.transfers(null));
        model.addAttribute("lines", supply.lines(null));
        return "warehouse/supply";
    }

    @PostMapping("/warehouse/supply/{id}/review")
    public String review(@PathVariable int id, @RequestParam boolean approve,
            @RequestParam(required = false) List<Integer> detailId,
            @RequestParam(required = false) List<Integer> quantity,
            @RequestParam(required = false) String note, HttpSession s, RedirectAttributes ra) {
        return act(user(s, "WAREHOUSE_MANAGER"), "/warehouse/supply", ra,
                u -> supply.review(id, u.getId(), approve, detailId, quantity, note));
    }

    @PostMapping("/warehouse/supply/{id}/ship")
    public String ship(@PathVariable int id, HttpSession s, RedirectAttributes ra) {
        return act(user(s, "WAREHOUSE"), "/warehouse/supply", ra, u -> supply.ship(id, u.getId()));
    }

    @PostMapping("/warehouse/supply/{id}/cancel")
    public String cancelApproved(@PathVariable int id, HttpSession s, RedirectAttributes ra) {
        return act(user(s, "WAREHOUSE_MANAGER"), "/warehouse/supply", ra,
                u -> supply.cancel(id, "APPROVED", null));
    }
}