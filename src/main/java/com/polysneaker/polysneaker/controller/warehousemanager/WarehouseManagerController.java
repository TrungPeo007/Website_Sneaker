package com.polysneaker.polysneaker.controller.warehousemanager;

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

/** Khu trưởng kho: duyệt phiếu, xác nhận nhập, khóa đợt. */
@Controller
@RequestMapping("/warehouse-manager")
public class WarehouseManagerController {

    private final StockInService stockIn;
    private final JdbcTemplate jdbc;

    public WarehouseManagerController(StockInService stockIn, JdbcTemplate jdbc) {
        this.stockIn = stockIn;
        this.jdbc = jdbc;
    }

    private LoginUser manager(HttpSession session) {
        Object o = session.getAttribute(LoginUser.SESSION_KEY);
        return o instanceof LoginUser u && "WAREHOUSE_MANAGER".equals(u.getRole()) ? u : null;
    }

    @GetMapping({ "", "/receipts" })
    public String list(HttpSession session, Model model) {
        if (manager(session) == null) return "redirect:/login";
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
        return "warehouse-manager/manager-receipts";
    }

    @GetMapping("/receipts/{id}")
    public String detail(@PathVariable int id, HttpSession session, Model model) {
        LoginUser user = manager(session);
        if (user == null) return "redirect:/login";
        var rows = jdbc.queryForList(
                "SELECT r.*, s.SupplierName FROM StockReceipts r "
                        + "LEFT JOIN Suppliers s ON s.SupplierId = r.SupplierId WHERE r.ReceiptId = ?", id);
        if (rows.isEmpty()) return "redirect:/warehouse-manager/receipts";
        model.addAttribute("receipt", rows.get(0));
        model.addAttribute("me", user);
        model.addAttribute("lines", jdbc.queryForList(
                "SELECT d.ProductDetailId, pd.Sku, p.ProductName, pd.Size, d.Quantity, d.UnitCost, "
                        + "ISNULL((SELECT SUM(l.GoodQty) FROM ReceiptDeliveryLines l "
                        + "JOIN ReceiptDeliveries x ON x.DeliveryId = l.DeliveryId "
                        + "WHERE x.ReceiptId = d.ReceiptId AND x.Status = 'POSTED' "
                        + "AND l.ProductDetailId = d.ProductDetailId), 0) AS Received "
                        + "FROM StockReceiptDetails d "
                        + "JOIN ProductDetails pd ON pd.ProductDetailId = d.ProductDetailId "
                        + "JOIN Products p ON p.ProductId = pd.ProductId WHERE d.ReceiptId = ?", id));
        model.addAttribute("deliveries", jdbc.queryForList(
                "SELECT x.DeliveryId, x.Status, x.Note, a.Username, "
                        + "ISNULL(SUM(l.GoodQty), 0) AS Good, ISNULL(SUM(l.DefectQty), 0) AS Defect "
                        + "FROM ReceiptDeliveries x JOIN Accounts a ON a.AccountId = x.ReceivedBy "
                        + "LEFT JOIN ReceiptDeliveryLines l ON l.DeliveryId = x.DeliveryId WHERE x.ReceiptId = ? "
                        + "GROUP BY x.DeliveryId, x.Status, x.Note, a.Username ORDER BY x.DeliveryId", id));
        model.addAttribute("costs", jdbc.queryForList(
                "SELECT * FROM ReceiptCosts WHERE ReceiptId = ? ORDER BY CostId", id));
        model.addAttribute("adjustments", jdbc.queryForList(
                "SELECT j.*, pd.Sku, a.Username FROM ReceiptAdjustments j JOIN Accounts a ON a.AccountId = j.CreatedBy "
                        + "LEFT JOIN ProductDetails pd ON pd.ProductDetailId = j.ProductDetailId "
                        + "WHERE j.ReceiptId = ? ORDER BY j.AdjustId", id));
        return "warehouse-manager/manager-receipt-detail";
    }

    private String act(int id, HttpSession session, RedirectAttributes ra, Consumer<LoginUser> action) {
        LoginUser user = manager(session);
        if (user == null) return "redirect:/login";
        try {
            action.accept(user);
            ra.addFlashAttribute("success", "Đã cập nhật.");
        } catch (IllegalArgumentException e) {
            ra.addFlashAttribute("error", e.getMessage());
        } catch (DataAccessException e) {
            ra.addFlashAttribute("error", e.getMostSpecificCause().getMessage());
        }
        return "redirect:/warehouse-manager/receipts/" + id;
    }

    @PostMapping("/receipts/{id}/review")
    public String review(@PathVariable int id, @RequestParam String decision,
            @RequestParam(required = false) String note,
            @RequestParam(required = false) List<Integer> detailId,
            @RequestParam(required = false) List<BigDecimal> unitCost,
            HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> {
            if ("APPROVED".equals(decision)) {
                stockIn.approveWithPrice(id, u.getId(), detailId, unitCost, note);
            } else {
                stockIn.review(id, u.getId(), decision, note);
            }
        });
    }

    @PostMapping("/receipts/{id}/deliveries/{deliveryId}/post")
    public String post(@PathVariable int id, @PathVariable int deliveryId, HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> stockIn.post(deliveryId, u.getId()));
    }

    @PostMapping("/receipts/{id}/lock")
    public String lock(@PathVariable int id, @RequestParam(required = false) String note,
            @RequestParam(required = false) String dueDate, HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> stockIn.lock(id, u.getId(), note,
                dueDate == null || dueDate.isBlank() ? null : LocalDate.parse(dueDate)));
    }

    @PostMapping("/receipts/{id}/adjustments/{adjustId}/review")
    public String reviewAdjustment(@PathVariable int id, @PathVariable int adjustId,
            @RequestParam boolean approve, HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> stockIn.reviewAdjustment(adjustId, u.getId(), approve));
    }

    @GetMapping("/stock")
    public String stock(HttpSession session, Model model) {
        if (manager(session) == null) return "redirect:/login";
        model.addAttribute("showCost", true);
        model.addAttribute("stocks", jdbc.queryForList(
                "SELECT d.Sku, p.ProductName, d.Size, d.StockQuantity AS Central, d.AvgCost, "
                        + "ISNULL((SELECT SUM(b.Quantity) FROM BranchStocks b WHERE b.ProductDetailId = d.ProductDetailId), 0) AS Branch "
                        + "FROM ProductDetails d JOIN Products p ON p.ProductId = d.ProductId ORDER BY p.ProductName, d.Size"));
        model.addAttribute("moves", jdbc.queryForList(
                "SELECT TOP 100 * FROM vw_StockMovementDetail ORDER BY MovementId DESC"));
        return "warehouse-manager/manager-stock";
    }
}