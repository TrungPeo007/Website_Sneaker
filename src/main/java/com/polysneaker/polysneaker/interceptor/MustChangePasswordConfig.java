package com.polysneaker.polysneaker.interceptor;

import com.polysneaker.polysneaker.dto.LoginUser;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.springframework.context.annotation.Configuration;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.servlet.HandlerInterceptor;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.io.IOException;

/** Tài khoản còn mật khẩu tạm thì chưa được dùng hệ thống. */
@Configuration
public class MustChangePasswordConfig implements WebMvcConfigurer {

    private final JdbcTemplate jdbc;

    public MustChangePasswordConfig(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(new HandlerInterceptor() {
            @Override
            public boolean preHandle(HttpServletRequest req, HttpServletResponse res, Object handler)
                    throws IOException {
                HttpSession session = req.getSession(false);
                if (session == null
                        || !(session.getAttribute(LoginUser.SESSION_KEY) instanceof LoginUser user)) {
                    return true;
                }
                Integer must = jdbc.queryForObject(
                        "SELECT COUNT(*) FROM dbo.Accounts WHERE AccountId = ? AND MustChangePassword = 1",
                        Integer.class, user.getId());
                if (must == null || must == 0) return true;
                session.invalidate();
                res.sendRedirect(req.getContextPath() + "/forgot-password?required");
                return false;
            }
        }).addPathPatterns("/**")
          .excludePathPatterns("/forgot-password/**", "/forgot-password", "/logout", "/static/**", "/error");
    }
}