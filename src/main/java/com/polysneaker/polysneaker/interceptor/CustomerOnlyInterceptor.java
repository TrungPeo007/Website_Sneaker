package com.polysneaker.polysneaker.interceptor;

import com.polysneaker.polysneaker.dto.LoginUser;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;

/** Chặn tài khoản nội bộ (ADMIN, BOD, kho...) dùng các chức năng mua hàng của khách. */
@Component
public class CustomerOnlyInterceptor implements HandlerInterceptor {

    private static final String MSG =
            "Tài khoản quản trị không thể mua hàng. Hãy đăng nhập bằng tài khoản khách hàng.";

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler)
            throws Exception {

        HttpSession session = request.getSession(false);
        Object o = (session == null) ? null : session.getAttribute(LoginUser.SESSION_KEY);

        // Chưa đăng nhập: để LoginRequiredInterceptor xử lý. Khách hàng: cho qua.
        if (!(o instanceof LoginUser user) || "CUSTOMER".equals(user.getRole())) {
            return true;
        }

        String path = request.getRequestURI().substring(request.getContextPath().length());

        // Xem đánh giá sản phẩm thì ai cũng được; chỉ chặn gửi / sửa / xóa đánh giá
        if (path.startsWith("/api/reviews") && "GET".equalsIgnoreCase(request.getMethod())) {
            return true;
        }

        // Các API (giỏ hàng, đánh giá...): trả JSON cùng khuôn mẫu với CartApiController,
        // giỏ rỗng + ok=false + lý do, để cart-drawer.js và JS đánh giá không bị lỗi.
        String accept = request.getHeader("Accept");
        boolean wantsJson = path.startsWith("/api/")
                || "XMLHttpRequest".equals(request.getHeader("X-Requested-With"))
                || (accept != null && accept.contains("application/json"));

        if (wantsJson) {
            response.setStatus(HttpServletResponse.SC_OK);
            response.setContentType("application/json;charset=UTF-8");
            response.getWriter().write(
                    "{\"ok\":false,\"login\":false,\"staff\":true,\"message\":\"" + MSG + "\","
                  + "\"count\":0,\"subtotal\":0,\"items\":[]}");
            return false;
        }

        // Trang thường: đưa về trang quản trị (ADMIN) hoặc trang chủ
        response.sendRedirect(request.getContextPath() + ("ADMIN".equals(user.getRole()) ? "/admin" : "/"));
        return false;
    }
}