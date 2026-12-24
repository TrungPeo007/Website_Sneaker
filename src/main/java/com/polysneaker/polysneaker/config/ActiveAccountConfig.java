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

/** Tài khoản hoặc chi nhánh vừa bị khóa thì đá ra ngay, không đợi hết phiên. */
@Configuration
public class ActiveAccountConfig implements WebMvcConfigurer {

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
                    return true; // controller tự chuyển về /login
                }
                Integer ok = jdbc.queryForObject(
                        "SELECT COUNT(*) FROM Accounts a LEFT JOIN Branches b ON b.BranchId = a.BranchId "
                                + "WHERE a.AccountId = ? AND a.IsActive = 1 AND ISNULL(b.IsActive, 1) = 1",
                        Integer.class, user.getId());
                if (ok != null && ok == 1) return true;
                session.invalidate();
                res.sendRedirect(req.getContextPath() + "/login");
                return false;
            }
        }).addPathPatterns("/warehouse/**", "/bod/**", "/branch/**", "/pos/**");
    }
}