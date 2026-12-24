package com.polysneaker.polysneaker.controller.bod;

import com.polysneaker.polysneaker.dto.LoginUser;

import jakarta.servlet.http.HttpSession;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.List;

/** Khu BOD: tạo, khóa chi nhánh và tài khoản nội bộ. */
@Controller
@RequestMapping("/bod")
public class BodController {

    private static final List<String> CREATABLE = List.of("CENTER_MANAGER", "WAREHOUSE", "WAREHOUSE_MANAGER");

    private final JdbcTemplate jdbc;
    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();

    public BodController(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    private LoginUser bod(HttpSession session) {
        Object o = session.getAttribute(LoginUser.SESSION_KEY);
        return o instanceof LoginUser u && "BOD".equals(u.getRole()) ? u : null;
    }

    private void audit(LoginUser user, String action, String target) {
        jdbc.update("INSERT INTO AuditLogs (AccountId, Username, Role, Action, Target) VALUES (?, ?, ?, ?, ?)",
                user.getId(), user.getUsername(), user.getRole(), action, target);
    }

    // ---------- Chi nhánh ----------
    @GetMapping({ "", "/branches" })
    public String branches(HttpSession session, Model model) {
        if (bod(session) == null) return "redirect:/login";
        model.addAttribute("branches", jdbc.queryForList(
                "SELECT b.BranchId, b.BranchName, b.Address, b.Phone, b.IsActive, a.Username AS Manager "
                        + "FROM Branches b LEFT JOIN Accounts a ON a.BranchId = b.BranchId "
                        + "AND a.Role = 'CENTER_MANAGER' AND a.IsActive = 1 ORDER BY b.BranchId"));
        return "bod/branches";
    }

    @PostMapping("/branches")
    public String createBranch(@RequestParam String name, @RequestParam(required = false) String address,
            @RequestParam(required = false) String phone, HttpSession session, RedirectAttributes ra) {
        LoginUser user = bod(session);
        if (user == null) return "redirect:/login";
        if (name.isBlank()) {
            ra.addFlashAttribute("error", "Nhập tên chi nhánh.");
            return "redirect:/bod/branches";
        }
        try {
            jdbc.update("INSERT INTO Branches (BranchName, Address, Phone) VALUES (?, ?, ?)",
                    name.trim(), address, phone);
            audit(user, "BRANCH_CREATE", name.trim());
            ra.addFlashAttribute("success", "Đã tạo chi nhánh.");
        } catch (DataIntegrityViolationException e) {
            ra.addFlashAttribute("error", "Tên chi nhánh đã có hoặc dữ liệu quá dài.");
        }
        return "redirect:/bod/branches";
    }

    @PostMapping("/branches/{id}/toggle")
    public String toggleBranch(@PathVariable int id, HttpSession session, RedirectAttributes ra) {
        LoginUser user = bod(session);
        if (user == null) return "redirect:/login";
        jdbc.update("UPDATE Branches SET IsActive = 1 - IsActive WHERE BranchId = ?", id);
        audit(user, "BRANCH_TOGGLE", "Branch #" + id);
        ra.addFlashAttribute("success", "Đã cập nhật chi nhánh.");
        return "redirect:/bod/branches";
    }

    // ---------- Tài khoản ----------
    @GetMapping("/accounts")
    public String accounts(HttpSession session, Model model) {
        if (bod(session) == null) return "redirect:/login";
        model.addAttribute("accounts", jdbc.queryForList(
                "SELECT a.AccountId, a.Username, a.FullName, a.Email, a.Role, a.IsActive, b.BranchName "
                        + "FROM Accounts a LEFT JOIN Branches b ON b.BranchId = a.BranchId "
                        + "WHERE a.Role IN ('CENTER_MANAGER', 'WAREHOUSE', 'WAREHOUSE_MANAGER', 'SALES') "
                        + "ORDER BY a.Role, a.Username"));
        model.addAttribute("branches", jdbc.queryForList(
                "SELECT BranchId, BranchName FROM Branches WHERE IsActive = 1 ORDER BY BranchName"));
        return "bod/accounts";
    }

    @PostMapping("/accounts")
    public String createAccount(@RequestParam String username, @RequestParam String password,
            @RequestParam String email, @RequestParam(required = false) String fullName,
            @RequestParam String role, @RequestParam(required = false) Integer branchId,
            HttpSession session, RedirectAttributes ra) {
        LoginUser user = bod(session);
        if (user == null) return "redirect:/login";

        String error = null;
        if (!username.matches("[A-Za-z0-9._]{4,50}")) error = "Tên đăng nhập 4-50 ký tự: chữ, số, dấu chấm, gạch dưới.";
        else if (password.length() < 8 || password.length() > 72) error = "Mật khẩu từ 8 đến 72 ký tự.";
        else if (!email.matches("\\S+@\\S+\\.\\S+")) error = "Email không hợp lệ.";
        else if (!CREATABLE.contains(role)) error = "Vai trò không hợp lệ.";
        else if ("CENTER_MANAGER".equals(role) && branchId == null) error = "Chọn chi nhánh cho quản lý.";

        if (error == null) {
            try {
                jdbc.update("INSERT INTO Accounts (Username, Password, Email, Role, FullName, BranchId) "
                        + "VALUES (?, ?, ?, ?, ?, ?)",
                        username, encoder.encode(password), email.trim(), role, fullName,
                        "CENTER_MANAGER".equals(role) ? branchId : null);
                audit(user, "ACCOUNT_CREATE", username);
                ra.addFlashAttribute("success", "Đã tạo tài khoản " + username + ".");
            } catch (DataIntegrityViolationException e) {
                error = "Trùng tên đăng nhập / email, hoặc chi nhánh đã có quản lý.";
            }
        }
        if (error != null) ra.addFlashAttribute("error", error);
        return "redirect:/bod/accounts";
    }

    @PostMapping("/accounts/{id}/toggle")
    public String toggleAccount(@PathVariable int id, HttpSession session, RedirectAttributes ra) {
        LoginUser user = bod(session);
        if (user == null) return "redirect:/login";
        try {
            // không đụng tới BOD, ADMIN, khách hàng
            int n = jdbc.update("UPDATE Accounts SET IsActive = 1 - IsActive WHERE AccountId = ? "
                    + "AND Role IN ('CENTER_MANAGER', 'WAREHOUSE', 'WAREHOUSE_MANAGER', 'SALES')", id);
            if (n == 1) audit(user, "ACCOUNT_TOGGLE", "Account #" + id);
            ra.addFlashAttribute("success", "Đã cập nhật tài khoản.");
        } catch (DataIntegrityViolationException e) {
            ra.addFlashAttribute("error", "Chi nhánh này đang có quản lý khác, khóa người đó trước.");
        }
        return "redirect:/bod/accounts";
    }
}