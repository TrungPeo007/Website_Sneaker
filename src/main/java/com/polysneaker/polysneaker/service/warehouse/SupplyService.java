package com.polysneaker.polysneaker.service.warehouse;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashSet;
import java.util.List;
import java.util.Map;

/** Cấp hàng cho chi nhánh. Cần DB v27. */
@Service
public class SupplyService {

    private final JdbcTemplate jdbc;

    public SupplyService(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public int branchOf(int staffId) {
        return jdbc.queryForObject("SELECT BranchId FROM Accounts WHERE AccountId = ?", Integer.class, staffId);
    }

    /** branchId = null: lấy tất cả (cho kho). */
    public List<Map<String, Object>> transfers(Integer branchId) {
        return jdbc.queryForList("SELECT t.*, b.BranchName FROM StockTransfers t "
                + "JOIN Branches b ON b.BranchId = t.BranchId WHERE ? IS NULL OR t.BranchId = ? "
                + "ORDER BY t.TransferId DESC", branchId, branchId);
    }

    public List<Map<String, Object>> lines(Integer branchId) {
        return jdbc.queryForList(
                "SELECT d.TransferId, d.ProductDetailId, d.Quantity, d.RequestedQty, d.ReceivedQty, d.DamagedQty, "
                        + "pd.Sku, p.ProductName, pd.Size, pd.StockQuantity - ISNULL((SELECT SUM(x.Quantity) "
                        + "FROM StockTransferDetails x JOIN StockTransfers h ON h.TransferId = x.TransferId "
                        + "WHERE h.Status = 'APPROVED' AND x.ProductDetailId = d.ProductDetailId), 0) AS Available "
                        + "FROM StockTransferDetails d JOIN StockTransfers t ON t.TransferId = d.TransferId "
                        + "JOIN ProductDetails pd ON pd.ProductDetailId = d.ProductDetailId "
                        + "JOIN Products p ON p.ProductId = pd.ProductId WHERE ? IS NULL OR t.BranchId = ?",
                branchId, branchId);
    }

    @Transactional
    public void request(int staffId, List<Integer> detailIds, List<Integer> quantities, String note) {
        if (detailIds.size() != quantities.size() || new HashSet<>(detailIds).size() != detailIds.size()
                || quantities.stream().anyMatch(q -> q == null || q <= 0)) {
            throw new IllegalArgumentException("Mỗi size một dòng, số lượng lớn hơn 0.");
        }
        Integer id = jdbc.queryForObject(
                "INSERT INTO StockTransfers (BranchId, Status, Note, CreatedBy) OUTPUT inserted.TransferId "
                        + "VALUES (?, 'REQUESTED', ?, ?)",
                Integer.class, branchOf(staffId), note, staffId);
        for (int i = 0; i < detailIds.size(); i++) {
            jdbc.update("INSERT INTO StockTransferDetails (TransferId, ProductDetailId, Quantity, RequestedQty) "
                    + "VALUES (?, ?, ?, ?)", id, detailIds.get(i), quantities.get(i), quantities.get(i));
        }
    }

    @Transactional
    public void review(int id, int staffId, boolean approve, List<Integer> detailIds,
            List<Integer> quantities, String note) {
        if (approve) {
            if (detailIds == null || quantities == null || detailIds.size() != quantities.size()
                    || quantities.stream().anyMatch(q -> q == null || q < 0)) {
                throw new IllegalArgumentException("Số duyệt không hợp lệ.");
            }
            for (int i = 0; i < detailIds.size(); i++) {
                jdbc.update("UPDATE d SET Quantity = ? FROM StockTransferDetails d "
                        + "JOIN StockTransfers t ON t.TransferId = d.TransferId "
                        + "WHERE d.TransferId = ? AND d.ProductDetailId = ? AND t.Status = 'REQUESTED'",
                        quantities.get(i), id, detailIds.get(i));
            }
        }
        jdbc.update("EXEC dbo.sp_ReviewSupply ?, ?, ?, ?", id, staffId, approve, note);
    }

    public void ship(int id, int staffId) {
        jdbc.update("EXEC dbo.sp_ShipTransfer ?, ?", id, staffId);
    }

    @Transactional
    public void receive(int id, int staffId, List<Integer> detailIds,
            List<Integer> good, List<Integer> damaged, String note) {
        if (detailIds.size() != good.size() || detailIds.size() != damaged.size()) {
            throw new IllegalArgumentException("Nhập đủ số đạt và hỏng.");
        }
        int branch = branchOf(staffId);
        for (int i = 0; i < detailIds.size(); i++) {
            jdbc.update("UPDATE d SET ReceivedQty = ?, DamagedQty = ? FROM StockTransferDetails d "
                    + "JOIN StockTransfers t ON t.TransferId = d.TransferId WHERE d.TransferId = ? "
                    + "AND d.ProductDetailId = ? AND t.BranchId = ? AND t.Status = 'IN_TRANSIT'",
                    good.get(i), damaged.get(i), id, detailIds.get(i), branch);
        }
        jdbc.update("UPDATE StockTransfers SET ReceiveNote = ? WHERE TransferId = ? AND BranchId = ? "
                + "AND Status = 'IN_TRANSIT'", note, id, branch);
        jdbc.update("EXEC dbo.sp_ReceiveTransfer ?, ?", id, staffId);
    }

    /** Chi nhánh hủy khi chưa duyệt; trưởng kho hủy phiếu đã duyệt để nhả hàng giữ. */
    public void cancel(int id, String fromStatus, Integer branchId) {
        if (jdbc.update("UPDATE StockTransfers SET Status = 'CANCELLED' "
                + "WHERE TransferId = ? AND Status = ? AND (? IS NULL OR BranchId = ?)",
                id, fromStatus, branchId, branchId) == 0) {
            throw new IllegalArgumentException("Phiếu này không hủy được.");
        }
    }
}