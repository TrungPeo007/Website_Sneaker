package com.polysneaker.polysneaker.controller.warehouse;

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
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;

/** Khu kho: chỉ nhân viên kho và trưởng kho. BOD dùng khu /bod riêng. */
@Controller
@RequestMapping("/warehouse")
public class WarehouseController {

    private final StockInService stockIn;
    private final JdbcTemplate jdbc;

    public WarehouseController(StockInService stockIn, JdbcTemplate jdbc) {
        this.stockIn = stockIn;
        this.jdbc = jdbc;
    }

    private LoginUser staff(HttpSession session) {
        Object o = session.getAttribute(LoginUser.SESSION_KEY);
        return o instanceof LoginUser u
                && ("WAREHOUSE".equals(u.getRole()) || "WAREHOUSE_MANAGER".equals(u.getRole())) ? u : null;
    }

    /** Lập phiếu, kiểm nhận, chi phí, lập điều chỉnh: chỉ nhân viên kho. Trưởng kho và BOD chỉ xem, duyệt. */
    private static void requireKho(LoginUser u) {
        if (!"WAREHOUSE".equals(u.getRole())) {
            throw new IllegalArgumentException("Tài khoản này chỉ được xem và phê duyệt.");
        }
    }

    @GetMapping({ "", "/receipts" })
    public String list(HttpSession session, Model model) {
        if (staff(session) == null) return "redirect:/login";
        model.addAttribute("receipts", jdbc.queryForList(
                "SELECT r.ReceiptId, r.ReceiptCode, r.ReceiptType, r.Status, r.CreatedAt, s.SupplierName, "
                        + "ISNULL(SUM(d.Quantity), 0) AS TotalQty, ISNULL(SUM(d.Quantity * d.UnitCost), 0) AS TotalCost "
                        + "FROM StockReceipts r "
                        + "LEFT JOIN Suppliers s ON s.SupplierId = r.SupplierId "
                        + "LEFT JOIN StockReceiptDetails d ON d.ReceiptId = r.ReceiptId "
                        + "GROUP BY r.ReceiptId, r.ReceiptCode, r.ReceiptType, r.Status, r.CreatedAt, s.SupplierName "
                        + "ORDER BY r.ReceiptId DESC"));
        model.addAttribute("debts", jdbc.queryForList(
                "SELECT s.SupplierName, SUM(v.Payable - v.Paid) AS Debt, "
                        + "MIN(CASE WHEN v.Payable > v.Paid THEN v.DueDate END) AS NextDue "
                        + "FROM vw_ReceiptDebt v JOIN Suppliers s ON s.SupplierId = v.SupplierId "
                        + "GROUP BY s.SupplierName HAVING SUM(v.Payable - v.Paid) > 0"));
        return "warehouse/receipts";
    }

    @GetMapping("/receipts/new")
    public String form(HttpSession session, Model model) {
        LoginUser user = staff(session);
        if (user == null) return "redirect:/login";
        if (!"WAREHOUSE".equals(user.getRole())) return "redirect:/warehouse/receipts";
        model.addAttribute("variants", jdbc.queryForList(
                "SELECT d.ProductDetailId, d.Sku, p.ProductName, d.Size, d.StockQuantity "
                        + "FROM ProductDetails d JOIN Products p ON p.ProductId = d.ProductId "
                        + "WHERE d.IsActive = 1 ORDER BY p.ProductName, d.Size"));
        return "warehouse/receipt-form";
    }

    @PostMapping("/receipts")
    public String create(@RequestParam String type,
            @RequestParam(required = false) String supplierName,
            @RequestParam(required = false) String note,
            @RequestParam List<Integer> detailId,
            @RequestParam List<Integer> quantity,
            @RequestParam List<BigDecimal> unitCost,
            HttpSession session, RedirectAttributes ra) {
        LoginUser user = staff(session);
        if (user == null) return "redirect:/login";
        try {
            requireKho(user);
            if (detailId.size() != quantity.size() || detailId.size() != unitCost.size()
                    || new HashSet<>(detailId).size() != detailId.size()) {
                throw new IllegalArgumentException("Nhập đủ từng dòng, mỗi size một dòng.");
            }
            List<StockInService.Line> lines = new ArrayList<>();
            for (int i = 0; i < detailId.size(); i++) {
                lines.add(new StockInService.Line(detailId.get(i), quantity.get(i), unitCost.get(i)));
            }
            Integer supplier = "PURCHASE".equals(type) ? supplierId(supplierName) : null;
            int id = stockIn.createDraft(type, supplier, note, user.getId(), lines);
            ra.addFlashAttribute("success", "Đã lưu nháp. Kiểm tra rồi gửi duyệt.");
            return "redirect:/warehouse/receipts/" + id;
        } catch (IllegalArgumentException e) {
            ra.addFlashAttribute("error", e.getMessage());
        } catch (DataAccessException e) {
            ra.addFlashAttribute("error", e.getMostSpecificCause().getMessage());
        }
        return "redirect:/warehouse/receipts/new";
    }

    private Integer supplierId(String name) {
        if (name == null || name.isBlank()) return null;
        String n = name.trim();
        List<Integer> found = jdbc.queryForList(
                "SELECT SupplierId FROM Suppliers WHERE SupplierName = ?", Integer.class, n);
        if (!found.isEmpty()) return found.get(0);
        return jdbc.queryForObject(
                "INSERT INTO Suppliers (SupplierName) OUTPUT inserted.SupplierId VALUES (?)", Integer.class, n);
    }

    @GetMapping("/receipts/{id}")
    public String detail(@PathVariable int id, HttpSession session, Model model) {
        LoginUser user = staff(session);
        if (user == null) return "redirect:/login";
        var rows = jdbc.queryForList(
                "SELECT r.*, s.SupplierName FROM StockReceipts r "
                        + "LEFT JOIN Suppliers s ON s.SupplierId = r.SupplierId WHERE r.ReceiptId = ?", id);
        if (rows.isEmpty()) return "redirect:/warehouse/receipts";
        model.addAttribute("receipt", rows.get(0));
        model.addAttribute("me", user);
        Boolean needsBod = jdbc.queryForObject(
                "SELECT CAST(CASE WHEN SUM(Quantity * UnitCost) >= (SELECT SettingValue FROM AppSettings "
                        + "WHERE SettingKey = 'ApprovalLimit') THEN 1 ELSE 0 END AS BIT) "
                        + "FROM StockReceiptDetails WHERE ReceiptId = ?", Boolean.class, id);
        model.addAttribute("approverRole", Boolean.TRUE.equals(needsBod) ? "BOD" : "WAREHOUSE_MANAGER");
        model.addAttribute("costs", jdbc.queryForList(
                "SELECT * FROM ReceiptCosts WHERE ReceiptId = ? ORDER BY CostId", id));
        model.addAttribute("allocations", jdbc.queryForList(
                "SELECT c.*, pd.Sku FROM CostAllocations c "
                        + "JOIN ProductDetails pd ON pd.ProductDetailId = c.ProductDetailId WHERE c.ReceiptId = ?", id));
        model.addAttribute("payments", jdbc.queryForList(
                "SELECT p.*, a.Username FROM SupplierPayments p JOIN Accounts a ON a.AccountId = p.ConfirmedBy "
                        + "WHERE p.ReceiptId = ? ORDER BY p.PaymentId", id));
        model.addAttribute("paid", jdbc.queryForObject(
                "SELECT ISNULL(SUM(Amount), 0) FROM SupplierPayments WHERE ReceiptId = ?", BigDecimal.class, id));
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
                "SELECT x.DeliveryId, x.Status, x.ReceivedBy, x.ReceivedAt, x.Note, a.Username, "
                        + "ISNULL(SUM(l.GoodQty), 0) AS Good, ISNULL(SUM(l.DefectQty), 0) AS Defect "
                        + "FROM ReceiptDeliveries x JOIN Accounts a ON a.AccountId = x.ReceivedBy "
                        + "LEFT JOIN ReceiptDeliveryLines l ON l.DeliveryId = x.DeliveryId WHERE x.ReceiptId = ? "
                        + "GROUP BY x.DeliveryId, x.Status, x.ReceivedBy, x.ReceivedAt, x.Note, a.Username "
                        + "ORDER BY x.DeliveryId", id));
        List<BigDecimal> payable = jdbc.queryForList(
                "SELECT Payable FROM vw_ReceiptDebt WHERE ReceiptId = ?", BigDecimal.class, id);
        model.addAttribute("payable", payable.isEmpty() ? BigDecimal.ZERO : payable.get(0));
        model.addAttribute("adjustments", jdbc.queryForList(
                "SELECT j.*, pd.Sku, a.Username FROM ReceiptAdjustments j "
                        + "JOIN Accounts a ON a.AccountId = j.CreatedBy "
                        + "LEFT JOIN ProductDetails pd ON pd.ProductDetailId = j.ProductDetailId "
                        + "WHERE j.ReceiptId = ? ORDER BY j.AdjustId", id));
        return "warehouse/receipt-detail";
    }

    /** Chạy 1 thao tác rồi quay lại phiếu, lỗi từ DB hiện ra màn hình. */
    private String act(int id, HttpSession session, RedirectAttributes ra,
            java.util.function.Consumer<LoginUser> action) {
        LoginUser user = staff(session);
        if (user == null) return "redirect:/login";
        try {
            action.accept(user);
            ra.addFlashAttribute("success", "Đã cập nhật.");
        } catch (IllegalArgumentException e) {
            ra.addFlashAttribute("error", e.getMessage());
        } catch (DataAccessException e) {
            ra.addFlashAttribute("error", e.getMostSpecificCause().getMessage());
        }
        return "redirect:/warehouse/receipts/" + id;
    }

    @PostMapping("/receipts/{id}/submit")
    public String submit(@PathVariable int id, HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> { requireKho(u); stockIn.submit(id, u.getId()); });
    }

    @PostMapping("/receipts/{id}/review")
    public String review(@PathVariable int id, @RequestParam String decision,
            @RequestParam(required = false) String note, HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> stockIn.review(id, u.getId(), decision, note));
    }

    @PostMapping("/receipts/{id}/receive")
    public String receive(@PathVariable int id, @RequestParam List<Integer> detailId,
            @RequestParam List<Integer> good, @RequestParam List<Integer> defect,
            @RequestParam(required = false) String note, HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> { requireKho(u); stockIn.receive(id, u.getId(), detailId, good, defect, note); });
    }

    @PostMapping("/receipts/{id}/deliveries/{deliveryId}/post")
    public String post(@PathVariable int id, @PathVariable int deliveryId, HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> stockIn.post(deliveryId, u.getId()));
    }

    @PostMapping("/receipts/{id}/deliveries/{deliveryId}/void")
    public String voidDelivery(@PathVariable int id, @PathVariable int deliveryId,
            HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> { requireKho(u); stockIn.voidDelivery(deliveryId); });
    }

    @PostMapping("/receipts/{id}/edit")
    public String edit(@PathVariable int id, @RequestParam List<Integer> detailId,
            @RequestParam List<Integer> quantity, @RequestParam List<BigDecimal> unitCost,
            HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> { requireKho(u); stockIn.updateDraft(id, u.getId(), detailId, quantity, unitCost); });
    }

    @PostMapping("/receipts/{id}/costs")
    public String addCost(@PathVariable int id, @RequestParam String name, @RequestParam BigDecimal amount,
            @RequestParam(defaultValue = "false") boolean paidToSupplier,
            @RequestParam(required = false) String documentRef, HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> {
            requireKho(u);
            stockIn.addCost(id, u.getId(), name, amount, paidToSupplier, documentRef);
        });
    }

    @PostMapping("/receipts/{id}/lock")
    public String lock(@PathVariable int id, @RequestParam(required = false) String note,
            @RequestParam(required = false) String dueDate, HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> stockIn.lock(id, u.getId(), note,
                dueDate == null || dueDate.isBlank() ? null : java.time.LocalDate.parse(dueDate)));
    }

    @PostMapping("/receipts/{id}/payments")
    public String pay(@PathVariable int id, @RequestParam BigDecimal amount, @RequestParam String documentRef,
            HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> stockIn.pay(id, u.getId(), amount, documentRef));
    }

    @PostMapping("/receipts/{id}/adjustments")
    public String addAdjustment(@PathVariable int id, @RequestParam String type,
            @RequestParam(required = false) Integer detailId,
            @RequestParam(required = false) Integer quantity,
            @RequestParam(required = false) BigDecimal amount,
            @RequestParam String reason, HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> {
            requireKho(u);
            stockIn.addAdjustment(id, u.getId(), type, detailId, quantity, amount, reason);
        });
    }

    @PostMapping("/receipts/{id}/adjustments/{adjustId}/review")
    public String reviewAdjustment(@PathVariable int id, @PathVariable int adjustId,
            @RequestParam boolean approve, HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> stockIn.reviewAdjustment(adjustId, u.getId(), approve));
    }

    @GetMapping("/stock")
    public String stock(HttpSession session, Model model) {
        LoginUser user = staff(session);
        if (user == null) return "redirect:/login";
        model.addAttribute("showCost", !"WAREHOUSE".equals(user.getRole()));
        model.addAttribute("stocks", jdbc.queryForList(
                "SELECT d.Sku, p.ProductName, d.Size, d.StockQuantity AS Central, d.AvgCost, "
                        + "ISNULL((SELECT SUM(b.Quantity) FROM BranchStocks b WHERE b.ProductDetailId = d.ProductDetailId), 0) AS Branch, "
                        + "ISNULL((SELECT SUM(td.Quantity) FROM StockTransferDetails td JOIN StockTransfers t "
                        + "ON t.TransferId = td.TransferId WHERE t.Status = 'IN_TRANSIT' "
                        + "AND td.ProductDetailId = d.ProductDetailId), 0) AS Transit "
                        + "FROM ProductDetails d JOIN Products p ON p.ProductId = d.ProductId "
                        + "ORDER BY p.ProductName, d.Size"));
        model.addAttribute("moves", jdbc.queryForList(
                "SELECT TOP 100 * FROM vw_StockMovementDetail ORDER BY MovementId DESC"));
        return "warehouse/stock";
    }

    @PostMapping("/receipts/{id}/cancel")
    public String cancel(@PathVariable int id, HttpSession s, RedirectAttributes ra) {
        return act(id, s, ra, u -> {
            if (jdbc.update("UPDATE StockReceipts SET Status = 'CANCELLED' "
                    + "WHERE ReceiptId = ? AND Status = 'DRAFT' AND CreatedBy = ?", id, u.getId()) == 0) {
                throw new IllegalArgumentException("Chỉ người lập mới hủy được phiếu nháp.");
            }
        });
    }
}