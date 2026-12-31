package com.polysneaker.polysneaker.controller.career;

import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

/** Ứng viên gửi yêu cầu làm nhân viên. Tách riêng với đăng ký khách hàng. */
@Controller
@RequestMapping("/careers")
public class CareerController {

    private final JdbcTemplate jdbc;

    public CareerController(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @GetMapping
    public String form() {
        return "careers/apply";
    }

    @PostMapping
    public String apply(@RequestParam(defaultValue = "") String email,
                        @RequestParam(defaultValue = "") String note,
                        RedirectAttributes ra) {
        String mail = email.trim();
        String text = note.trim();
        String error = null;

        if (mail.length() > 100 || !mail.matches("[^@\\s]+@[^@\\s]+\\.[^@\\s]+")) {
            error = "Email không hợp lệ.";
        } else if (text.isEmpty() || text.length() > 500) {
            error = "Hãy ghi công việc bạn muốn làm (tối đa 500 ký tự).";
        } else if (jdbc.queryForObject("SELECT COUNT(*) FROM dbo.Accounts WHERE Email = ?",
                Integer.class, mail) > 0) {
            error = "Email này đã có tài khoản, vui lòng dùng email khác.";
        } else if (jdbc.queryForObject("SELECT COUNT(*) FROM dbo.JobApplications j "
                        + "JOIN dbo.Accounts a ON a.AccountId = j.AccountId "
                        + "WHERE j.Email = ? AND j.Status = 'CREATED' AND a.IsActive = 1",
                Integer.class, mail) > 0) {
            error = "Email này đã được cấp tài khoản nhân viên.";
        } else {
            try {
                jdbc.update("INSERT INTO dbo.JobApplications (Email, Note) VALUES (?, ?)", mail, text);
            } catch (DataIntegrityViolationException e) {
                error = "Email này đang có yêu cầu chờ xử lý.";
            }
        }

        if (error != null) {
            ra.addFlashAttribute("error", error);
            ra.addFlashAttribute("email", mail);
            ra.addFlashAttribute("note", text);
        } else {
            ra.addFlashAttribute("success", "Đã gửi yêu cầu. Ban giám đốc sẽ phản hồi qua email của bạn.");
        }
        return "redirect:/careers";
    }
}