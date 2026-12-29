package com.polysneaker.polysneaker.controller.warehouse;

import com.polysneaker.polysneaker.dto.LoginUser;

import jakarta.servlet.http.HttpSession;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

import java.util.List;
import java.util.Map;

/** Tổng quan: nhân viên kho và trưởng kho mỗi bên một đường dẫn, một giao diện. */
@Controller
public class WarehouseDashboardController {

    private final JdbcTemplate jdbc;

    public WarehouseDashboardController(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @GetMapping("/warehouse/dashboard")
    public String staffDashboard(HttpSession session, Model model) {
        return build(session, model, "WAREHOUSE", "warehouse/dashboard/dash-staff");
    }

    @GetMapping("/warehouse-manager/dashboard")
    public String managerDashboard(HttpSession session, Model model) {
        return build(session, model, "WAREHOUSE_MANAGER", "warehouse/dashboard/dash-manager");
    }

    private String build(HttpSession session, Model model, String role, String view) {
        if (!(session.getAttribute(LoginUser.SESSION_KEY) instanceof LoginUser me)
                || !role.equals(me.getRole())) {
            return "redirect:/login";
        }
        boolean staff = "WAREHOUSE".equals(role);

        int limit = jdbc.queryForObject(
                "SELECT SettingValue FROM AppSettings WHERE SettingKey = 'ApprovalLimit'", Integer.class);

        List<Map<String, Object>> receipts = jdbc.queryForList(
                "SELECT r.ReceiptId, r.ReceiptCode, r.ReceiptType, r.Status, r.CreatedBy, r.CreatedAt, s.SupplierName, "
                        + "ISNULL(t.Qty, 0) AS Qty, ISNULL(t.Total, 0) AS Total, g.Got, "
                        + "p.DeliveryId AS PendingId, p.ReceivedBy AS PendingBy, p.Good, p.Defect, "
                        + "ISNULL(v.Payable - v.Paid, 0) AS Debt "
                        + "FROM StockReceipts r "
                        + "LEFT JOIN Suppliers s ON s.SupplierId = r.SupplierId "
                        + "OUTER APPLY (SELECT SUM(Quantity) AS Qty, SUM(Quantity * UnitCost) AS Total "
                        + "  FROM StockReceiptDetails WHERE ReceiptId = r.ReceiptId) t "
                        + "OUTER APPLY (SELECT ISNULL(SUM(l.GoodQty), 0) AS Got FROM ReceiptDeliveryLines l "
                        + "  JOIN ReceiptDeliveries x ON x.DeliveryId = l.DeliveryId "
                        + "  WHERE x.ReceiptId = r.ReceiptId AND x.Status = 'POSTED') g "
                        + "OUTER APPLY (SELECT x.DeliveryId, x.ReceivedBy, SUM(l.GoodQty) AS Good, SUM(l.DefectQty) AS Defect "
                        + "  FROM ReceiptDeliveries x JOIN ReceiptDeliveryLines l ON l.DeliveryId = x.DeliveryId "
                        + "  WHERE x.ReceiptId = r.ReceiptId AND x.Status = 'PENDING' "
                        + "  GROUP BY x.DeliveryId, x.ReceivedBy) p "
                        + "LEFT JOIN vw_ReceiptDebt v ON v.ReceiptId = r.ReceiptId "
                        + "ORDER BY r.ReceiptId DESC");

        int todo = 0, pending = 0, waiting = 0;
        long debt = 0;
        for (Map<String, Object> r : receipts) {
            String st = (String) r.get("Status");
            int qty = ((Number) r.get("Qty")).intValue();
            int got = ((Number) r.get("Got")).intValue();
            long total = ((Number) r.get("Total")).longValue();
            boolean mine = ((Number) r.get("CreatedBy")).intValue() == me.getId();
            boolean delivered = r.get("PendingId") != null;
            String approver = total >= limit ? "BOD" : "WAREHOUSE_MANAGER";
            String locker = got < qty ? approver : "WAREHOUSE_MANAGER";

            String task = null;
            if (staff) {
                if ("DRAFT".equals(st) && mine) task = "SUBMIT";
                else if ("APPROVED".equals(st) && !delivered && got < qty) task = "RECEIVE";
                else if ("APPROVED".equals(st) && delivered) task = "REDO";
            } else {
                if ("PENDING".equals(st) && role.equals(approver) && !mine) task = "REVIEW";
                else if ("APPROVED".equals(st) && delivered
                        && ((Number) r.get("PendingBy")).intValue() != me.getId()) task = "POST";
                else if ("APPROVED".equals(st) && !delivered && got > 0 && role.equals(locker)) task = "LOCK";
            }
            r.put("task", task);
            // REDO chỉ là nút sửa lại khi nhập nhầm, không tính là việc phải làm
            if (task != null && !"REDO".equals(task)) todo++;
            if ("PENDING".equals(st)) pending++;
            if ("APPROVED".equals(st)) waiting++;
            debt += ((Number) r.get("Debt")).longValue();

            if ("RECEIVE".equals(task) || "REVIEW".equals(task)) {
                r.put("lines", jdbc.queryForList(
                        "SELECT d.ProductDetailId, pd.Sku, p.ProductName, pd.Size, d.Quantity, d.UnitCost, "
                                + "d.Quantity - ISNULL((SELECT SUM(l.GoodQty) FROM ReceiptDeliveryLines l "
                                + "JOIN ReceiptDeliveries x ON x.DeliveryId = l.DeliveryId "
                                + "WHERE x.ReceiptId = d.ReceiptId AND x.Status = 'POSTED' "
                                + "AND l.ProductDetailId = d.ProductDetailId), 0) AS Remain "
                                + "FROM StockReceiptDetails d "
                                + "JOIN ProductDetails pd ON pd.ProductDetailId = d.ProductDetailId "
                                + "JOIN Products p ON p.ProductId = pd.ProductId WHERE d.ReceiptId = ?",
                        r.get("ReceiptId")));
            }
        }

        model.addAttribute("receipts", receipts);
        model.addAttribute("todo", todo);
        model.addAttribute("pending", pending);
        model.addAttribute("waiting", waiting);
        model.addAttribute("debt", debt);
        model.addAttribute("me", me);
        return view;
    }
}