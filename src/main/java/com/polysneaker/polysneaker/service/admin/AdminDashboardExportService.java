package com.polysneaker.polysneaker.service.admin;

import com.polysneaker.polysneaker.service.admin.AdminDashboardService.Slice;
import com.polysneaker.polysneaker.service.admin.AdminDashboardService.Snapshot;
import org.apache.poi.ss.usermodel.BorderStyle;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellStyle;
import org.apache.poi.ss.usermodel.FillPatternType;
import org.apache.poi.ss.usermodel.Font;
import org.apache.poi.ss.usermodel.HorizontalAlignment;
import org.apache.poi.ss.usermodel.IndexedColors;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.xssf.usermodel.XSSFCellStyle;
import org.apache.poi.xssf.usermodel.XSSFColor;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/** Xuất số liệu trang Tổng Quan ra file Excel nhiều sheet, đúng với kỳ đang xem. */
@Service
public class AdminDashboardExportService {

    private static final DateTimeFormatter DMY = DateTimeFormatter.ofPattern("dd/MM/yyyy");

    public byte[] build(Snapshot s) throws IOException {
        try (XSSFWorkbook wb = new XSSFWorkbook(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            Styles st = new Styles(wb);
            Map<String, Object> k = s.kpi();

            // ---- Sheet 1: Tổng quan ----
            Sheet sh = sheet(wb, "Tổng quan", st, s);
            int r = 4;
            List<Object[]> rows = new ArrayList<>();
            rows.add(new Object[]{"Doanh thu đã thanh toán (đ)", k.get("Revenue")});
            rows.add(new Object[]{"Số đơn hàng (không tính đơn đã hủy)", k.get("Orders")});
            rows.add(new Object[]{"Tổng tiền đã giảm bằng coupon / voucher (đ)", k.get("TotalDiscount")});
            rows.add(new Object[]{"Tổng khách hàng", k.get("TotalCustomers")});
            rows.add(new Object[]{"Khách hàng mới trong kỳ", k.get("NewCustomers")});
            rows.add(new Object[]{"Tổng sản phẩm", k.get("TotalProducts")});
            rows.add(new Object[]{"Sản phẩm đăng mới trong kỳ", k.get("NewProducts")});
            rows.add(new Object[]{"Coupon đang chạy", k.get("CouponActive")});
            rows.add(new Object[]{"Lượt dùng coupon trong kỳ", k.get("CouponUses")});
            rows.add(new Object[]{"Voucher đang chạy", k.get("VoucherActive")});
            rows.add(new Object[]{"Lượt dùng voucher trong kỳ", k.get("VoucherUses")});
            table(sh, r, "Chỉ số chính", new String[]{"Chỉ số", "Giá trị"}, rows, st);

            // ---- Sheet 2: Sản phẩm ----
            sh = sheet(wb, "Sản phẩm", st, s);
            r = 4;
            r = table(sh, r, "Sản phẩm theo danh mục", SLICE_HEAD, sliceRows(s.category()), st);
            r = table(sh, r, "Sản phẩm theo đối tượng", SLICE_HEAD, sliceRows(s.audience()), st);
            r = table(sh, r, "Tình trạng kho (sản phẩm đang bán)", SLICE_HEAD, sliceRows(s.stock()), st);
            List<Object[]> top = new ArrayList<>();
            for (Map<String, Object> p : s.topProducts()) {
                top.add(new Object[]{p.get("ProductName"), p.get("SalePrice"), p.get("Sold")});
            }
            table(sh, r, "Top 5 sản phẩm bán chạy (toàn thời gian)",
                    new String[]{"Sản phẩm", "Giá bán (đ)", "Đã bán"}, top, st);

            // ---- Sheet 3: Khách hàng ----
            sh = sheet(wb, "Khách hàng", st, s);
            r = 4;
            r = table(sh, r, "Trạng thái tài khoản khách hàng", SLICE_HEAD, sliceRows(s.customerStatus()), st);
            List<Object[]> trend = new ArrayList<>();
            for (int i = 0; i < s.trend().labels().size(); i++) {
                trend.add(new Object[]{s.trend().labels().get(i), s.trend().customers().get(i),
                        s.trend().products().get(i)});
            }
            table(sh, r, "Xu hướng theo thời gian",
                    new String[]{"Mốc thời gian", "Khách đăng ký mới", "Sản phẩm đăng mới"}, trend, st);

            // ---- Sheet 4: Coupon ----
            sh = sheet(wb, "Coupon", st, s);
            r = 4;
            r = table(sh, r, "Trạng thái coupon", SLICE_HEAD, sliceRows(s.couponStatus()), st);
            List<Object[]> tc = new ArrayList<>();
            for (Map<String, Object> c : s.topCoupons()) {
                tc.add(new Object[]{c.get("Code"), c.get("Title"), c.get("Uses"), c.get("Discount")});
            }
            table(sh, r, "Top coupon được dùng nhiều nhất trong kỳ",
                    new String[]{"Mã", "Tiêu đề", "Lượt dùng", "Tiền đã giảm (đ)"}, tc, st);

            // ---- Sheet 5: Voucher ----
            sh = sheet(wb, "Voucher", st, s);
            r = 4;
            r = table(sh, r, "Trạng thái voucher", SLICE_HEAD, sliceRows(s.voucherStatus()), st);
            List<Object[]> tv = new ArrayList<>();
            for (Map<String, Object> v : s.topVouchers()) {
                tv.add(new Object[]{v.get("Code"), v.get("Title"), v.get("Uses")});
            }
            table(sh, r, "Top voucher được dùng nhiều nhất trong kỳ",
                    new String[]{"Mã", "Tiêu đề", "Lượt dùng"}, tv, st);

            wb.write(out);
            return out.toByteArray();
        }
    }

    private static final String[] SLICE_HEAD = {"Nhóm", "Số lượng", "Tỷ lệ"};

    private static List<Object[]> sliceRows(List<Slice> list) {
        List<Object[]> rows = new ArrayList<>();
        for (Slice sl : list) {
            rows.add(new Object[]{sl.label(), sl.value(), sl.percent()});   // Double = phần trăm
        }
        return rows;
    }

    /** Tạo sheet kèm tiêu đề báo cáo + kỳ báo cáo ở 2 dòng đầu. */
    private Sheet sheet(XSSFWorkbook wb, String name, Styles st, Snapshot s) {
        Sheet sh = wb.createSheet(name);
        text(sh.createRow(0), 0, "BÁO CÁO TỔNG QUAN POLYSNEAKER", st.title);
        String period = s.range() == 365 ? "12 tháng gần nhất" : s.range() + " ngày gần nhất";
        text(sh.createRow(1), 0, "Kỳ báo cáo: " + period + " (từ " + s.since().format(DMY) + " đến nay)", st.note);
        text(sh.createRow(2), 0, "Xuất lúc: " + LocalDateTime.now().format(DateTimeFormatter.ofPattern("HH:mm dd/MM/yyyy")), st.note);
        sh.setColumnWidth(0, 44 * 256);
        for (int i = 1; i < 5; i++) {
            sh.setColumnWidth(i, 22 * 256);
        }
        return sh;
    }

    /** Ghi 1 bảng (tên bảng, dòng tiêu đề, các dòng dữ liệu). Trả về dòng trống kế tiếp. */
    private int table(Sheet sh, int row, String heading, String[] heads, List<Object[]> rows, Styles st) {
        text(sh.createRow(row++), 0, heading, st.section);
        Row hr = sh.createRow(row++);
        for (int i = 0; i < heads.length; i++) {
            text(hr, i, heads[i], st.head);
        }
        if (rows.isEmpty()) {
            text(sh.createRow(row++), 0, "Chưa có dữ liệu", st.note);
        }
        for (Object[] data : rows) {
            Row x = sh.createRow(row++);
            for (int i = 0; i < data.length; i++) {
                put(x, i, data[i], st);
            }
        }
        return row + 1;
    }

    private void put(Row row, int col, Object v, Styles st) {
        Cell c = row.createCell(col);
        if (v instanceof Double d) {                 // Double chỉ dùng cho phần trăm
            c.setCellValue(d);
            c.setCellStyle(st.percent);
        } else if (v instanceof Number n) {
            c.setCellValue(n.doubleValue());
            c.setCellStyle(st.number);
        } else {
            c.setCellValue(v == null ? "" : String.valueOf(v));
            c.setCellStyle(st.text);
        }
    }

    private void text(Row row, int col, String value, CellStyle style) {
        Cell c = row.createCell(col);
        c.setCellValue(value);
        c.setCellStyle(style);
    }

    /** Toàn bộ kiểu ô dùng trong file. */
    private static class Styles {
        final CellStyle title, note, section, head, text, number, percent;

        Styles(XSSFWorkbook wb) {
            Font titleFont = wb.createFont();
            titleFont.setBold(true);
            titleFont.setFontHeightInPoints((short) 16);
            Font bold = wb.createFont();
            bold.setBold(true);
            bold.setFontHeightInPoints((short) 12);
            Font white = wb.createFont();
            white.setBold(true);
            white.setColor(IndexedColors.WHITE.getIndex());
            Font grey = wb.createFont();
            grey.setItalic(true);

            title = wb.createCellStyle();
            title.setFont(titleFont);
            note = wb.createCellStyle();
            note.setFont(grey);
            section = wb.createCellStyle();
            section.setFont(bold);

            XSSFCellStyle h = wb.createCellStyle();
            h.setFont(white);
            h.setFillForegroundColor(new XSSFColor(new byte[]{(byte) 0xF7, (byte) 0x94, (byte) 0x1D}, null));
            h.setFillPattern(FillPatternType.SOLID_FOREGROUND);
            h.setAlignment(HorizontalAlignment.CENTER);
            border(h);
            head = h;

            text = wb.createCellStyle();
            border(text);
            number = wb.createCellStyle();
            number.setDataFormat(wb.createDataFormat().getFormat("#,##0"));
            border(number);
            percent = wb.createCellStyle();
            percent.setDataFormat(wb.createDataFormat().getFormat("0.0\"%\""));
            border(percent);
        }

        private static void border(CellStyle s) {
            s.setBorderTop(BorderStyle.THIN);
            s.setBorderBottom(BorderStyle.THIN);
            s.setBorderLeft(BorderStyle.THIN);
            s.setBorderRight(BorderStyle.THIN);
        }
    }
}