package com.polysneaker.polysneaker.service.mail;

import jakarta.mail.MessagingException;
import jakarta.mail.internet.MimeMessage;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.ClassPathResource;
import org.springframework.mail.MailPreparationException;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;

import java.io.UnsupportedEncodingException;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.sql.Timestamp;
import java.text.NumberFormat;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Locale;
import java.util.Map;

@Service
public class EmailService {

    private static final String COMPANY = "Công ty cổ phần giày Poly Sneaker";

    private static final Locale VI_LOCALE = new Locale("vi", "VN");

    private static final DateTimeFormatter DATE_FORMAT =
            DateTimeFormatter.ofPattern("HH:mm dd/MM/yyyy");

    private final JavaMailSender mailSender;
    private final EmailTemplate template;

    @Value("${app.mail.from}")
    private String from;

    // Địa chỉ trang web, dùng cho các nút bấm trong email
    @Value("${app.base-url:http://localhost:8080}")
    private String baseUrl;

    public EmailService(JavaMailSender mailSender, EmailTemplate template) {
        this.mailSender = mailSender;
        this.template = template;
    }

    // ===== EMAIL 1: MÃ OTP ĐĂNG KÝ =====

    public void sendRegisterCode(String to, String username, String code) {
        if (isBlank(to) || isBlank(code)) {
            return;
        }

        String content = "<p class=\"hello\">Xin chào " + escape(username) + ",</p>"
                + "<h1>Xác thực đăng ký</h1>"
                + "<p>" + COMPANY + " gửi bạn mã OTP như sau:</p>"
                + "<div class=\"otp\">" + escape(code) + "</div>"
                + "<p>Mã có hiệu lực trong <b>10 phút</b>.</p>"
                + template.notice("Vui lòng không chia sẻ mã này cho bất kỳ ai. "
                        + "Nếu bạn không đăng ký, hãy bỏ qua email này.");

        send(to, "[PolySneaker] Mã OTP xác thực đăng ký: " + code, content);
    }

    // ===== EMAIL 2: ĐĂNG KÝ THÀNH CÔNG =====

    public void sendRegisterSuccess(String to, String username) {
        if (isBlank(to)) {
            return;
        }

        String content = "<h1>Đăng ký tài khoản thành công</h1>"
                + "<p>" + COMPANY
                + " xin xác nhận quý khách đã đăng ký tài khoản thành công:</p>"
                + template.info(
                        template.row("Tên đăng nhập", escape(username))
                        + template.row("Email", escape(to))
                        + template.row("Thời gian đăng ký", LocalDateTime.now().format(DATE_FORMAT)))
                + template.notice("<b>Quý khách vui lòng tải file Excel thông tin tài khoản</b> "
                        + "ở trang vừa hiển thị sau khi xác thực OTP "
                        + "để xem lại tên đăng nhập và mật khẩu đã đặt. "
                        + "Hãy cất giữ file cẩn thận và không chia sẻ cho người khác.")
                + "<p class=\"small\">Nếu không phải quý khách đăng ký, "
                + "vui lòng liên hệ hotline 1900 8899.</p>"
                + template.button("Đăng nhập ngay", baseUrl + "/login");

        send(to, "[PolySneaker] Xác nhận đăng ký tài khoản thành công", content);
    }

    // ===== EMAIL 3: ĐẶT HÀNG THÀNH CÔNG =====

    public void sendOrderSuccess(String to,
                                 Map<String, Object> order,
                                 List<Map<String, Object>> lines) {
        if (isBlank(to) || order == null) {
            return;
        }

        String orderId = value(order, "OrderId", "orderId");
        String receiverName = value(order, "ReceiverName", "receiverName");
        String note = value(order, "Note", "note");

        String content = "<p class=\"hello\">Xin chào " + escape(receiverName) + ",</p>"
                + "<h1>Đặt hàng thành công #" + escape(orderId) + "</h1>"
                + "<p>" + COMPANY + " đã nhận đơn hàng của bạn và đang chuẩn bị xử lý.</p>"
                + template.info(
                        template.row("Mã đơn hàng", "#" + escape(orderId))
                        + receiverRows(order)
                        + template.row("Thanh toán", escape(paymentMethod(order)))
                        + (note.isBlank() ? "" : template.row("Ghi chú", escape(note))))
                + itemsTable(lines)
                + template.info(buildSummaryRows(order))
                + template.button("Tiếp tục mua sắm", baseUrl + "/shop")
                + "<p class=\"small center\">Cảm ơn bạn đã mua sắm tại PolySneaker!</p>";

        send(to, "[PolySneaker] Xác nhận đơn hàng #" + orderId, content);
    }

    // ===== EMAIL 4: THANH TOÁN THÀNH CÔNG =====

    public void sendPaymentSuccess(String to,
                                   Map<String, Object> order,
                                   List<Map<String, Object>> lines) {
        if (isBlank(to) || order == null) {
            return;
        }

        String orderId = value(order, "OrderId", "orderId");
        String receiverName = value(order, "ReceiverName", "receiverName");
        String paidTime = formatDateTime(firstNonNull(order.get("PaidAt"), order.get("paidAt")));

        String content = "<p class=\"hello\">Xin chào " + escape(receiverName) + ",</p>"
                + "<h1>Thanh toán thành công đơn hàng #" + escape(orderId) + "</h1>"
                + "<p>" + COMPANY + " xác nhận đã nhận được thanh toán cho đơn hàng của bạn.</p>"
                + template.info(
                        template.row("Mã đơn hàng", "#" + escape(orderId))
                        + template.row("Trạng thái", "<span class=\"badge\">Đã thanh toán</span>")
                        + template.row("Thời gian thanh toán", escape(paidTime))
                        + template.row("Hình thức thanh toán", escape(paymentMethod(order)))
                        + receiverRows(order))
                + itemsTable(lines)
                + template.info(buildSummaryRows(order))
                + template.button("Tiếp tục mua sắm", baseUrl + "/shop")
                + "<p class=\"center small\">Đơn hàng sẽ sớm được chuyển cho đơn vị vận chuyển. "
                + "Cảm ơn bạn đã mua sắm tại PolySneaker!</p>";

        send(to, "[PolySneaker] Thanh toán thành công đơn hàng #" + orderId, content);
    }

    // ===== EMAIL 5: ỨNG VIÊN ĐƯỢC DUYỆT =====

    public void sendApplicationApproved(String to) {
        if (isBlank(to)) {
            return;
        }

        String content = "<h1>Yêu cầu của bạn đã được chấp nhận</h1>"
                + "<p>Ban giám đốc đã chấp nhận yêu cầu vào làm việc của bạn.</p>"
                + template.notice("Thông tin tài khoản nội bộ sẽ được gửi trong email tiếp theo.");

        send(to, "[PolySneaker] Ban giám đốc đã chấp nhận yêu cầu của bạn", content);
    }

    // ===== EMAIL 6: CHÀO MỪNG NHÂN VIÊN MỚI =====

    public void sendStaffWelcome(String to, String username, String password,
                                 String companyEmail) {
        if (isBlank(to) || isBlank(username) || isBlank(password)) {
            return;
        }

        String content = "<h1>Chúng tôi rất vui mừng chào mừng bạn đã gia nhập và làm việc!</h1>"
                + "<p>Thông tin tài khoản nội bộ của bạn tại " + COMPANY + ":</p>"
                + template.info(
                        template.row("Tên đăng nhập", escape(username))
                        + template.row("Email công ty", escape(companyEmail))
                        + template.row("Mật khẩu",
                                "<span class=\"break\">" + escape(password) + "</span>"))
                + template.notice("Đây là <b>mật khẩu tạm</b>. Bạn đăng nhập được ngay, sau đó hãy "
                        + "đổi mật khẩu bằng cách nhập chính email này để nhận mã OTP. "
                        + "Không chia sẻ email này cho người khác.")
                + template.button("Đến trang đăng nhập", baseUrl + "/login");

        send(to, "[PolySneaker] Chào mừng bạn gia nhập", content);
    }

    // ===== EMAIL 7: MÃ OTP QUÊN MẬT KHẨU =====

    public void sendResetCode(String to, String code) {
        if (isBlank(to) || isBlank(code)) {
            return;
        }

        String content = "<h1>Đặt lại mật khẩu</h1>"
                + "<p>" + COMPANY + " gửi bạn mã OTP để đặt mật khẩu mới:</p>"
                + "<div class=\"otp\">" + escape(code) + "</div>"
                + "<p>Mã có hiệu lực trong <b>10 phút</b>.</p>"
                + template.notice("Không chia sẻ mã này cho bất kỳ ai. "
                        + "Nếu bạn không yêu cầu, hãy bỏ qua email này.");

        send(to, "[PolySneaker] Mã OTP đặt lại mật khẩu", content);
    }

    // ===== EMAIL 8: MẬT KHẨU ĐÃ ĐỔI =====

    public void sendNewPassword(String to, String username, String password) {
        if (isBlank(to) || isBlank(password)) {
            return;
        }

        String content = "<h1>Đổi mật khẩu thành công</h1>"
                + "<p>Thông tin đăng nhập mới của bạn:</p>"
                + template.info(
                        template.row("Tên đăng nhập", escape(username))
                        + template.row("Mật khẩu mới",
                                "<span class=\"break\">" + escape(password) + "</span>"))
                + template.notice("Hãy giữ kín email này. Nếu bạn không đổi mật khẩu, "
                        + "vui lòng liên hệ hotline 1900 8899.")
                + template.button("Đăng nhập", baseUrl + "/login");

        send(to, "[PolySneaker] Mật khẩu của bạn đã được thay đổi", content);
    }

    // ===== HÀM PHỤ =====

    private void send(String to, String subject, String content) {
        try {
            MimeMessage msg = mailSender.createMimeMessage();
            MimeMessageHelper helper =
                    new MimeMessageHelper(msg, true, StandardCharsets.UTF_8.name());

            helper.setFrom(from, "PolySneaker");
            helper.setTo(to);
            helper.setSubject(subject);
            helper.setText(template.wrap(content), true);
            // Logo gửi kèm trong thư (phải đặt sau setText)
            helper.addInline("logo", new ClassPathResource("mail/logo_poly_store.png"));

            mailSender.send(msg);
        } catch (MessagingException | UnsupportedEncodingException e) {
            throw new MailPreparationException(e);
        }
    }

    private String receiverRows(Map<String, Object> order) {
        return template.row("Người nhận", escape(value(order, "ReceiverName", "receiverName")))
                + template.row("Số điện thoại", escape(value(order, "Phone", "phone")))
                + template.row("Địa chỉ giao hàng", escape(value(order, "Address", "address")));
    }

    private String itemsTable(List<Map<String, Object>> lines) {
        StringBuilder rows = new StringBuilder();

        if (lines != null) {
            for (Map<String, Object> ln : lines) {
                if (ln == null) {
                    continue;
                }

                String name = str(firstNonNull(
                        ln.get("ProductName"), ln.get("productName"), "Sản phẩm"));
                String size = formatSize(firstNonNull(ln.get("Size"), ln.get("size")));
                int qty = toInt(firstNonNull(ln.get("Quantity"), ln.get("quantity"), 0));
                BigDecimal unitPrice = toMoney(firstNonNull(
                        ln.get("UnitPrice"), ln.get("unitPrice"), 0));
                Object rawTotal = firstNonNull(ln.get("LineTotal"), ln.get("lineTotal"));
                BigDecimal lineTotal = rawTotal != null
                        ? toMoney(rawTotal)
                        : unitPrice.multiply(BigDecimal.valueOf(qty));

                rows.append("<tr><td class=\"name\"><span class=\"strong\">")
                        .append(escape(name))
                        .append("</span>")
                        .append(size.isEmpty()
                                ? ""
                                : "<span class=\"size\">Size: " + escape(size) + "</span>")
                        .append("</td><td class=\"qty\">").append(qty)
                        .append("</td><td>").append(formatVnd(unitPrice))
                        .append("</td><td><b>").append(formatVnd(lineTotal))
                        .append("</b></td></tr>");
            }
        }

        return "<h2>Chi tiết sản phẩm</h2>"
                + "<table class=\"items\"><thead><tr>"
                + "<th class=\"name\">Sản phẩm</th><th class=\"qty\">SL</th>"
                + "<th>Đơn giá</th><th>Thành tiền</th>"
                + "</tr></thead><tbody>" + rows + "</tbody></table>";
    }

    private String buildSummaryRows(Map<String, Object> order) {
        Object subtotal = firstNonNull(order.get("Subtotal"), order.get("subtotal"));
        BigDecimal discount = toMoney(firstNonNull(
                order.get("DiscountAmount"), order.get("discountAmount")));
        BigDecimal total = toMoney(firstNonNull(
                order.get("TotalAmount"), order.get("totalAmount")));

        StringBuilder rows = new StringBuilder();

        if (subtotal != null) {
            rows.append(template.row("Tạm tính", formatVnd(toMoney(subtotal))));
        }
        if (discount.compareTo(BigDecimal.ZERO) > 0) {
            rows.append(template.row("Giảm giá", "-" + formatVnd(discount)));
        }

        rows.append("<tr class=\"total\"><td class=\"label\">Tổng thanh toán</td>")
                .append("<td class=\"value\">").append(formatVnd(total)).append("</td></tr>");

        return rows.toString();
    }

    private static String paymentMethod(Map<String, Object> order) {
        return str(firstNonNull(
                order.get("PaymentMethod"), order.get("paymentMethod"), "COD"));
    }

    private static String value(Map<String, Object> map, String key, String otherKey) {
        return str(firstNonNull(map.get(key), map.get(otherKey)));
    }

    private static String escape(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    private static Object firstNonNull(Object... values) {
        for (Object value : values) {
            if (value != null) {
                return value;
            }
        }
        return null;
    }

    private static String str(Object o) {
        return o == null ? "" : o.toString();
    }

    private static int toInt(Object o) {
        if (o instanceof Number number) {
            return number.intValue();
        }
        if (o == null) {
            return 0;
        }
        try {
            return Integer.parseInt(o.toString().trim());
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    private static BigDecimal toMoney(Object o) {
        if (o == null) {
            return BigDecimal.ZERO;
        }
        if (o instanceof BigDecimal money) {
            return money;
        }
        try {
            return new BigDecimal(o.toString().trim());
        } catch (NumberFormatException e) {
            return BigDecimal.ZERO;
        }
    }

    private static String formatSize(Object size) {
        if (size == null) {
            return "";
        }
        if (size instanceof BigDecimal number) {
            return number.stripTrailingZeros().toPlainString();
        }
        return size.toString();
    }

    private static String formatDateTime(Object value) {
        if (value instanceof Timestamp timestamp) {
            return timestamp.toLocalDateTime().format(DATE_FORMAT);
        }
        if (value instanceof LocalDateTime dateTime) {
            return dateTime.format(DATE_FORMAT);
        }
        return LocalDateTime.now().format(DATE_FORMAT);
    }

    private static String formatVnd(BigDecimal amount) {
        NumberFormat nf = NumberFormat.getInstance(VI_LOCALE);
        nf.setMaximumFractionDigits(0);
        return nf.format(amount) + "₫";
    }

    private static boolean isBlank(String value) {
        return value == null || value.isBlank();
    }
}