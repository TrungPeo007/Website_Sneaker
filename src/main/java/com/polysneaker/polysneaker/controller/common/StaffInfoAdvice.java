package com.polysneaker.polysneaker.controller.common;

import com.polysneaker.polysneaker.dto.LoginUser;

import jakarta.servlet.http.HttpSession;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ModelAttribute;

import java.util.HashMap;
import java.util.Map;

/** Đưa tên người đang đăng nhập và tên nhân viên sang các trang nội bộ. */
@ControllerAdvice
public class StaffInfoAdvice {

    private final JdbcTemplate jdbc;

    public StaffInfoAdvice(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    /** Người đang đăng nhập: họ tên, chữ cái đầu, chức vụ. */
    @ModelAttribute("currentStaff")
    public Map<String, String> currentStaff(HttpSession session) {
        LoginUser user = staff(session);
        if (user == null) return null;

        String name = jdbc.queryForObject(
                "SELECT ISNULL(NULLIF(FullName, N''), Username) FROM dbo.Accounts WHERE AccountId = ?",
                String.class, user.getId());
        return Map.of("name", name,
                "initial", name.substring(0, 1).toUpperCase(),
                "role", roleName(user.getRole()));
    }

    /** Mã tài khoản -> họ tên, để hiện người lập và người duyệt phiếu. */
    @ModelAttribute("staffNames")
    public Map<Integer, String> staffNames(HttpSession session) {
        if (staff(session) == null) return null;

        Map<Integer, String> names = new HashMap<>();
        jdbc.query("SELECT AccountId, ISNULL(NULLIF(FullName, N''), Username) AS Name "
                        + "FROM dbo.Accounts WHERE Role <> 'CUSTOMER'",
                rs -> { names.put(rs.getInt("AccountId"), rs.getString("Name")); });
        return names;
    }

    private static LoginUser staff(HttpSession session) {
        return session.getAttribute(LoginUser.SESSION_KEY) instanceof LoginUser u
                && !"CUSTOMER".equals(u.getRole()) ? u : null;
    }

    private static String roleName(String role) {
        return switch (role) {
            case "WAREHOUSE" -> "Nhân Viên";
            case "WAREHOUSE_MANAGER" -> "Trưởng Kho";
            case "BOD" -> "Ban Giám Đốc";
            case "CENTER_MANAGER" -> "Quản Lý Chi Nhánh";
            case "SALES" -> "Bán Hàng";
            default -> "Quản Trị";
        };
    }
}