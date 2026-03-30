package edu.sm.blockcoding.repository;

import edu.sm.blockcoding.dto.TemplateFileDTO;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.List;

@Repository
public class TemplateFileRepository {

    private final JdbcTemplate jdbcTemplate;

    public TemplateFileRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    private final RowMapper<TemplateFileDTO> fileRowMapper = new RowMapper<TemplateFileDTO>() {
        @Override
        public TemplateFileDTO mapRow(ResultSet rs, int rowNum) throws SQLException {
            TemplateFileDTO file = new TemplateFileDTO();
            file.setFileId(rs.getLong("file_id"));
            file.setTemplateId(rs.getLong("template_id"));
            file.setFileName(rs.getString("file_name"));
            file.setFilePath(rs.getString("file_path"));
            file.setFileSize(rs.getLong("file_size"));
            file.setFileType(rs.getString("file_type"));
            file.setFileOrder(rs.getInt("file_order"));
            file.setIsMain(rs.getBoolean("is_main"));
            
            Timestamp ts = rs.getTimestamp("created_at");
            if (ts != null) {
                file.setCreatedAt(ts.toLocalDateTime());
            }
            
            return file;
        }
    };

    public List<TemplateFileDTO> findByTemplateId(Long templateId) {
        String sql = "SELECT file_id, template_id, file_name, file_path, file_size, file_type, file_order, is_main, created_at " +
                "FROM template_files WHERE template_id = ? ORDER BY file_order ASC, created_at ASC";
        return jdbcTemplate.query(sql, fileRowMapper, templateId);
    }

    public Long insert(TemplateFileDTO file) {
        String sql = "INSERT INTO template_files " +
                "(template_id, file_name, file_path, file_size, file_type, file_order, is_main, created_at) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, NOW())";
        
        jdbcTemplate.update(sql,
                file.getTemplateId(),
                file.getFileName(),
                file.getFilePath(),
                file.getFileSize(),
                file.getFileType(),
                file.getFileOrder(),
                file.getIsMain()
        );
        
        String idSql = "SELECT LAST_INSERT_ID()";
        return jdbcTemplate.queryForObject(idSql, Long.class);
    }

    public int deleteByTemplateId(Long templateId) {
        String sql = "DELETE FROM template_files WHERE template_id = ?";
        return jdbcTemplate.update(sql, templateId);
    }

    public int delete(Long fileId) {
        String sql = "DELETE FROM template_files WHERE file_id = ?";
        return jdbcTemplate.update(sql, fileId);
    }
    
    /**
     * 여러 템플릿 ID로 일괄 조회 (N+1 쿼리 방지)
     */
    public java.util.Map<Long, List<TemplateFileDTO>> findByTemplateIds(List<Long> templateIds) {
        if (templateIds == null || templateIds.isEmpty()) {
            return new java.util.HashMap<>();
        }
        
        String placeholders = templateIds.stream().map(id -> "?").collect(java.util.stream.Collectors.joining(","));
        String sql = "SELECT file_id, template_id, file_name, file_path, file_size, file_type, file_order, is_main, created_at " +
                "FROM template_files WHERE template_id IN (" + placeholders + ") ORDER BY template_id, file_order ASC, created_at ASC";
        
        List<TemplateFileDTO> files = jdbcTemplate.query(sql, fileRowMapper, templateIds.toArray());
        
        // 템플릿 ID별로 그룹화
        java.util.Map<Long, List<TemplateFileDTO>> result = new java.util.HashMap<>();
        for (TemplateFileDTO file : files) {
            result.computeIfAbsent(file.getTemplateId(), k -> new java.util.ArrayList<>()).add(file);
        }
        
        // 템플릿 ID가 없는 경우 빈 리스트 추가
        for (Long templateId : templateIds) {
            result.putIfAbsent(templateId, new java.util.ArrayList<>());
        }
        
        return result;
    }
}

