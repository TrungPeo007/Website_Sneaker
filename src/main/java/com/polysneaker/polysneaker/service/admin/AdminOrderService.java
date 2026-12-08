package com.polysneaker.polysneaker.service.admin;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.polysneaker.polysneaker.security.CurrentUser;
import com.polysneaker.polysneaker.service.discount.DiscountService;
import com.polysneaker.polysneaker.service.exception.ShopException;
import com.polysneaker.polysneaker.service.mail.EmailService;
import com.polysneaker.polysneaker.service.orders.MomoService;

import java.util.List;
import java.util.Map;

/**
 * Quản lý đơn hàng phía admin.
 *
 * QUY TẮC TỒN KHO: OrderService.placeOrder() đã TRỪ kho ngay lúc khách đặt hàng (giữ chỗ).
 * Vì vậy ở đây:
 *  - markPaid() chỉ đổi PaymentStatus, KHÔNG trừ kho nữa (bản cũ trừ lần 2 gây hụt kho).
 *  - cancel() luôn cộng kho lại (mọi đơn chưa hoàn tất đều đã bị trừ kho lúc đặt).
 *
 * QUY TẮC THANH TOÁN theo PaymentMethod:
 *  - COD  : đóng gói / giao hàng chạy trước; bấm "Đã nhận" (COMPLETED) thì tự đánh dấu PAID (thu tiền tận tay).
 *  - MOMO : khách trả tiền trong ví lúc đặt; chưa PAID thì chưa được "Đóng gói". Admin không xác nhận tay.
 *  - BANK : (cũ) chưa PAID thì chưa được "Đóng gói"; admin bấm "Thanh toán thành công" sau khi kiểm tra tiền về.
 *
 * advance(): PENDING -> CONFIRMED -> SHIPPING -> COMPLETED, không nhảy cóc, không lùi.
 * cancel():  hủy đơn, cộng kho, trả lượt coupon / mở lại voucher, hoàn tiền ví MoMo nếu đã trả.
 */
@Service
public class AdminOrderService {

    private static final Logger log = LoggerFactory.getLogger(AdminOrderService.class);

    private final JdbcTemplate jdbc;
    private final DiscountService discountService;
    private final EmailService emailService;
    private final MomoService momoService;

    public AdminOrderService(JdbcTemplate jdbc,
                             DiscountService discountService,
                             EmailService emailService,
                             MomoService momoService) {
        this.jdbc = jdbc;
        this.discountService = discountService;
        this.emailService = emailService;
        this.momoService = momoService;
    }

    // ------------------------------------------------------------ đọc

    public List<Map<String, Object>> list() {
        return jdbc.queryForList("SELECT TOP 500 * FROM dbo.vw_OrderSummary ORDER BY CreatedAt DESC, OrderId DESC");
    }

    public Map<String, Object> find(int orderId) {
        return one("SELECT s.*, pb.Username AS PaidByName FROM dbo.vw_OrderSummary s "
                + "LEFT JOIN dbo.Accounts pb ON pb.AccountId = s.PaidBy WHERE s.OrderId = ?", orderId);
    }

    /** Các dòng của đơn kèm tồn kho hiện tại. */
    public List<Map<String, Object>> lines(int orderId) {
        return jdbc.queryForList("SELECT od.OrderDetailId, od.ProductDetailId, od.ProductName, od.Size, od.UnitPrice, od.Quantity, "
                + "od.UnitPrice * od.Quantity AS LineTotal, pd.StockQuantity "
                + "FROM dbo.OrderDetails od JOIN dbo.ProductDetails pd ON pd.ProductDetailId = od.ProductDetailId "
                + "WHERE od.OrderId = ? ORDER BY od.OrderDetailId", orderId);
    }

    // ------------------------------------------------------------ xác nhận đã thu tiền (BANK / COD)

    @Transactional
    public void markPaid(CurrentUser admin, int orderId) {
        Map<String, Object> o = lockOrder(orderId);
        if ("CANCELLED".equals(str(o.get("Status")))) throw new ShopException("Đơn đã hủy, không thể xác nhận thanh toán");
        if ("MOMO".equals(str(o.get("PaymentMethod")))) {
            throw new ShopException("Đơn MoMo tự thanh toán qua ví MoMo, không xác nhận thủ công");
        }
        if (!"UNPAID".equals(str(o.get("PaymentStatus")))) throw new ShopException("Đơn này đã được xác nhận thanh toán rồi");

        setPaid(admin, orderId);
        audit(admin, "ORDER_PAID", "Đơn #" + orderId, "Xác nhận đã thu tiền");
        sendPaymentSuccessEmail(orderId);
    }

    private void setPaid(CurrentUser admin, int orderId) {
        int n = jdbc.update("UPDATE dbo.Orders SET PaymentStatus = 'PAID', PaidAt = GETDATE(), PaidBy = ?, UpdatedAt = GETDATE() "
                + "WHERE OrderId = ? AND PaymentStatus = 'UNPAID'", admin.accountId(), orderId);
        if (n != 1) throw new ShopException("Không cập nhật được trạng thái thanh toán, hãy thử lại");
    }

    private void sendPaymentSuccessEmail(int orderId) {
        try {
            Map<String, Object> orderRow = one("SELECT AccountId FROM dbo.Orders WHERE OrderId = ?", orderId);
            if (orderRow == null || orderRow.get("AccountId") == null) return;

            int accountId = ((Number) orderRow.get("AccountId")).intValue();
            Map<String, Object> acc = one("SELECT Email FROM dbo.Accounts WHERE AccountId = ?", accountId);
            if (acc == null) return;

            String email = str(acc.get("Email")).trim();
            if (email.isBlank()) return;

            Map<String, Object> orderSummary = find(orderId);
            List<Map<String, Object>> orderLines = jdbc.queryForList(
                    "SELECT OrderDetailId, ProductName, Size, UnitPrice, Quantity, UnitPrice * Quantity AS LineTotal "
                    + "FROM dbo.OrderDetails WHERE OrderId = ? ORDER BY OrderDetailId", orderId);
            emailService.sendPaymentSuccess(email, orderSummary != null ? orderSummary : orderRow, orderLines);
        } catch (Exception e) {
            log.error("Gửi email thanh toán thành công đơn #{} thất bại", orderId, e);
        }
    }

    // ------------------------------------------------------------ chuyển trạng thái

    @Transactional
    public void advance(CurrentUser admin, int orderId, String newStatus) {
        Map<String, Object> o = lockOrder(orderId);
        String cur = str(o.get("Status"));
        String method = str(o.get("PaymentMethod"));
        boolean paid = "PAID".equals(str(o.get("PaymentStatus")));
        boolean cod = "COD".equals(method);

        String next = switch (cur) {
            case "PENDING" -> "CONFIRMED";
            case "CONFIRMED" -> "SHIPPING";
            case "SHIPPING" -> "COMPLETED";
            default -> null;
        };
        if (next == null) throw new ShopException("Đơn ở trạng thái này không thể chuyển tiếp");
        if (!next.equals(newStatus)) throw new ShopException("Chỉ được chuyển sang bước kế tiếp của đơn");

        // MoMo / chuyển khoản: tiền phải về trước khi quy trình chạy
        if (!cod && !paid && ("CONFIRMED".equals(next) || "COMPLETED".equals(next))) {
            throw new ShopException("Đơn " + ("MOMO".equals(method) ? "MoMo" : "chuyển khoản")
                    + " chưa thanh toán, chưa thể xử lý tiếp");
        }

        jdbc.update("UPDATE dbo.Orders SET Status = ?, UpdatedAt = GETDATE() WHERE OrderId = ?", next, orderId);
        audit(admin, "ORDER_STATUS", "Đơn #" + orderId, cur + " -> " + next);

        // COD: giao tận tay, khách đưa tiền lúc nhận hàng -> hoàn tất cũng là đã thu tiền
        if ("COMPLETED".equals(next) && cod && !paid) {
            setPaid(admin, orderId);
            audit(admin, "ORDER_PAID", "Đơn #" + orderId, "Đơn COD: thu tiền khi giao hàng");
            sendPaymentSuccessEmail(orderId);
        }
    }

    // ------------------------------------------------------------ hủy đơn

    @Transactional
    public void cancel(CurrentUser admin, int orderId) {
        Map<String, Object> o = lockOrder(orderId);
        String cur = str(o.get("Status"));
        if ("CANCELLED".equals(cur)) throw new ShopException("Đơn đã được hủy trước đó");
        if ("COMPLETED".equals(cur)) throw new ShopException("Đơn đã hoàn tất, không thể hủy");

        jdbc.update("UPDATE dbo.Orders SET Status = 'CANCELLED', UpdatedAt = GETDATE() WHERE OrderId = ?", orderId);

        // kho đã bị trừ lúc khách đặt hàng -> cộng lại
        for (Map<String, Object> ln : orderLinesForStock(orderId)) {
            int pdId = ((Number) ln.get("ProductDetailId")).intValue();
            int qty = ((Number) ln.get("Quantity")).intValue();
            Integer before = jdbc.queryForObject(
                    "SELECT StockQuantity FROM dbo.ProductDetails WITH (UPDLOCK, ROWLOCK) WHERE ProductDetailId = ?",
                    Integer.class, pdId);
            int b = before == null ? 0 : before;
            jdbc.update("UPDATE dbo.ProductDetails SET StockQuantity = StockQuantity + ?, "
                    + "SoldQuantity = CASE WHEN SoldQuantity >= ? THEN SoldQuantity - ? ELSE 0 END "
                    + "WHERE ProductDetailId = ?", qty, qty, qty, pdId);
            jdbc.update("INSERT INTO dbo.StockMovements (ProductDetailId, MovementType, Quantity, StockBefore, StockAfter, "
                    + "RefType, RefId, Note, CreatedBy) VALUES (?, 'CANCEL_RETURN', ?, ?, ?, 'ORDER', ?, ?, ?)",
                    pdId, qty, b, b + qty, orderId, "Hủy đơn #" + orderId, admin.accountId());
        }

        discountService.release(orderId);
        momoService.refundIfPaid(orderId);   // đã trả bằng ví MoMo thì hoàn tiền về ví

        audit(admin, "ORDER_CANCEL", "Đơn #" + orderId, "Đã cộng lại tồn kho"
                + ("MOMO".equals(str(o.get("PaymentMethod"))) ? ", hoàn tiền ví MoMo nếu đã thanh toán" : ""));
    }

    // ------------------------------------------------------------ helper

    private Map<String, Object> lockOrder(int orderId) {
        Map<String, Object> o = one("SELECT OrderId, Status, PaymentMethod, PaymentStatus FROM dbo.Orders WITH (UPDLOCK, ROWLOCK) "
                + "WHERE OrderId = ?", orderId);
        if (o == null) throw new ShopException("Không tìm thấy đơn hàng");
        return o;
    }

    /** Dòng đơn theo thứ tự ProductDetailId (khóa tồn kho cùng thứ tự để tránh deadlock). */
    private List<Map<String, Object>> orderLinesForStock(int orderId) {
        return jdbc.queryForList("SELECT ProductDetailId, ProductName, Size, Quantity FROM dbo.OrderDetails "
                + "WHERE OrderId = ? ORDER BY ProductDetailId", orderId);
    }

    private void audit(CurrentUser u, String action, String target, String detail) {
        jdbc.update("INSERT INTO dbo.AuditLogs (AccountId, Username, Role, Action, Target, Detail) VALUES (?,?,?,?,?,?)",
                u.accountId(), u.username(), u.role(), action, target, detail);
    }

    private Map<String, Object> one(String sql, Object... args) {
        List<Map<String, Object>> r = jdbc.queryForList(sql, args);
        return r.isEmpty() ? null : r.get(0);
    }

    private static String str(Object o) {
        return o == null ? "" : o.toString();
    }
}