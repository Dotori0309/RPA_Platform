package edu.sm.blockcoding.repository;

import edu.sm.blockcoding.dto.ReportDTO;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Repository
public class ReportRepository {

    private final JdbcTemplate jdbcTemplate;

    public ReportRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    private final RowMapper<ReportDTO> reportRowMapper = new RowMapper<ReportDTO>() {
        @Override
        public ReportDTO mapRow(ResultSet rs, int rowNum) throws SQLException {
            ReportDTO report = new ReportDTO();
            report.setReportId(rs.getLong("report_id"));
            report.setReporterUserId(rs.getLong("reporter_user_id"));
            report.setReportType(rs.getString("report_type"));
            report.setTargetId(rs.getLong("target_id"));
            report.setReason(rs.getString("reason"));
            report.setDescription(rs.getString("description"));
            report.setStatus(rs.getString("status"));
            
            Long adminUserId = rs.getLong("admin_user_id");
            if (!rs.wasNull()) {
                report.setAdminUserId(adminUserId);
            }
            
            report.setAdminComment(rs.getString("admin_comment"));
            
            Timestamp createdTs = rs.getTimestamp("created_at");
            if (createdTs != null) {
                report.setCreatedAt(createdTs.toLocalDateTime());
            }
            
            Timestamp processedTs = rs.getTimestamp("processed_at");
            if (processedTs != null) {
                report.setProcessedAt(processedTs.toLocalDateTime());
            }
            
            return report;
        }
    };

    public List<ReportDTO> findAll(String status) {
        StringBuilder sql = new StringBuilder(
                "SELECT report_id, reporter_user_id, report_type, target_id, reason, description, " +
                "status, admin_user_id, admin_comment, created_at, processed_at " +
                "FROM reports "
        );
        
        if (status != null && !status.isEmpty()) {
            sql.append("WHERE status = ? ");
        }
        
        sql.append("ORDER BY created_at DESC");
        
        if (status != null && !status.isEmpty()) {
            return jdbcTemplate.query(sql.toString(), reportRowMapper, status);
        } else {
            return jdbcTemplate.query(sql.toString(), reportRowMapper);
        }
    }

    public Optional<ReportDTO> findById(Long reportId) {
        String sql = "SELECT report_id, reporter_user_id, report_type, target_id, reason, description, " +
                "status, admin_user_id, admin_comment, created_at, processed_at " +
                "FROM reports WHERE report_id = ?";
        List<ReportDTO> result = jdbcTemplate.query(sql, reportRowMapper, reportId);
        return result.stream().findFirst();
    }

    public Long insert(ReportDTO report) {
        String sql = "INSERT INTO reports " +
                "(reporter_user_id, report_type, target_id, reason, description, status, created_at) " +
                "VALUES (?, ?, ?, ?, ?, '대기', NOW())";
        
        jdbcTemplate.update(sql,
                report.getReporterUserId(),
                report.getReportType(),
                report.getTargetId(),
                report.getReason(),
                report.getDescription()
        );
        
        String idSql = "SELECT LAST_INSERT_ID()";
        return jdbcTemplate.queryForObject(idSql, Long.class);
    }

    public int processReport(Long reportId, Long adminUserId, String status, String adminComment) {
        String sql = "UPDATE reports SET status = ?, admin_user_id = ?, admin_comment = ?, processed_at = NOW() " +
                "WHERE report_id = ?";
        return jdbcTemplate.update(sql, status, adminUserId, adminComment, reportId);
    }
}

