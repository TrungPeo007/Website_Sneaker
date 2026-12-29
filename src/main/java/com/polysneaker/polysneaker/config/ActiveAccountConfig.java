package com.polysneaker.polysneaker.config;

import com.polysneaker.polysneaker.dto.LoginUser;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.springframework.context.annotation.Configuration;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.servlet.HandlerInterceptor;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.util.Map;

/** Mỗi khu chỉ đúng một role vào được. Tài khoản hoặc chi nhánh bị khóa thì đá ra ngay. */
@Configuration
public class ActiveAccountConfig implements WebMvcConfigurer {

    private static final Map<String, String> AREA_ROLE = Map.of(
            "warehouse", "WAREHOUSE",
            "warehouse-manager", "WAREHOUSE_MANAGER",
            "bod", "BOD",
            "branch", "CENTER_MANAGER",
            "pos", "SALES");

    private final JdbcTemplate jdbc;

    public ActiveAccountConfig(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(new HandlerInterceptor() {
            @Override
            public boolean preHandle(HttpServletRequest req, HttpServletResponse res, Object handler)
                    throws Exception {
                HttpSession session = req.getSession(false);
                if (session == null || !(session.getAttribute(LoginUser.SESSION_KEY) instanceof LoginUser user)) {
                    res.sendRedirect(req.getContextPath() + "/login");
                    return false;
                }
                Integer ok = jdbc.queryForObject(
                        "SELECT COUNT(*) FROM Accounts a LEFT JOIN Branches b ON b.BranchId = a.BranchId "
                                + "WHERE a.AccountId = ? AND a.IsActive = 1 AND ISNULL(b.IsActive, 1) = 1",
                        Integer.class, user.getId());
                if (ok == null || ok != 1) {
                    session.invalidate();
                    res.sendRedirect(req.getContextPath() + "/login");
                    return false;
                }

                String path = req.getRequestURI().substring(req.getContextPath().length());
                String area = path.split("/")[1];
                if (user.getRole().equals(AREA_ROLE.get(area))) return true;

                // trưởng kho bấm link cũ của khu nhân viên thì đưa sang trang tương ứng
                if ("GET".equals(req.getMethod()) && "warehouse".equals(area)
                        && "WAREHOUSE_MANAGER".equals(user.getRole())
                        && path.matches("/warehouse/(dashboard|stock|supply|receipts(/\\d+)?)")) {
                    res.sendRedirect(req.getContextPath() + path.replaceFirst("/warehouse", "/warehouse-manager"));
                    return false;
                }
                res.sendError(HttpServletResponse.SC_FORBIDDEN, "Bạn không có quyền vào khu này");
                return false;
            }
        }).addPathPatterns("/warehouse/**", "/warehouse-manager/**", "/bod/**", "/branch/**", "/pos/**");
    }
}