package com.polysneaker.polysneaker.controller.bod;

import com.polysneaker.polysneaker.dto.LoginUser;
import com.polysneaker.polysneaker.service.warehouse.StockInService;

import jakarta.servlet.http.HttpSession;
import org.springframework.dao.DataAccessException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.function.Consumer;

/** BOD duyệt và can thiệp nghiệp vụ kho ngay trong khu /bod. */
@Controller
@RequestMapping("/bod")
public class BodWarehouseController {

    private final StockInService stockIn;
    private final JdbcTemplate jdbc;

    public BodWarehouseController(StockInService stockIn, JdbcTemplate jdbc) {
        this.stockIn = stockIn;
        this.jdbc = jdbc;
    }

    private LoginUser bod(HttpSession session) {
        Object o = session.getAttribute(LoginUser.SESSION_KEY);
        return o instanceof LoginUser u && "BOD".equals(u.getRole()) ? u : null;
    }

    @GetMapping("/receipts")
    public String list(HttpSession session, Model model) {
        if (bod(session) == null) return "redirect:/login";
        model.addAttribute("receipts", jdbc.queryForList(
                "SELECT r.ReceiptId, r.ReceiptCode, r.Status, r.CreatedAt, s.SupplierName, "
                        + "ISNULL(SUM(d.Quantity), 0) AS TotalQty, ISNULL(SUM(d.Quantity * d.UnitCost), 0) AS TotalCost "
                        + "FROM StockReceipts r LEFT JOIN Suppliers s ON s.SupplierId = r.SupplierId "
                        + "LEFT JOIN StockReceiptDetails d ON d.ReceiptId = r.ReceiptId "
                        + "GROUP BY r.ReceiptId, r.ReceiptCode, r.Status, r.CreatedAt, s.SupplierName "
                        + "ORDER BY CASE r.Status WHEN 'PENDING' THEN 0 WHEN 'APPROVED' THEN 1 ELSE 2 END, r.ReceiptId DESC"));
        model.addAttribute("debts", jdbc.queryForList(
                "SELECT s.SupplierName, SUM(v.Payable - v.Paid) AS Debt, "
                        + "MIN(CASE WHEN v.Payable > v.Paid THEN v.DueDate END) AS NextDue "
                        + "FROM vw_ReceiptDebt v JOIN Suppliers s ON s.SupplierId = v.SupplierId "
                        + "GROUP BY s.SupplierName HAVING SUM(v.Payable - v.Paid) > 0"));
        return "bod/receipts";
    }

    @GetMapping("/receipts/{id}")
    public String detail(@PathVariable int id, HttpSession session, Model model) {
        LoginUser user = bod(session);
        if (user == null) return "redirect:/login";
        var rows = jdbc.queryForList(
                "SELECT r.*, s.SupplierName FROM StockReceipts r "
                        + "LEFT JOIN Suppliers s ON s.SupplierId = r.SupplierId WHERE r.ReceiptId = ?", id);
        if (rows.isEmpty()) return "redirect:/bod/receipts";
        model.addAttribute("receipt", rows.get(0));
        model.addAttribute("me", user);
        model.addAttribute("lines", jdbc.queryForList(
                "SELECT pd.Sku, p.ProductName, pd.Size, d.Quantity, d.UnitCost, "
                        + "ISNULL((SELECT SUM(l.GoodQty) FROM ReceiptDeliveryLines l "
                        + "JOIN ReceiptDeliveries x ON x.DeliveryId = l.DeliveryId "
                        + "WHERE x.ReceiptId = d.ReceiptId AND x.Status = 'POSTED' "
                        + "AND l.ProductDetailId = d.ProductDetailId), 0) AS Received "
                        + "FROM StockReceiptDetails d "
                        + "JOIN ProductDetails pd ON pd.ProductDetailId = d.ProductDetailId "
                        + "JOIN Products p ON p.ProductId = pd.ProductId WHERE d.ReceiptId = ?", id));
        model.addAttribute("deliveries", jdbc.queryForList(
                "SELECT x.DeliveryId, x.Status, x.ReceivedAt, x.Note, a.Username, "
                        + "ISNULL(SUM(l.GoodQty), 0) AS Good, ISNULL(SUM(l.DefectQty), 0) AS Defect "
                        + "FROM ReceiptDeliveries x JOIN Accounts a ON a.AccountId = x.ReceivedBy "
                        + "LEFT JOIN ReceiptDeliveryLines l ON l.DeliveryId = x.DeliveryId WHERE x.ReceiptId = ? "
                        + "GROUP BY x.DeliveryId, x.Status, x.ReceivedAt, x.Note, a.Username ORDER BY x.DeliveryId", id));
        model.addAttribute("costs", jdbc.queryForList("SELECT * FROM ReceiptCosts WHERE ReceiptId = ?", id));
        model.addAttribute("payments", jdbc.queryForList(
                "SELECT p.*, a.Username FROM SupplierPayments p JOIN Accounts a ON a.AccountId = p.ConfirmedBy "
                        + "WHERE p.ReceiptId = ? ORDER BY p.PaymentId", id));
        model.addAttribute("adjustments", jdbc.queryForList(
                "SELECT j.*, pd.Sku, a.Username FROM ReceiptAdjustments j JOIN Accounts a ON a.AccountId = j.CreatedBy "
                        + "LEFT JOIN ProductDetails pd ON pd.ProductDetailId = j.ProductDetailId "
                        + "WHERE j.ReceiptId = ? ORDER BY j.AdjustId", id));
        List<BigDecimal[]> debt = jdbc.query("SELECT Payable, Paid FROM vw_ReceiptDebt WHERE ReceiptId = ?",
                (rs, n) -> new BigDecimal[] { rs.getBigDecimal(1), rs.getBigDecimal(2) }, id);
        model.addAttribute("payable", debt.isEmpty() ? BigDecimal.ZERO : debt.get(0)[0]);
        model.addAttribute("paid", debt.isEmpty() ? BigDecimal.ZERO : debt.get(0)[1]);
        return "bod/receipt-detail";
    }

    private String act(int id, HttpSession session, RedirectAttributes ra, Consumer<LoginUser> action) {
        LoginUser user = bod(session);
        if (user == null) return "redirect:/login";
        try {
            action.accept(user);
            ra.addFlashAttribute("success", "Đã cập nhật.");
        } catch (IllegalArgumentException e) {
            ra.addFlashAttribute("error", e.getMessage());
        } catch (DataAccessException e) {
            ra.addFlashAttribute("error", e.getMostSpecificCause().getMessage());
        }
        return "redirect:/bod/receipts/" + id;
    }

    @PostMapping("/receipts/{id}/review")
    public String review(@PathVariable int id, @RequestParam String decision,
            @RequestParam(required = false) String note, HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> stockIn.review(id, u.getId(), decision, note));
    }

    @PostMapping("/receipts/{id}/deliveries/{deliveryId}/post")
    public String post(@PathVariable int id, @PathVariable int deliveryId, HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> stockIn.post(deliveryId, u.getId()));
    }

    @PostMapping("/receipts/{id}/deliveries/{deliveryId}/void")
    public String voidDelivery(@PathVariable int id, @PathVariable int deliveryId,
            HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> stockIn.voidDelivery(deliveryId));
    }

    @PostMapping("/receipts/{id}/lock")
    public String lock(@PathVariable int id, @RequestParam(required = false) String note,
            @RequestParam(required = false) String dueDate, HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> stockIn.lock(id, u.getId(), note,
                dueDate == null || dueDate.isBlank() ? null : LocalDate.parse(dueDate)));
    }

    /** Hủy phiếu chưa được duyệt. Đợt đã duyệt thì dùng khóa / hủy đợt. */
    @PostMapping("/receipts/{id}/cancel")
    public String cancel(@PathVariable int id, HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> {
            if (jdbc.update("UPDATE StockReceipts SET Status = 'CANCELLED' "
                    + "WHERE ReceiptId = ? AND Status IN ('DRAFT', 'PENDING')", id) == 0) {
                throw new IllegalArgumentException("Phiếu này không hủy được.");
            }
            jdbc.update("EXEC dbo.sp_AuditReceipt ?, ?, ?", u.getId(), "RECEIPT_CANCEL", id);
        });
    }

    @PostMapping("/receipts/{id}/payments")
    public String pay(@PathVariable int id, @RequestParam BigDecimal amount, @RequestParam String documentRef,
            HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> stockIn.pay(id, u.getId(), amount, documentRef));
    }

    @PostMapping("/receipts/{id}/adjustments/{adjustId}/review")
    public String reviewAdjustment(@PathVariable int id, @PathVariable int adjustId,
            @RequestParam boolean approve, HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> stockIn.reviewAdjustment(adjustId, u.getId(), approve));
    }

    @GetMapping("/stock")
    public String stock(HttpSession session, Model model) {
        if (bod(session) == null) return "redirect:/login";
        model.addAttribute("stocks", jdbc.queryForList(
                "SELECT d.Sku, p.ProductName, d.Size, d.StockQuantity AS Central, d.AvgCost, "
                        + "ISNULL((SELECT SUM(b.Quantity) FROM BranchStocks b WHERE b.ProductDetailId = d.ProductDetailId), 0) AS Branch "
                        + "FROM ProductDetails d JOIN Products p ON p.ProductId = d.ProductId ORDER BY p.ProductName, d.Size"));
        model.addAttribute("moves", jdbc.queryForList(
                "SELECT TOP 100 * FROM vw_StockMovementDetail ORDER BY MovementId DESC"));
        return "bod/stock";
    }
}