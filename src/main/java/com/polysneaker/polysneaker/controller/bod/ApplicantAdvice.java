package com.polysneaker.polysneaker.controller.bod;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ModelAttribute;

import java.util.List;
import java.util.Map;

/** Đưa danh sách ứng viên đã duyệt sang trang Tài Khoản, không phải sửa BodController. */
@ControllerAdvice(assignableTypes = BodController.class)
public class ApplicantAdvice {

    private final JdbcTemplate jdbc;

    public ApplicantAdvice(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @ModelAttribute("applicants")
    public List<Map<String, Object>> applicants() {
        return jdbc.queryForList("SELECT ApplicationId, Email, Note FROM JobApplications "
                + "WHERE Status = 'APPROVED' ORDER BY ApplicationId");
    }
}