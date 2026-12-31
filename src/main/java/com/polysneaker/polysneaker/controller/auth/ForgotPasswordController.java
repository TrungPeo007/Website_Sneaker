package com.polysneaker.polysneaker.controller.auth;

import com.polysneaker.polysneaker.service.mail.EmailService;

import jakarta.servlet.http.HttpSession;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mail.MailException;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.io.Serializable;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;

/** Quên mật khẩu: nhập email -> nhận OTP -> đặt mật khẩu mới. */
@Controller
@RequestMapping("/forgot-password")
public class ForgotPasswordController {

    private static final String KEY = "RESET_PASSWORD";
    private static final SecureRandom RANDOM = new SecureRandom();

    /** Lưu trong session trong lúc chờ nhập mã. */
    private static class Reset implements Serializable {
        String email;
        String code;
        long sentAt;
        int attempts;
    }

    private final JdbcTemplate jdbc;
    private final EmailService emailService;
    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();

    public ForgotPasswordController(JdbcTemplate jdbc, EmailService emailService) {
        this.jdbc = jdbc;
        this.emailService = emailService;
    }

    @GetMapping
    public String form(HttpSession session, Model model) {
        model.addAttribute("sent", session.getAttribute(KEY) != null);
        return "forgot_password/forgot";
    }

    @PostMapping("/send")
    public String send(@RequestParam String email, HttpSession session, RedirectAttributes ra) {
        Reset old = (Reset) session.getAttribute(KEY);
        if (old != null && System.currentTimeMillis() - old.sentAt < 60_000) {
            ra.addFlashAttribute("error", "Vui lòng đợi 1 phút rồi gửi lại.");
            return "redirect:/forgot-password";
        }
        Reset r = new Reset();
        r.email = email.trim();
        r.code = String.format("%06d", RANDOM.nextInt(1_000_000));
        r.sentAt = System.currentTimeMillis();

        Integer found = jdbc.queryForObject(
                "SELECT COUNT(*) FROM dbo.Accounts WHERE Email = ? AND IsActive = 1 AND Role <> 'ADMIN'",
                Integer.class, r.email);
        if (found != null && found > 0) {
            try {
                emailService.sendResetCode(r.email, r.code);
            } catch (MailException e) {
                ra.addFlashAttribute("error", "Không gửi được email, thử lại sau.");
                return "redirect:/forgot-password";
            }
        }
        session.setAttribute(KEY, r);
        // không nói email có tồn tại hay không, tránh người lạ dò tài khoản
        ra.addFlashAttribute("success", "Nếu email đúng, mã OTP đã được gửi.");
        return "redirect:/forgot-password";
    }

    @PostMapping("/reset")
    public String reset(@RequestParam String code, @RequestParam String password,
                        @RequestParam String confirm, HttpSession session, RedirectAttributes ra) {
        Reset r = (Reset) session.getAttribute(KEY);
        if (r == null) return "redirect:/forgot-password";

        if (System.currentTimeMillis() - r.sentAt > 600_000 || r.attempts >= 5) {
            session.removeAttribute(KEY);
            ra.addFlashAttribute("error", "Mã đã hết hạn, hãy gửi mã mới.");
            return "redirect:/forgot-password";
        }
        String error = null;
        if (password.length() < 8 || password.getBytes(StandardCharsets.UTF_8).length > 72) {
            error = "Mật khẩu từ 8 đến 72 ký tự.";
        } else if (!password.equals(confirm)) {
            error = "Mật khẩu nhập lại không khớp.";
        } else if (!r.code.equals(code.trim())) {
            r.attempts++;
            error = "Mã không đúng.";
        }
        if (error != null) {
            ra.addFlashAttribute("error", error);
            return "redirect:/forgot-password";
        }

        int n = jdbc.update("UPDATE dbo.Accounts SET Password = ?, MustChangePassword = 0 "
                + "WHERE Email = ? AND IsActive = 1 AND Role <> 'ADMIN'", encoder.encode(password), r.email);
        session.removeAttribute(KEY);
        if (n == 0) {
            ra.addFlashAttribute("error", "Không đổi được mật khẩu.");
            return "redirect:/forgot-password";
        }

        String message = "Đã đổi mật khẩu và gửi về email của bạn. Hãy đăng nhập.";
        try {
            String username = jdbc.queryForObject(
                    "SELECT Username FROM dbo.Accounts WHERE Email = ?", String.class, r.email);
            emailService.sendNewPassword(r.email, username, password);
        } catch (MailException e) {
            message = "Đã đổi mật khẩu nhưng chưa gửi được email. Hãy đăng nhập.";
        }
        session.invalidate();   // đăng nhập lại bằng mật khẩu mới
        ra.addFlashAttribute("success", message);
        return "redirect:/login";
    }

    @GetMapping("/cancel")
    public String cancel(HttpSession session) {
        session.removeAttribute(KEY);
        return "redirect:/forgot-password";
    }
}