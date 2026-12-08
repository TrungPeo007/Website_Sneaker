package com.polysneaker.polysneaker.service.admin;

import com.polysneaker.polysneaker.security.CurrentUser;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Quản lý tài khoản khách hàng (JdbcTemplate, SQL Server).
 * Chỉ thao tác trên tài khoản Role = 'CUSTOMER' nên không thể khóa nhầm ADMIN /
 * BOD / Kho.
 * Khóa = IsActive = 0. AccountService.login và LoginRequiredInterceptor đã chặn
 * tài khoản bị khóa.
 */
@Service
public class AdminCustomerService {

    private static final int PAGE_SIZE = 15;

    private final JdbcTemplate jdbc;

    public AdminCustomerService(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    /** 3 thẻ thống kê trên đầu trang. */
    public Map<String, Object> overview() {
        return jdbc.queryForMap("SELECT COUNT(*) AS TotalCustomers, "
                + "ISNULL(SUM(CASE WHEN IsActive = 1 THEN 1 ELSE 0 END), 0) AS ActiveCustomers, "
                + "ISNULL(SUM(CASE WHEN IsActive = 0 THEN 1 ELSE 0 END), 0) AS LockedCustomers "
                + "FROM dbo.Accounts WHERE Role = 'CUSTOMER'");
    }

    /**
     * Danh sách khách có lọc + phân trang.
     * status: "active" | "locked" | rỗng (tất cả). q: tìm theo username hoặc email.
     * Trả về: customers, total, totalPages, page (số trang bắt đầu từ 0).
     */
    public Map<String, Object> customers(String status, String q, int page) {
        StringBuilder where = new StringBuilder(" WHERE Role = 'CUSTOMER'");
        List<Object> args = new ArrayList<>();

        if ("active".equals(status)) {
            where.append(" AND IsActive = 1");
        } else if ("locked".equals(status)) {
            where.append(" AND IsActive = 0");
        }
        if (q != null && !q.isBlank()) {
            where.append(" AND (Username LIKE ? OR Email LIKE ?)");
            String k = "%" + q.trim() + "%";
            args.add(k);
            args.add(k);
        }

        Integer count = jdbc.queryForObject("SELECT COUNT(*) FROM dbo.Accounts" + where,
                Integer.class, args.toArray());
        int total = count == null ? 0 : count;
        int totalPages = Math.max(1, (int) Math.ceil(total / (double) PAGE_SIZE));
        int current = Math.min(Math.max(page, 0), totalPages - 1);

        List<Object> pageArgs = new ArrayList<>(args);
        pageArgs.add(current * PAGE_SIZE);
        pageArgs.add(PAGE_SIZE);
        List<Map<String, Object>> rows = jdbc.queryForList(
                "SELECT AccountId, Username, Email, IsActive, CreatedAt FROM dbo.Accounts" + where
                        + " ORDER BY AccountId DESC OFFSET ? ROWS FETCH NEXT ? ROWS ONLY",
                pageArgs.toArray());

        Map<String, Object> out = new HashMap<>();
        out.put("customers", rows);
        out.put("total", total);
        out.put("totalPages", totalPages);
        out.put("page", current);
        return out;
    }

    /**
     * Khóa (active = false) hoặc mở khóa (active = true) một khách hàng, ghi nhật
     * ký.
     * Trả về username để controller hiện thông báo. Lỗi nghiệp vụ ném
     * IllegalArgumentException.
     */
    @Transactional
    public String setActive(int accountId, boolean active, CurrentUser admin) {
        List<Map<String, Object>> found = jdbc.queryForList(
                "SELECT Username, Role FROM dbo.Accounts WHERE AccountId = ?", accountId);
        if (found.isEmpty()) {
            throw new IllegalArgumentException("Không tìm thấy tài khoản");
        }
        String username = String.valueOf(found.get(0).get("Username"));
        if (!"CUSTOMER".equals(String.valueOf(found.get(0).get("Role")))) {
            throw new IllegalArgumentException("Chỉ quản lý được tài khoản khách hàng");
        }

        jdbc.update("UPDATE dbo.Accounts SET IsActive = ? WHERE AccountId = ?", active, accountId);
        audit(admin, active ? "CUSTOMER_UNLOCK" : "CUSTOMER_LOCK", username,
                (active ? "Mở khóa" : "Khóa") + " tài khoản khách hàng " + username);
        return username;
    }

    private void audit(CurrentUser u, String action, String target, String detail) {
        jdbc.update(
                "INSERT INTO dbo.AuditLogs (AccountId, Username, Role, Action, Target, Detail) VALUES (?,?,?,?,?,?)",
                u.accountId(), u.username(), u.role(), action, target, detail);
    }
}