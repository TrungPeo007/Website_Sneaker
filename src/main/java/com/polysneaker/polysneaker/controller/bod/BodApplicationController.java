package com.polysneaker.polysneaker.controller.bod;

import com.polysneaker.polysneaker.dto.LoginUser;
import com.polysneaker.polysneaker.service.mail.EmailService;

import jakarta.servlet.http.HttpSession;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mail.MailException;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.security.SecureRandom;
import java.text.Normalizer;
import java.util.List;

/** Trang Ứng Viên chỉ duyệt. Tạo tài khoản gửi từ form ở trang Tài Khoản. */
@Controller
@RequestMapping("/bod/applications")
public class BodApplicationController {

    private static final List<String> ROLES =
            List.of("CENTER_MANAGER", "WAREHOUSE", "WAREHOUSE_MANAGER");
    private static final String COMPANY_DOMAIN = "@polysneaker.net.vn";
    private static final String CHARS =
            "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789!@#$%*-_=+?";
    private static final SecureRandom RANDOM = new SecureRandom();

    private final JdbcTemplate jdbc;
    private final EmailService email;
    private final TransactionTemplate tx;
    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();

    public BodApplicationController(JdbcTemplate jdbc, EmailService email, PlatformTransactionManager manager) {
        this.jdbc = jdbc;
        this.email = email;
        this.tx = new TransactionTemplate(manager);
    }

    private LoginUser bod(HttpSession session) {
        Object o = session.getAttribute(LoginUser.SESSION_KEY);
        return o instanceof LoginUser u && "BOD".equals(u.getRole()) ? u : null;
    }

    @GetMapping
    public String list(HttpSession session, Model model) {
        if (bod(session) == null) return "redirect:/login";
        model.addAttribute("apps", jdbc.queryForList(
                "SELECT j.ApplicationId, j.Email, j.Note, j.Status, j.CreatedAt, a.Username "
                        + "FROM JobApplications j LEFT JOIN Accounts a ON a.AccountId = j.AccountId "
                        + "ORDER BY CASE j.Status WHEN 'PENDING' THEN 0 WHEN 'APPROVED' THEN 1 ELSE 2 END, "
                        + "j.ApplicationId DESC"));
        return "bod/applications";
    }

    /** Bước 1: duyệt và báo cho ứng viên. */
    @PostMapping("/{id}/approve")
    public String approve(@PathVariable int id, HttpSession session, RedirectAttributes ra) {
        LoginUser user = bod(session);
        if (user == null) return "redirect:/login";
        int n = jdbc.update("UPDATE JobApplications SET Status = 'APPROVED', ReviewedBy = ?, ReviewedAt = GETDATE() "
                + "WHERE ApplicationId = ? AND Status = 'PENDING'", user.getId(), id);
        if (n == 0) return back(ra, "error", "Đơn này đã được xử lý.");
        audit(user, "APPLICATION_APPROVE", "Application #" + id);
        try {
            email.sendApplicationApproved(emailOf(id));
        } catch (MailException e) {
            return back(ra, "error", "Đã duyệt nhưng gửi email thất bại.");
        }
        return back(ra, "success", "Đã duyệt và gửi email cho ứng viên.");
    }

    @PostMapping("/{id}/reject")
    public String reject(@PathVariable int id, HttpSession session, RedirectAttributes ra) {
        LoginUser user = bod(session);
        if (user == null) return "redirect:/login";
        int n = jdbc.update("UPDATE JobApplications SET Status = 'REJECTED', ReviewedBy = ?, ReviewedAt = GETDATE() "
                + "WHERE ApplicationId = ? AND Status IN ('PENDING', 'APPROVED')", user.getId(), id);
        if (n == 0) return back(ra, "error", "Đơn này đã được xử lý.");
        audit(user, "APPLICATION_REJECT", "Application #" + id);
        return back(ra, "success", "Đã từ chối.");
    }

    /**
     * Bước 2: cấp tài khoản cho ứng viên.
     * Email chính là email cá nhân (nhận mật khẩu, OTP). Email công ty lưu riêng.
     */
    @PostMapping("/account")
    public String createAccount(@RequestParam int applicationId, @RequestParam String username,
            @RequestParam String companyEmail,
            @RequestParam(required = false) String fullName, @RequestParam String role,
            @RequestParam(required = false) Integer branchId, HttpSession session, RedirectAttributes ra) {
        LoginUser user = bod(session);
        if (user == null) return "redirect:/login";
        // gộp khoảng trắng thừa, chuẩn hóa dấu tiếng Việt
        String name = Normalizer.normalize(username.trim().replaceAll("\\s+", " "), Normalizer.Form.NFC);
        String company = companyEmail.trim();
        boolean manager = "CENTER_MANAGER".equals(role);
        String error = null;
        if (name.length() < 2 || name.length() > 50) error = "Tên đăng nhập từ 2 đến 50 ký tự.";
        else if (company.length() > 100 || !company.matches("[A-Za-z0-9._-]+" + COMPANY_DOMAIN.replace(".", "\\.")))
            error = "Email công ty phải có đuôi " + COMPANY_DOMAIN;
        else if (!ROLES.contains(role)) error = "Vai trò không hợp lệ.";
        else if (manager && branchId == null) error = "Chọn chi nhánh cho quản lý.";
        if (error != null) return accounts(ra, "error", error);

        String password = randomPassword();
        String personal;
        try {
            personal = tx.execute(status -> {
                // giữ đơn trước để bấm 2 lần không tạo 2 tài khoản
                if (jdbc.update("UPDATE JobApplications SET Status = 'CREATED' "
                        + "WHERE ApplicationId = ? AND Status = 'APPROVED'", applicationId) == 0) {
                    throw new IllegalStateException("Đơn chưa duyệt hoặc đã tạo tài khoản.");
                }
                String to = emailOf(applicationId);
                Integer accountId = jdbc.queryForObject(
                        "INSERT INTO Accounts (Username, Password, Email, CompanyEmail, Role, FullName, BranchId, MustChangePassword) "
                                + "OUTPUT inserted.AccountId VALUES (?, ?, ?, ?, ?, ?, ?, 1)",
                        Integer.class, name, encoder.encode(password), to, company, role, fullName,
                        manager ? branchId : null);
                jdbc.update("UPDATE JobApplications SET AccountId = ? WHERE ApplicationId = ?",
                        accountId, applicationId);
                return to;
            });
        } catch (IllegalStateException e) {
            return accounts(ra, "error", e.getMessage());
        } catch (DataIntegrityViolationException e) {
            return accounts(ra, "error", "Trùng tên đăng nhập / email công ty, hoặc chi nhánh đã có quản lý.");
        }
        audit(user, "ACCOUNT_CREATE", name);
        try {
            email.sendStaffWelcome(personal, name, password, company);
        } catch (MailException e) {
            return accounts(ra, "error", "Đã tạo tài khoản nhưng gửi email thất bại. Hãy đặt lại mật khẩu và báo cho nhân viên.");
        }
        return accounts(ra, "success", "Đã tạo tài khoản và gửi tới " + personal + ".");
    }

    private String accounts(RedirectAttributes ra, String type, String message) {
        ra.addFlashAttribute(type, message);
        return "redirect:/bod/accounts";
    }

    private static String randomPassword() {
        StringBuilder s = new StringBuilder();
        for (int i = 0; i < 32; i++) s.append(CHARS.charAt(RANDOM.nextInt(CHARS.length())));
        return s.toString();
    }

    private String emailOf(int id) {
        return jdbc.queryForObject("SELECT Email FROM JobApplications WHERE ApplicationId = ?", String.class, id);
    }

    private void audit(LoginUser user, String action, String target) {
        jdbc.update("INSERT INTO AuditLogs (AccountId, Username, Role, Action, Target) VALUES (?, ?, ?, ?, ?)",
                user.getId(), user.getUsername(), user.getRole(), action, target);
    }

    private String back(RedirectAttributes ra, String type, String message) {
        ra.addFlashAttribute(type, message);
        return "redirect:/bod/applications";
    }
}