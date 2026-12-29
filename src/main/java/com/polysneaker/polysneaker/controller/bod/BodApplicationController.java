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
import java.util.List;
import java.util.Map;

/** BOD duyệt ứng viên và tạo tài khoản nội bộ. */
@Controller
@RequestMapping("/bod/applications")
public class BodApplicationController {

    private static final List<String> ROLES =
            List.of("WAREHOUSE", "WAREHOUSE_MANAGER", "CENTER_MANAGER", "SALES");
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
        List<Map<String, Object>> apps = jdbc.queryForList(
                "SELECT j.ApplicationId, j.Email, j.Note, j.Status, j.CreatedAt, a.Username, a.MustChangePassword "
                        + "FROM JobApplications j LEFT JOIN Accounts a ON a.AccountId = j.AccountId "
                        + "ORDER BY CASE j.Status WHEN 'PENDING' THEN 0 WHEN 'APPROVED' THEN 1 ELSE 2 END, "
                        + "j.ApplicationId DESC");
        for (Map<String, Object> a : apps) {
            String mail = (String) a.get("Email");
            a.put("Suggest", mail.substring(0, mail.indexOf('@')).replaceAll("[^A-Za-z0-9._]", ""));
        }
        model.addAttribute("apps", apps);
        model.addAttribute("branches", jdbc.queryForList(
                "SELECT BranchId, BranchName FROM Branches WHERE IsActive = 1 ORDER BY BranchName"));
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

    /** Bước 2: tạo tài khoản với mật khẩu ngẫu nhiên rồi gửi mail chào mừng. */
    @PostMapping("/{id}/account")
    public String createAccount(@PathVariable int id, @RequestParam String username, @RequestParam String role,
            @RequestParam(required = false) Integer branchId, HttpSession session, RedirectAttributes ra) {
        LoginUser user = bod(session);
        if (user == null) return "redirect:/login";
        String name = username.trim();
        boolean needBranch = "CENTER_MANAGER".equals(role) || "SALES".equals(role);
        if (!name.matches("[A-Za-z0-9._]{4,50}")) {
            return back(ra, "error", "Tên đăng nhập 4-50 ký tự: chữ, số, dấu chấm, gạch dưới.");
        }
        if (!ROLES.contains(role)) return back(ra, "error", "Vai trò không hợp lệ.");
        if (needBranch && branchId == null) return back(ra, "error", "Vai trò này phải chọn chi nhánh.");

        String password = randomPassword();
        String mail;
        try {
            mail = tx.execute(status -> {
                // giữ đơn trước để bấm 2 lần không tạo 2 tài khoản
                if (jdbc.update("UPDATE JobApplications SET Status = 'CREATED' "
                        + "WHERE ApplicationId = ? AND Status = 'APPROVED'", id) == 0) {
                    throw new IllegalStateException("Đơn chưa duyệt hoặc đã tạo tài khoản.");
                }
                String to = emailOf(id);
                Integer branch = needBranch ? branchId : null;
                Integer accountId = jdbc.queryForObject(
                        "INSERT INTO Accounts (Username, Password, Email, Role, BranchId, ManagerId, MustChangePassword) "
                                + "OUTPUT inserted.AccountId VALUES (?, ?, ?, ?, ?, "
                                + "(SELECT TOP 1 AccountId FROM Accounts WHERE ? = 'SALES' AND BranchId = ? "
                                + "AND Role = 'CENTER_MANAGER' AND IsActive = 1), 1)",
                        Integer.class, name, encoder.encode(password), to, role, branch, role, branch);
                jdbc.update("UPDATE JobApplications SET AccountId = ? WHERE ApplicationId = ?", accountId, id);
                return to;
            });
        } catch (IllegalStateException e) {
            return back(ra, "error", e.getMessage());
        } catch (DataIntegrityViolationException e) {
            return back(ra, "error", "Trùng tên đăng nhập / email, hoặc chi nhánh đã có quản lý.");
        }
        audit(user, "ACCOUNT_CREATE", name);
        return sendWelcome(mail, name, password, ra);
    }

    /** Mail lỗi hoặc ứng viên làm mất: cấp mật khẩu mới rồi gửi lại. */
    @PostMapping("/{id}/resend")
    public String resend(@PathVariable int id, HttpSession session, RedirectAttributes ra) {
        LoginUser user = bod(session);
        if (user == null) return "redirect:/login";
        var rows = jdbc.queryForList(
                "SELECT a.AccountId, a.Username, a.Email FROM JobApplications j "
                        + "JOIN Accounts a ON a.AccountId = j.AccountId "
                        + "WHERE j.ApplicationId = ? AND a.MustChangePassword = 1", id);
        if (rows.isEmpty()) return back(ra, "error", "Tài khoản này đã đổi mật khẩu.");
        var acc = rows.get(0);
        String password = randomPassword();
        jdbc.update("UPDATE Accounts SET Password = ? WHERE AccountId = ?",
                encoder.encode(password), acc.get("AccountId"));
        audit(user, "ACCOUNT_RESEND", (String) acc.get("Username"));
        return sendWelcome((String) acc.get("Email"), (String) acc.get("Username"), password, ra);
    }

    private String sendWelcome(String to, String username, String password, RedirectAttributes ra) {
        try {
            email.sendStaffWelcome(to, username, password);
        } catch (MailException e) {
            return back(ra, "error", "Tài khoản đã tạo nhưng gửi email thất bại. Bấm Gửi lại.");
        }
        return back(ra, "success", "Đã gửi tài khoản tới " + to + ".");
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