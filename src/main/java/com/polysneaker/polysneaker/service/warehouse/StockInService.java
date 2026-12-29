package com.polysneaker.polysneaker.service.warehouse;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;

/** Nhập theo đợt: lập, gửi duyệt, kiểm nhận nhiều lần, xác nhận nhập. Cần DB v22. */
@Service
public class StockInService {

    public record Line(int productDetailId, int quantity, BigDecimal unitCost) {
    }

    private final JdbcTemplate jdbc;

    public StockInService(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Transactional
    public int createDraft(String type, Integer supplierId, String note, int staffId, List<Line> lines) {
        if (!"PURCHASE".equals(type) && !"PRODUCTION".equals(type)) {
            throw new IllegalArgumentException("Loại phiếu không hợp lệ.");
        }
        if ("PURCHASE".equals(type) && supplierId == null) {
            throw new IllegalArgumentException("Đợt mua phải có nhà cung cấp.");
        }
        if (lines.isEmpty() || lines.stream().anyMatch(
                l -> l.quantity() <= 0 || l.unitCost() == null || l.unitCost().signum() <= 0)) {
            throw new IllegalArgumentException("Số lượng và đơn giá phải lớn hơn 0.");
        }
        String code = "PN-" + LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyyMMdd-HHmmssSSS"));
        Integer id = jdbc.queryForObject(
                "INSERT INTO dbo.StockReceipts (ReceiptCode, ReceiptType, SupplierId, Note, CreatedBy) "
                        + "OUTPUT inserted.ReceiptId VALUES (?, ?, ?, ?, ?)",
                Integer.class, code, type, supplierId, note, staffId);
        for (Line l : lines) {
            jdbc.update("INSERT INTO dbo.StockReceiptDetails (ReceiptId, ProductDetailId, Quantity, UnitCost) "
                    + "VALUES (?, ?, ?, ?)", id, l.productDetailId(), l.quantity(), l.unitCost());
        }
        return id;
    }

    public void submit(int receiptId, int staffId) {
        jdbc.update("EXEC dbo.sp_SubmitReceipt ?, ?", receiptId, staffId);
    }

    public void review(int receiptId, int staffId, String decision, String note) {
        jdbc.update("EXEC dbo.sp_ReviewReceipt ?, ?, ?, ?", receiptId, staffId, decision, note);
    }

    /** Ghi kết quả kiểm nhận (chưa cộng tồn, chờ quản lý xác nhận). */
    @Transactional
    public void receive(int receiptId, int staffId, List<Integer> detailIds,
            List<Integer> good, List<Integer> defect, String note) {
        if (detailIds.size() != good.size() || detailIds.size() != defect.size()
                || good.stream().anyMatch(q -> q == null || q < 0)
                || defect.stream().anyMatch(q -> q == null || q < 0)) {
            throw new IllegalArgumentException("Số lượng kiểm nhận không hợp lệ.");
        }
        Integer id = jdbc.queryForObject(
                // bảng có trigger nên phải OUTPUT ... INTO
                "SET NOCOUNT ON; DECLARE @new TABLE (Id INT); "
                        + "INSERT INTO dbo.ReceiptDeliveries (ReceiptId, ReceivedBy, Note) "
                        + "OUTPUT inserted.DeliveryId INTO @new "
                        + "SELECT ReceiptId, ?, ? FROM dbo.StockReceipts WHERE ReceiptId = ? AND Status = 'APPROVED'; "
                        + "SELECT Id FROM @new;",
                Integer.class, staffId, note, receiptId);
        int lines = 0;
        for (int i = 0; i < detailIds.size(); i++) {
            if (good.get(i) == 0 && defect.get(i) == 0)
                continue;
            // chỉ nhận size có trong đợt và không vượt số còn lại
            int n = jdbc.update(
                    "INSERT INTO dbo.ReceiptDeliveryLines (DeliveryId, ProductDetailId, GoodQty, DefectQty) "
                            + "SELECT ?, d.ProductDetailId, ?, ? FROM dbo.StockReceiptDetails d "
                            + "WHERE d.ReceiptId = ? AND d.ProductDetailId = ? AND d.Quantity >= ? + "
                            + "ISNULL((SELECT SUM(l.GoodQty) FROM dbo.ReceiptDeliveryLines l "
                            + "JOIN dbo.ReceiptDeliveries x ON x.DeliveryId = l.DeliveryId "
                            + "WHERE x.ReceiptId = d.ReceiptId AND x.Status = 'POSTED' "
                            + "AND l.ProductDetailId = d.ProductDetailId), 0)",
                    id, good.get(i), defect.get(i), receiptId, detailIds.get(i), good.get(i));
            if (n == 0) {
                throw new IllegalArgumentException("Số nhận vượt số còn lại của đợt.");
            }
            lines++;
        }
        if (lines == 0) {
            throw new IllegalArgumentException("Chưa nhập số lượng nhận.");
        }
    }

    public void post(int deliveryId, int staffId) {
        jdbc.update("EXEC dbo.sp_PostDelivery ?, ?", deliveryId, staffId);
    }

    /** Hủy lần kiểm nhận chưa xác nhận để nhập lại. */
    public void voidDelivery(int deliveryId) {
        jdbc.update("UPDATE dbo.ReceiptDeliveries SET Status = 'CANCELLED' "
                + "WHERE DeliveryId = ? AND Status = 'PENDING'", deliveryId);
    }

    /** Sửa số lượng, đơn giá khi phiếu còn nháp (kể cả bị trả về). */
    @Transactional
    public void updateDraft(int receiptId, int staffId, List<Integer> detailIds,
            List<Integer> quantities, List<BigDecimal> unitCosts) {
        if (detailIds.size() != quantities.size() || detailIds.size() != unitCosts.size()) {
            throw new IllegalArgumentException("Dữ liệu không hợp lệ.");
        }
        for (int i = 0; i < detailIds.size(); i++) {
            if (quantities.get(i) == null || quantities.get(i) <= 0
                    || unitCosts.get(i) == null || unitCosts.get(i).signum() <= 0) {
                throw new IllegalArgumentException("Số lượng và đơn giá phải lớn hơn 0.");
            }
            int n = jdbc.update("UPDATE d SET Quantity = ?, UnitCost = ? FROM dbo.StockReceiptDetails d "
                    + "JOIN dbo.StockReceipts r ON r.ReceiptId = d.ReceiptId "
                    + "WHERE d.ReceiptId = ? AND d.ProductDetailId = ? AND r.Status = 'DRAFT' AND r.CreatedBy = ?",
                    quantities.get(i), unitCosts.get(i), receiptId, detailIds.get(i), staffId);
            if (n == 0) {
                throw new IllegalArgumentException("Chỉ người lập mới sửa được phiếu nháp.");
            }
        }
    }

    public void addCost(int receiptId, int staffId, String name, BigDecimal amount,
            boolean paidToSupplier, String documentRef) {
        if (name == null || name.isBlank() || amount == null || amount.signum() <= 0) {
            throw new IllegalArgumentException("Nhập tên chi phí và số tiền lớn hơn 0.");
        }
        int n = jdbc.update("INSERT INTO dbo.ReceiptCosts "
                + "(ReceiptId, CostName, Amount, PaidToSupplier, DocumentRef, CreatedBy) "
                + "SELECT ReceiptId, ?, ?, ?, ?, ? FROM dbo.StockReceipts WHERE ReceiptId = ? AND Status = 'APPROVED'",
                name.trim(), amount, paidToSupplier, documentRef, staffId, receiptId);
        if (n == 0) {
            throw new IllegalArgumentException("Chỉ thêm chi phí khi đợt đã duyệt và chưa khóa.");
        }
    }

    public void lock(int receiptId, int staffId, String note, java.time.LocalDate dueDate) {
        jdbc.update("EXEC dbo.sp_LockReceipt ?, ?, ?, ?", receiptId, staffId, note,
                dueDate == null ? null : java.sql.Date.valueOf(dueDate));
    }

    public void pay(int receiptId, int staffId, BigDecimal amount, String documentRef) {
        jdbc.update("EXEC dbo.sp_PaySupplier ?, ?, ?, ?", receiptId, staffId, amount, documentRef);
    }

    /** Lập chứng từ điều chỉnh cho đợt đã khóa (chờ duyệt). */
    public void addAdjustment(int receiptId, int staffId, String type, Integer detailId,
            Integer quantity, BigDecimal amount, String reason) {
        boolean stock = "STOCK".equals(type);
        if (reason == null || reason.isBlank()
                || (stock && (detailId == null || quantity == null || quantity == 0))
                || (!stock && (!"DEBT".equals(type) || amount == null || amount.signum() == 0))) {
            throw new IllegalArgumentException("Nhập đủ lý do và số lượng (tồn) hoặc số tiền (công nợ).");
        }
        int n = jdbc.update("INSERT INTO dbo.ReceiptAdjustments "
                + "(ReceiptId, AdjustType, ProductDetailId, Quantity, Amount, Reason, CreatedBy) "
                + "SELECT r.ReceiptId, ?, ?, ?, ?, ?, ? FROM dbo.StockReceipts r WHERE r.ReceiptId = ? "
                + "AND r.Status = 'COMPLETED' AND (? = 'DEBT' OR EXISTS (SELECT 1 FROM dbo.StockReceiptDetails d "
                + "WHERE d.ReceiptId = r.ReceiptId AND d.ProductDetailId = ?))",
                type, stock ? detailId : null, stock ? quantity : null, stock ? null : amount,
                reason.trim(), staffId, receiptId, type, detailId);
        if (n == 0) {
            throw new IllegalArgumentException("Chỉ điều chỉnh được đợt đã khóa.");
        }
    }

    public void reviewAdjustment(int adjustId, int staffId, boolean approve) {
        jdbc.update("EXEC dbo.sp_ReviewAdjustment ?, ?, ?", adjustId, staffId, approve);
    }

    /** Trưởng kho sửa đơn giá rồi duyệt. Hạn mức tính theo giá NGƯỜI LẬP gửi, không hạ giá để lách được. */
    @Transactional
    public void approveWithPrice(int receiptId, int staffId, List<Integer> detailIds,
            List<BigDecimal> unitCosts, String note) {
        if (detailIds == null || unitCosts == null || detailIds.size() != unitCosts.size()
                || unitCosts.stream().anyMatch(c -> c == null || c.signum() <= 0)) {
            throw new IllegalArgumentException("Đơn giá phải lớn hơn 0.");
        }
        Boolean overLimit = jdbc.queryForObject(
                "SELECT CAST(CASE WHEN SUM(Quantity * UnitCost) >= (SELECT SettingValue FROM dbo.AppSettings "
                        + "WHERE SettingKey = 'ApprovalLimit') THEN 1 ELSE 0 END AS BIT) "
                        + "FROM dbo.StockReceiptDetails WITH (UPDLOCK) WHERE ReceiptId = ?",
                Boolean.class, receiptId);
        if (Boolean.TRUE.equals(overLimit)) {
            throw new IllegalArgumentException("Phiếu từ hạn mức trở lên do BOD duyệt.");
        }
        for (int i = 0; i < detailIds.size(); i++) {
            // ghi lại giá cũ -> giá mới trước khi sửa
            jdbc.update("INSERT INTO dbo.AuditLogs (AccountId, Username, Role, Action, Target, Detail) "
                    + "SELECT a.AccountId, a.Username, a.Role, 'RECEIPT_PRICE', CONCAT(N'StockReceipt #', d.ReceiptId), "
                    + "CONCAT(N'Size #', d.ProductDetailId, N': ', d.UnitCost, N' -> ', ?) "
                    + "FROM dbo.StockReceiptDetails d JOIN dbo.StockReceipts r ON r.ReceiptId = d.ReceiptId "
                    + "CROSS JOIN dbo.Accounts a WHERE a.AccountId = ? AND d.ReceiptId = ? AND d.ProductDetailId = ? "
                    + "AND r.Status = 'PENDING' AND d.UnitCost <> ?",
                    unitCosts.get(i), staffId, receiptId, detailIds.get(i), unitCosts.get(i));
            jdbc.update("UPDATE d SET UnitCost = ? FROM dbo.StockReceiptDetails d "
                    + "JOIN dbo.StockReceipts r ON r.ReceiptId = d.ReceiptId "
                    + "WHERE d.ReceiptId = ? AND d.ProductDetailId = ? AND r.Status = 'PENDING'",
                    unitCosts.get(i), receiptId, detailIds.get(i));
        }
        review(receiptId, staffId, "APPROVED", note);
    }
}