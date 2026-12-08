package com.polysneaker.polysneaker.service.orders;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.polysneaker.polysneaker.service.exception.ShopException;
import com.polysneaker.polysneaker.service.mail.EmailService;

import java.text.NumberFormat;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/**
 * Ví MoMo giả lập (thay cho sandbox thật).
 *  - Mỗi tài khoản có 1 ví, tạo lần đầu với số dư mặc định của bảng (100.000.000đ).
 *  - pay():          trừ tiền trong ví, ghi sổ PAY, đổi đơn sang PAID (cùng 1 transaction).
 *  - refundIfPaid(): hủy đơn đã trả bằng MoMo thì hoàn tiền về ví (chỉ hoàn 1 lần).
 *  Tồn kho KHÔNG đụng tới ở đây: OrderService đã trừ kho lúc đặt hàng.
 *  Tắt trang MoMo giả: app.momo.fake-enabled=false trong application.properties.
 */
@Service
public class MomoService {

    private static final Logger log = LoggerFactory.getLogger(MomoService.class);

    private static final Locale VI = new Locale("vi", "VN");

    private final JdbcTemplate jdbc;
    private final EmailService emailService;

    @Value("${app.momo.fake-enabled:true}")
    private boolean enabled;

    public MomoService(JdbcTemplate jdbc, EmailService emailService) {
        this.jdbc = jdbc;
        this.emailService = emailService;
    }

    public boolean isEnabled() {
        return enabled;
    }

    // ------------------------------------------------------------ ví

    /** Số dư ví của tài khoản. Chưa có ví thì tạo mới. */
    @Transactional
    public long balance(int accountId) {
        ensureWallet(accountId);
        Long b = jdbc.queryForObject(
                "SELECT Balance FROM dbo.MomoWallets WHERE AccountId = ?",
                Long.class, accountId);
        return b == null ? 0 : b;
    }

    private void ensureWallet(int accountId) {
        try {
            jdbc.update(
                    "INSERT INTO dbo.MomoWallets (AccountId) "
                            + "SELECT ? WHERE NOT EXISTS "
                            + "(SELECT 1 FROM dbo.MomoWallets WHERE AccountId = ?)",
                    accountId, accountId);
        } catch (DuplicateKeyException ignored) {
            // hai request cùng tạo ví một lúc: ví đã có, dùng tiếp
        }
    }

    // ------------------------------------------------------------ thanh toán

    /**
     * Khách bấm "Xác nhận thanh toán" trên trang MoMo.
     * Chỉ chủ đơn, đơn MOMO, chưa thanh toán, chưa hủy mới trả được.
     * Số tiền luôn đọc từ Orders.TotalAmount (số sau giảm giá), không nhận từ trình duyệt.
     *
     * @return mã giao dịch giả (null nếu đơn 0đ không cần trừ ví)
     */
    @Transactional
    public String pay(int accountId, int orderId) {

        Map<String, Object> o = one(
                "SELECT OrderId, AccountId, Status, PaymentMethod, PaymentStatus, TotalAmount "
                        + "FROM dbo.Orders WITH (UPDLOCK, ROWLOCK) WHERE OrderId = ?",
                orderId);

        if (o == null || ((Number) o.get("AccountId")).intValue() != accountId) {
            throw new ShopException("Không tìm thấy đơn hàng");
        }
        if (!"MOMO".equals(str(o.get("PaymentMethod")))) {
            throw new ShopException("Đơn này không thanh toán bằng ví MoMo");
        }
        if ("CANCELLED".equals(str(o.get("Status")))) {
            throw new ShopException("Đơn đã hủy, không thể thanh toán");
        }
        if (!"UNPAID".equals(str(o.get("PaymentStatus")))) {
            throw new ShopException("Đơn này đã được thanh toán rồi");
        }

        long amount = ((Number) o.get("TotalAmount")).longValue();
        String code = null;

        if (amount > 0) {
            ensureWallet(accountId);

            Map<String, Object> w = one(
                    "SELECT WalletId, Balance FROM dbo.MomoWallets WITH (UPDLOCK, ROWLOCK) "
                            + "WHERE AccountId = ?",
                    accountId);

            int walletId = ((Number) w.get("WalletId")).intValue();
            long before = ((Number) w.get("Balance")).longValue();

            if (before < amount) {
                throw new ShopException("Số dư ví MoMo không đủ: ví còn "
                        + money(before) + ", đơn cần " + money(amount));
            }

            int n = jdbc.update(
                    "UPDATE dbo.MomoWallets SET Balance = Balance - ?, UpdatedAt = GETDATE() "
                            + "WHERE WalletId = ? AND Balance >= ?",
                    amount, walletId, amount);
            if (n != 1) {
                throw new ShopException("Không trừ được tiền trong ví, hãy thử lại");
            }

            code = "MM" + System.currentTimeMillis() + orderId;

            jdbc.update(
                    "INSERT INTO dbo.MomoTransactions "
                            + "(WalletId, OrderId, TransType, Amount, BalanceBefore, BalanceAfter, TransCode) "
                            + "VALUES (?, ?, 'PAY', ?, ?, ?, ?)",
                    walletId, orderId, -amount, before, before - amount, code);
        }

        int n = jdbc.update(
                "UPDATE dbo.Orders SET PaymentStatus = 'PAID', PaidAt = GETDATE(), "
                        + "PaidBy = NULL, UpdatedAt = GETDATE() "
                        + "WHERE OrderId = ? AND PaymentStatus = 'UNPAID'",
                orderId);
        if (n != 1) {
            throw new ShopException("Không cập nhật được trạng thái thanh toán, hãy thử lại");
        }

        sendPaymentEmail(accountId, orderId);
        return code;
    }

    // ------------------------------------------------------------ hoàn tiền

    /**
     * Gọi khi đơn bị hủy (khách hủy hoặc admin hủy). Nếu đơn đã trả bằng ví MoMo
     * và chưa hoàn thì cộng tiền lại vào ví. Không có giao dịch PAY thì không làm gì.
     * Chạy chung transaction với lệnh hủy đơn.
     */
    @Transactional
    public void refundIfPaid(int orderId) {

        List<Map<String, Object>> pays = jdbc.queryForList(
                "SELECT WalletId, -Amount AS Paid FROM dbo.MomoTransactions "
                        + "WHERE OrderId = ? AND TransType = 'PAY'",
                orderId);
        if (pays.isEmpty()) {
            return;
        }

        Integer refunded = jdbc.queryForObject(
                "SELECT COUNT(*) FROM dbo.MomoTransactions WHERE OrderId = ? AND TransType = 'REFUND'",
                Integer.class, orderId);
        if (refunded != null && refunded > 0) {
            return;
        }

        int walletId = ((Number) pays.get(0).get("WalletId")).intValue();
        long paid = ((Number) pays.get(0).get("Paid")).longValue();

        Map<String, Object> w = one(
                "SELECT Balance FROM dbo.MomoWallets WITH (UPDLOCK, ROWLOCK) WHERE WalletId = ?",
                walletId);
        long before = w == null ? 0 : ((Number) w.get("Balance")).longValue();

        jdbc.update(
                "UPDATE dbo.MomoWallets SET Balance = Balance + ?, UpdatedAt = GETDATE() WHERE WalletId = ?",
                paid, walletId);

        jdbc.update(
                "INSERT INTO dbo.MomoTransactions "
                        + "(WalletId, OrderId, TransType, Amount, BalanceBefore, BalanceAfter, TransCode) "
                        + "VALUES (?, ?, 'REFUND', ?, ?, ?, ?)",
                walletId, orderId, paid, before, before + paid,
                "RF" + System.currentTimeMillis() + orderId);
    }

    // ------------------------------------------------------------ email

    private void sendPaymentEmail(int accountId, int orderId) {
        try {
            Map<String, Object> acc = one("SELECT Email FROM dbo.Accounts WHERE AccountId = ?", accountId);
            String email = acc == null ? "" : str(acc.get("Email")).trim();
            if (email.isBlank()) {
                return;
            }

            Map<String, Object> order = one("SELECT * FROM dbo.vw_OrderSummary WHERE OrderId = ?", orderId);
            if (order == null) {
                return;
            }

            List<Map<String, Object>> lines = jdbc.queryForList(
                    "SELECT OrderDetailId, ProductName, Size, UnitPrice, Quantity, "
                            + "UnitPrice * Quantity AS LineTotal "
                            + "FROM dbo.OrderDetails WHERE OrderId = ? ORDER BY OrderDetailId",
                    orderId);

            emailService.sendPaymentSuccess(email, order, lines);

        } catch (Exception e) {
            log.error("Gửi email thanh toán MoMo đơn #{} thất bại", orderId, e);
        }
    }

    // ------------------------------------------------------------ helper

    private Map<String, Object> one(String sql, Object... args) {
        List<Map<String, Object>> r = jdbc.queryForList(sql, args);
        return r.isEmpty() ? null : r.get(0);
    }

    private static String str(Object o) {
        return o == null ? "" : o.toString();
    }

    private static String money(long v) {
        NumberFormat nf = NumberFormat.getInstance(VI);
        nf.setMaximumFractionDigits(0);
        return nf.format(v) + "₫";
    }
}