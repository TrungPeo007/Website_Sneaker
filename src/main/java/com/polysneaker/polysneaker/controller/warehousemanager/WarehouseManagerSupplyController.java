package com.polysneaker.polysneaker.controller.warehousemanager;

import com.polysneaker.polysneaker.dto.LoginUser;

import jakarta.servlet.http.HttpSession;
import org.springframework.dao.DataAccessException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Controller;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.List;

/** Trưởng kho duyệt yêu cầu cấp hàng cho chi nhánh. */
@Controller
@RequestMapping("/warehouse-manager/supply")
public class WarehouseManagerSupplyController {

    private final JdbcTemplate jdbc;
    private final TransactionTemplate tx;

    public WarehouseManagerSupplyController(JdbcTemplate jdbc, PlatformTransactionManager manager) {
        this.jdbc = jdbc;
        this.tx = new TransactionTemplate(manager);
    }

    private LoginUser manager(HttpSession session) {
        Object o = session.getAttribute(LoginUser.SESSION_KEY);
        return o instanceof LoginUser u && "WAREHOUSE_MANAGER".equals(u.getRole()) ? u : null;
    }

    @GetMapping
    public String list(HttpSession session, Model model) {
        if (manager(session) == null) return "redirect:/login";
        model.addAttribute("transfers", jdbc.queryForList(
                "SELECT t.TransferId, t.Status, t.Note, t.ReceiveNote, b.BranchName "
                        + "FROM StockTransfers t JOIN Branches b ON b.BranchId = t.BranchId "
                        + "WHERE t.Status <> 'DRAFT' "
                        + "ORDER BY CASE t.Status WHEN 'REQUESTED' THEN 0 ELSE 1 END, t.TransferId DESC"));
        model.addAttribute("lines", jdbc.queryForList(
                "SELECT d.TransferId, d.ProductDetailId, pd.Sku, p.ProductName, pd.Size, "
                        + "d.RequestedQty, d.Quantity, d.ReceivedQty, d.DamagedQty, "
                        + "pd.StockQuantity - ISNULL((SELECT SUM(x.Quantity) FROM StockTransferDetails x "
                        + "JOIN StockTransfers h ON h.TransferId = x.TransferId "
                        + "WHERE h.Status = 'APPROVED' AND x.ProductDetailId = d.ProductDetailId), 0) AS Available "
                        + "FROM StockTransferDetails d "
                        + "JOIN ProductDetails pd ON pd.ProductDetailId = d.ProductDetailId "
                        + "JOIN Products p ON p.ProductId = pd.ProductId"));
        return "warehouse-manager/manager-supply";
    }

    @PostMapping("/{id}/review")
    public String review(@PathVariable int id, @RequestParam boolean approve,
            @RequestParam(required = false) String note,
            @RequestParam(required = false) List<Integer> detailId,
            @RequestParam(required = false) List<Integer> quantity,
            HttpSession session, RedirectAttributes ra) {
        LoginUser user = manager(session);
        if (user == null) return "redirect:/login";
        try {
            // DB từ chối thì số duyệt cũng được hoàn lại
            tx.executeWithoutResult(status -> {
                if (approve) {
                    if (detailId == null || quantity == null || detailId.size() != quantity.size()
                            || quantity.stream().anyMatch(q -> q == null || q < 0)) {
                        throw new IllegalArgumentException("Số duyệt không hợp lệ.");
                    }
                    for (int i = 0; i < detailId.size(); i++) {
                        jdbc.update("UPDATE d SET Quantity = ? FROM StockTransferDetails d "
                                + "JOIN StockTransfers t ON t.TransferId = d.TransferId "
                                + "WHERE d.TransferId = ? AND d.ProductDetailId = ? AND t.Status = 'REQUESTED'",
                                quantity.get(i), id, detailId.get(i));
                    }
                }
                jdbc.update("EXEC dbo.sp_ReviewSupply ?, ?, ?, ?", id, user.getId(), approve, note);
            });
            ra.addFlashAttribute("success", "Đã cập nhật.");
        } catch (IllegalArgumentException e) {
            ra.addFlashAttribute("error", e.getMessage());
        } catch (DataAccessException e) {
            ra.addFlashAttribute("error", e.getMostSpecificCause().getMessage());
        }
        return "redirect:/warehouse-manager/supply";
    }

    @PostMapping("/{id}/cancel")
    public String cancel(@PathVariable int id, HttpSession session, RedirectAttributes ra) {
        if (manager(session) == null) return "redirect:/login";
        int n = jdbc.update("UPDATE StockTransfers SET Status = 'CANCELLED' "
                + "WHERE TransferId = ? AND Status = 'APPROVED'", id);
        ra.addFlashAttribute(n == 1 ? "success" : "error",
                n == 1 ? "Đã hủy, hàng giữ được nhả." : "Phiếu này không hủy được.");
        return "redirect:/warehouse-manager/supply";
    }
}