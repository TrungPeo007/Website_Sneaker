package com.polysneaker.polysneaker.interceptor;

import com.polysneaker.polysneaker.dto.LoginUser;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.springframework.context.annotation.Configuration;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.servlet.HandlerInterceptor;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.ViewControllerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.io.IOException;

/** Đăng nhập bằng mật khẩu tạm: vẫn vào được, chỉ nhắc đổi mật khẩu 1 lần. */
@Configuration
public class MustChangePasswordConfig implements WebMvcConfigurer {

    private static final String SHOWN = "TEMP_PASSWORD_SHOWN";

    private final JdbcTemplate jdbc;

    public MustChangePasswordConfig(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void addViewControllers(ViewControllerRegistry registry) {
        registry.addViewController("/temp-password").setViewName("forgot_password/temp");
    }

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(new HandlerInterceptor() {
            @Override
            public boolean preHandle(HttpServletRequest req, HttpServletResponse res, Object handler)
                    throws IOException {
                HttpSession session = req.getSession(false);
                String accept = req.getHeader("Accept");
                // chỉ nhắc khi mở một trang, không chặn gửi form hay tải ảnh
                if (session == null || session.getAttribute(SHOWN) != null
                        || !"GET".equals(req.getMethod())
                        || accept == null || !accept.contains("text/html")
                        || !(session.getAttribute(LoginUser.SESSION_KEY) instanceof LoginUser user)) {
                    return true;
                }
                Integer must = jdbc.queryForObject(
                        "SELECT COUNT(*) FROM dbo.Accounts WHERE AccountId = ? AND MustChangePassword = 1",
                        Integer.class, user.getId());
                if (must == null || must == 0) return true;

                session.setAttribute(SHOWN, true);
                String query = req.getQueryString();
                session.setAttribute("afterNotice",
                        req.getRequestURI() + (query == null ? "" : "?" + query));
                res.sendRedirect(req.getContextPath() + "/temp-password");
                return false;
            }
        }).addPathPatterns("/**")
          .excludePathPatterns("/temp-password", "/forgot-password/**", "/forgot-password",
                  "/logout", "/static/**", "/error", "/favicon.ico");
    }
}