package com.polysneaker.polysneaker.service.admin;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.YearMonth;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Số liệu cho trang Tổng Quan (JdbcTemplate, SQL Server).
 * Kỳ xem: 7 / 30 / 90 ngày gần nhất, hoặc 365 = 12 tháng gần nhất (biểu đồ xu hướng gom theo tháng).
 */
@Service
public class AdminDashboardService {

    /** Một miếng của biểu đồ tròn: nhãn, số lượng, phần trăm (làm tròn 1 số lẻ). */
    public record Slice(String label, long value, double percent) {
    }

    /** Xu hướng theo ngày (hoặc theo tháng khi xem 12 tháng). */
    public record Trend(List<String> labels, List<Integer> customers, List<Integer> products) {
    }

    /** Toàn bộ số liệu của 1 lần xem, dùng chung cho trang web và file Excel. */
    public record Snapshot(int range, LocalDate since, Map<String, Object> kpi,
                           List<Slice> category, List<Slice> audience, List<Slice> stock,
                           List<Slice> customerStatus, Trend trend,
                           List<Slice> couponStatus, List<Slice> voucherStatus,
                           List<Map<String, Object>> topCoupons, List<Map<String, Object>> topVouchers,
                           List<Map<String, Object>> topProducts) {
    }

    private static final Set<Integer> RANGES = Set.of(7, 30, 90, 365);

    private final JdbcTemplate jdbc;

    public AdminDashboardService(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public static int normalizeRange(int range) {
        return RANGES.contains(range) ? range : 30;
    }

    public Snapshot load(int rangeDays) {
        int range = normalizeRange(rangeDays);
        boolean monthly = range == 365;
        LocalDate today = LocalDate.now();
        LocalDate sinceDate = monthly ? today.withDayOfMonth(1).minusMonths(11) : today.minusDays(range - 1L);
        Timestamp since = Timestamp.valueOf(sinceDate.atStartOfDay());

        // ----- Sản phẩm -----
        List<Slice> category = slices("SELECT c.CategoryName AS Label, COUNT(*) AS Total FROM dbo.Products p "
                + "JOIN dbo.Categories c ON c.CategoryId = p.CategoryId "
                + "GROUP BY c.CategoryName ORDER BY COUNT(*) DESC");
        List<Slice> audience = slices("SELECT CASE WHEN Audience = 'KIDS' THEN N'Trẻ em' ELSE N'Người lớn' END AS Label, "
                + "COUNT(*) AS Total FROM dbo.Products GROUP BY Audience ORDER BY COUNT(*) DESC");

        Map<String, Object> st = jdbc.queryForMap("SELECT "
                + "ISNULL(SUM(CASE WHEN Stock > 10 THEN 1 ELSE 0 END), 0) AS InStock, "
                + "ISNULL(SUM(CASE WHEN Stock BETWEEN 1 AND 10 THEN 1 ELSE 0 END), 0) AS LowStock, "
                + "ISNULL(SUM(CASE WHEN Stock = 0 THEN 1 ELSE 0 END), 0) AS OutOfStock "
                + "FROM (SELECT p.ProductId, ISNULL(SUM(pd.StockQuantity), 0) AS Stock FROM dbo.Products p "
                + "LEFT JOIN dbo.ProductDetails pd ON pd.ProductId = p.ProductId AND pd.IsActive = 1 "
                + "WHERE p.IsActive = 1 GROUP BY p.ProductId) s");
        Map<String, Long> stockCounts = new LinkedHashMap<>();
        stockCounts.put("Còn hàng", num(st, "InStock"));
        stockCounts.put("Sắp hết (≤ 10)", num(st, "LowStock"));
        stockCounts.put("Hết hàng", num(st, "OutOfStock"));

        // ----- Khách hàng -----
        long activeCustomers = count("SELECT COUNT(*) FROM dbo.Accounts WHERE Role = 'CUSTOMER' AND IsActive = 1");
        long lockedCustomers = count("SELECT COUNT(*) FROM dbo.Accounts WHERE Role = 'CUSTOMER' AND IsActive = 0");
        Map<String, Long> customerCounts = new LinkedHashMap<>();
        customerCounts.put("Đang hoạt động", activeCustomers);
        customerCounts.put("Đã khóa", lockedCustomers);

        // ----- Coupon / Voucher -----
        List<Slice> couponStatus = slices("SELECT CASE EffectiveStatus WHEN 'ACTIVE' THEN N'Đang chạy' "
                + "WHEN 'UPCOMING' THEN N'Sắp diễn ra' WHEN 'EXPIRED' THEN N'Hết hạn' "
                + "WHEN 'USED_UP' THEN N'Hết lượt' ELSE N'Đã tắt' END AS Label, COUNT(*) AS Total "
                + "FROM dbo.vw_CouponSummary GROUP BY EffectiveStatus ORDER BY COUNT(*) DESC");
        List<Slice> voucherStatus = slices("SELECT CASE S WHEN 'ACTIVE' THEN N'Đang chạy' "
                + "WHEN 'UPCOMING' THEN N'Sắp diễn ra' WHEN 'EXPIRED' THEN N'Hết hạn' "
                + "WHEN 'USED' THEN N'Đã dùng' ELSE N'Đã thu hồi' END AS Label, COUNT(*) AS Total FROM ("
                + "SELECT CASE WHEN Status = 'REVOKED' THEN 'REVOKED' "
                + "WHEN AccountId IS NOT NULL AND Status = 'USED' THEN 'USED' "
                + "WHEN ExpiresAt < GETDATE() THEN 'EXPIRED' "
                + "WHEN StartsAt > GETDATE() THEN 'UPCOMING' ELSE 'ACTIVE' END AS S FROM dbo.Vouchers) x "
                + "GROUP BY S ORDER BY COUNT(*) DESC");

        // ----- Chỉ số tổng -----
        Map<String, Object> kpi = new LinkedHashMap<>();
        kpi.put("TotalProducts", count("SELECT COUNT(*) FROM dbo.Products"));
        kpi.put("ActiveProducts", count("SELECT COUNT(*) FROM dbo.Products WHERE IsActive = 1"));
        kpi.put("NewProducts", count("SELECT COUNT(*) FROM dbo.Products WHERE CreatedAt >= ?", since));
        kpi.put("TotalCustomers", activeCustomers + lockedCustomers);
        kpi.put("NewCustomers", count("SELECT COUNT(*) FROM dbo.Accounts WHERE Role = 'CUSTOMER' AND CreatedAt >= ?", since));
        kpi.put("ActiveCustomers", activeCustomers);
        kpi.put("LockedCustomers", lockedCustomers);
        kpi.put("Orders", count("SELECT COUNT(*) FROM dbo.Orders WHERE Status <> 'CANCELLED' AND CreatedAt >= ?", since));
        kpi.put("Revenue", count("SELECT ISNULL(SUM(TotalAmount), 0) FROM dbo.Orders "
                + "WHERE PaymentStatus = 'PAID' AND Status <> 'CANCELLED' AND PaidAt >= ?", since));
        kpi.put("TotalDiscount", count("SELECT ISNULL(SUM(DiscountAmount), 0) FROM dbo.Orders "
                + "WHERE Status <> 'CANCELLED' AND CreatedAt >= ?", since));
        kpi.put("CouponUses", count("SELECT COUNT(*) FROM dbo.CouponUsages WHERE UsedAt >= ?", since));
        kpi.put("CouponActive", valueOf(couponStatus, "Đang chạy"));
        // Voucher dùng chung ghi ở VoucherUsages; voucher riêng ghi ngay trên bảng Vouchers (Status = USED)
        kpi.put("VoucherUses", count("SELECT (SELECT COUNT(*) FROM dbo.VoucherUsages WHERE UsedAt >= ?) "
                + "+ (SELECT COUNT(*) FROM dbo.Vouchers WHERE AccountId IS NOT NULL AND Status = 'USED' AND UsedAt >= ?)",
                since, since));
        kpi.put("VoucherActive", valueOf(voucherStatus, "Đang chạy"));

        // ----- Bảng xếp hạng -----
        List<Map<String, Object>> topCoupons = jdbc.queryForList(
                "SELECT TOP 5 c.Code, c.Title, COUNT(*) AS Uses, ISNULL(SUM(cu.DiscountAmount), 0) AS Discount "
                        + "FROM dbo.CouponUsages cu JOIN dbo.Coupons c ON c.CouponId = cu.CouponId "
                        + "WHERE cu.UsedAt >= ? GROUP BY c.Code, c.Title ORDER BY COUNT(*) DESC", since);
        List<Map<String, Object>> topVouchers = jdbc.queryForList(
                "SELECT TOP 5 v.Code, v.Title, SUM(x.Uses) AS Uses FROM ("
                        + "SELECT VoucherId, COUNT(*) AS Uses FROM dbo.VoucherUsages WHERE UsedAt >= ? GROUP BY VoucherId "
                        + "UNION ALL "
                        + "SELECT VoucherId, 1 FROM dbo.Vouchers WHERE AccountId IS NOT NULL AND Status = 'USED' AND UsedAt >= ?"
                        + ") x JOIN dbo.Vouchers v ON v.VoucherId = x.VoucherId "
                        + "GROUP BY v.Code, v.Title ORDER BY SUM(x.Uses) DESC", since, since);
        List<Map<String, Object>> topProducts = jdbc.queryForList(
                "SELECT TOP 5 p.ProductName, p.SalePrice, SUM(pd.SoldQuantity) AS Sold FROM dbo.Products p "
                        + "JOIN dbo.ProductDetails pd ON pd.ProductId = p.ProductId "
                        + "GROUP BY p.ProductId, p.ProductName, p.SalePrice "
                        + "HAVING SUM(pd.SoldQuantity) > 0 ORDER BY SUM(pd.SoldQuantity) DESC");

        return new Snapshot(range, sinceDate, kpi, category, audience, slicesOf(stockCounts),
                slicesOf(customerCounts), trend(sinceDate, today, monthly, since),
                couponStatus, voucherStatus, topCoupons, topVouchers, topProducts);
    }

    // =====================================================================
    //  JSON cho Chart.js (tự ghép để không phụ thuộc thư viện JSON)
    // =====================================================================

    public String chartData(Snapshot s) {
        Trend t = s.trend();
        return "{"
                + "\"category\":" + sliceJson(s.category()) + ","
                + "\"audience\":" + sliceJson(s.audience()) + ","
                + "\"stock\":" + sliceJson(s.stock()) + ","
                + "\"customerStatus\":" + sliceJson(s.customerStatus()) + ","
                + "\"couponStatus\":" + sliceJson(s.couponStatus()) + ","
                + "\"voucherStatus\":" + sliceJson(s.voucherStatus()) + ","
                + "\"trend\":{\"labels\":" + strings(t.labels())
                + ",\"customers\":" + numbers(t.customers())
                + ",\"products\":" + numbers(t.products()) + "}"
                + "}";
    }

    private static String sliceJson(List<Slice> list) {
        List<String> labels = new ArrayList<>();
        List<Long> values = new ArrayList<>();
        List<Double> percents = new ArrayList<>();
        for (Slice sl : list) {
            labels.add(sl.label());
            values.add(sl.value());
            percents.add(sl.percent());
        }
        return "{\"labels\":" + strings(labels) + ",\"values\":" + numbers(values)
                + ",\"percents\":" + numbers(percents) + "}";
    }

    private static String strings(List<String> list) {
        StringBuilder b = new StringBuilder("[");
        for (int i = 0; i < list.size(); i++) {
            if (i > 0) b.append(',');
            b.append(quote(list.get(i)));
        }
        return b.append(']').toString();
    }

    private static String numbers(List<? extends Number> list) {
        StringBuilder b = new StringBuilder("[");
        for (int i = 0; i < list.size(); i++) {
            if (i > 0) b.append(',');
            b.append(list.get(i));
        }
        return b.append(']').toString();
    }

    /** Bọc chuỗi an toàn để nhúng vào thẻ script (chặn cả </script>). */
    private static String quote(String s) {
        StringBuilder b = new StringBuilder("\"");
        for (char ch : s.toCharArray()) {
            switch (ch) {
                case '"' -> b.append("\\\"");
                case '\\' -> b.append("\\\\");
                case '<' -> b.append("\\u003c");
                case '>' -> b.append("\\u003e");
                case '&' -> b.append("\\u0026");
                default -> {
                    if (ch < 0x20) b.append(String.format("\\u%04x", (int) ch));
                    else b.append(ch);
                }
            }
        }
        return b.append('"').toString();
    }

    // =====================================================================
    //  HELPER
    // =====================================================================

    private Trend trend(LocalDate sinceDate, LocalDate today, boolean monthly, Timestamp since) {
        int len = monthly ? 7 : 10;                      // 'yyyy-MM' hoặc 'yyyy-MM-dd'
        Map<String, Integer> customers = series("dbo.Accounts", "Role = 'CUSTOMER' AND ", len, since);
        Map<String, Integer> products = series("dbo.Products", "", len, since);

        List<String> labels = new ArrayList<>();
        List<Integer> c = new ArrayList<>();
        List<Integer> p = new ArrayList<>();
        if (monthly) {
            YearMonth m = YearMonth.from(sinceDate);
            for (int i = 0; i < 12; i++) {
                String key = m.toString();
                labels.add(String.format("%02d/%d", m.getMonthValue(), m.getYear()));
                c.add(customers.getOrDefault(key, 0));
                p.add(products.getOrDefault(key, 0));
                m = m.plusMonths(1);
            }
        } else {
            for (LocalDate d = sinceDate; !d.isAfter(today); d = d.plusDays(1)) {
                String key = d.toString();
                labels.add(String.format("%02d/%02d", d.getDayOfMonth(), d.getMonthValue()));
                c.add(customers.getOrDefault(key, 0));
                p.add(products.getOrDefault(key, 0));
            }
        }
        return new Trend(labels, c, p);
    }

    /** Đếm số dòng mới theo ngày (len = 10) hoặc theo tháng (len = 7). table / extraWhere là hằng số trong code. */
    private Map<String, Integer> series(String table, String extraWhere, int len, Timestamp since) {
        String key = "CONVERT(VARCHAR(" + len + "), CreatedAt, 23)";
        Map<String, Integer> out = new HashMap<>();
        for (Map<String, Object> r : jdbc.queryForList("SELECT " + key + " AS K, COUNT(*) AS N FROM " + table
                + " WHERE " + extraWhere + "CreatedAt >= ? GROUP BY " + key, since)) {
            out.put(String.valueOf(r.get("K")), ((Number) r.get("N")).intValue());
        }
        return out;
    }

    private List<Slice> slices(String sql, Object... args) {
        Map<String, Long> counts = new LinkedHashMap<>();
        for (Map<String, Object> r : jdbc.queryForList(sql, args)) {
            counts.put(String.valueOf(r.get("Label")), ((Number) r.get("Total")).longValue());
        }
        return slicesOf(counts);
    }

    private static List<Slice> slicesOf(Map<String, Long> counts) {
        long total = counts.values().stream().mapToLong(Long::longValue).sum();
        List<Slice> out = new ArrayList<>();
        counts.forEach((label, v) -> out.add(new Slice(label, v, total == 0 ? 0 : Math.round(v * 1000.0 / total) / 10.0)));
        return out;
    }

    private static long valueOf(List<Slice> list, String label) {
        return list.stream().filter(s -> s.label().equals(label)).mapToLong(Slice::value).findFirst().orElse(0);
    }

    private long count(String sql, Object... args) {
        Long v = jdbc.queryForObject(sql, Long.class, args);
        return v == null ? 0 : v;
    }

    private static long num(Map<String, Object> m, String key) {
        Object o = m.get(key);
        return o == null ? 0 : ((Number) o).longValue();
    }
}