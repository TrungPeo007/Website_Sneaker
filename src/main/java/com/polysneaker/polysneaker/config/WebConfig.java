package com.polysneaker.polysneaker.config;

import com.polysneaker.polysneaker.interceptor.CustomerOnlyInterceptor;
import com.polysneaker.polysneaker.interceptor.LoginRequiredInterceptor;

import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

/**
 * Đăng ký interceptor cho các trang mua hàng:
 *  1) LoginRequiredInterceptor : chưa đăng nhập thì chuyển về trang đăng nhập.
 *  2) CustomerOnlyInterceptor  : tài khoản nội bộ (ADMIN, BOD, kho...) không được mua hàng.
 */
@Configuration
public class WebConfig implements WebMvcConfigurer {

    private final LoginRequiredInterceptor loginRequired;
    private final CustomerOnlyInterceptor customerOnly;

    public WebConfig(LoginRequiredInterceptor loginRequired,
                     CustomerOnlyInterceptor customerOnly) {
        this.loginRequired = loginRequired;
        this.customerOnly = customerOnly;
    }

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        // Giữ nguyên như cũ: bắt đăng nhập
        registry.addInterceptor(loginRequired)
                .addPathPatterns("/cart/**", "/checkout/**", "/orders/**");

        // Mới: chỉ CUSTOMER mới dùng các chức năng mua hàng (đăng ký SAU để chạy sau bước kiểm tra đăng nhập)
        registry.addInterceptor(customerOnly)
                .addPathPatterns("/cart/**", "/api/cart/**", "/checkout/**", "/orders/**",
                                 "/momo/**", "/discount/**", "/api/reviews/**");
    }
}