package com.polysneaker.polysneaker.controller.admin;

import com.polysneaker.polysneaker.security.CurrentUser;
import com.polysneaker.polysneaker.service.admin.AdminDashboardExportService;
import com.polysneaker.polysneaker.service.admin.AdminDashboardService;
import com.polysneaker.polysneaker.service.admin.AdminDashboardService.Snapshot;

import jakarta.servlet.http.HttpSession;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

/** Trang Tổng Quan của admin (/admin): số liệu, biểu đồ và xuất Excel. */
@Controller
public class AdminDashboardController {

    private static final Logger log = LoggerFactory.getLogger(AdminDashboardController.class);
    private static final DateTimeFormatter DMY = DateTimeFormatter.ofPattern("dd/MM/yyyy");

    private final AdminDashboardService service;
    private final AdminDashboardExportService exportService;

    public AdminDashboardController(AdminDashboardService service, AdminDashboardExportService exportService) {
        this.service = service;
        this.exportService = exportService;
    }

    @GetMapping("/admin")
    public String index(@RequestParam(name = "range", defaultValue = "30") int range,
                        HttpSession session,
                        Model model) {
        if (!canManage(session)) {
            return "redirect:/login";
        }
        Snapshot s = service.load(range);

        model.addAttribute("range", s.range());
        model.addAttribute("sinceText", s.since().format(DMY));
        model.addAttribute("kpi", s.kpi());
        model.addAttribute("topCoupons", s.topCoupons());
        model.addAttribute("topVouchers", s.topVouchers());
        model.addAttribute("topProducts", s.topProducts());
        model.addAttribute("chartData", service.chartData(s));
        return "admin/dashboard/dashboard";
    }

    @GetMapping("/admin/dashboard/export")
    public ResponseEntity<byte[]> export(@RequestParam(name = "range", defaultValue = "30") int range,
                                         HttpSession session) {
        if (!canManage(session)) {
            return ResponseEntity.status(403).build();
        }
        try {
            byte[] data = exportService.build(service.load(range));
            String name = "PolySneaker-thong-ke-" + LocalDate.now().format(DateTimeFormatter.BASIC_ISO_DATE) + ".xlsx";
            return ResponseEntity.ok()
                    .header(HttpHeaders.CONTENT_DISPOSITION,
                            ContentDisposition.attachment().filename(name, StandardCharsets.UTF_8).build().toString())
                    .header(HttpHeaders.CACHE_CONTROL, "no-store")
                    .contentType(MediaType.parseMediaType(
                            "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"))
                    .body(data);
        } catch (Exception e) {
            log.error("Xuất Excel tổng quan thất bại", e);
            return ResponseEntity.internalServerError().build();
        }
    }

    /** Chỉ ADMIN / BOD (CurrentUser.MANAGER_ROLES) được xem. */
    private static boolean canManage(HttpSession session) {
        CurrentUser u = CurrentUser.from(session);
        return u != null && u.isManager();
    }
}