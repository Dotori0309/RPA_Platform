package edu.sm.blockcoding.repository;

import edu.sm.blockcoding.dto.TemplateCommentDTO;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.List;
import java.util.Optional;

@Repository
public class TemplateCommentRepository {

    private final JdbcTemplate jdbcTemplate;

    public TemplateCommentRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    private final RowMapper<TemplateCommentDTO> commentRowMapper = new RowMapper<TemplateCommentDTO>() {
        @Override
        public TemplateCommentDTO mapRow(ResultSet rs, int rowNum) throws SQLException {
            TemplateCommentDTO comment = new TemplateCommentDTO();
            comment.setCommentId(rs.getLong("comment_id"));
            comment.setTemplateId(rs.getLong("template_id"));
            comment.setUserId(rs.getLong("user_id"));
            
            Long parentCommentId = rs.getLong("parent_comment_id");
            if (!rs.wasNull()) {
                comment.setParentCommentId(parentCommentId);
            }
            
            comment.setContent(rs.getString("content"));
            comment.setLikeCount(rs.getInt("like_count"));
            comment.setIsDeleted(rs.getBoolean("is_deleted"));
            
            Timestamp deletedTs = rs.getTimestamp("deleted_at");
            if (deletedTs != null) {
                comment.setDeletedAt(deletedTs.toLocalDateTime());
            }
            
            Timestamp createdTs = rs.getTimestamp("created_at");
            if (createdTs != null) {
                comment.setCreatedAt(createdTs.toLocalDateTime());
            }
            
            Timestamp updatedTs = rs.getTimestamp("updated_at");
            if (updatedTs != null) {
                comment.setUpdatedAt(updatedTs.toLocalDateTime());
            }
            
            return comment;
        }
    };

    public List<TemplateCommentDTO> findByTemplateId(Long templateId) {
        String sql = "SELECT comment_id, template_id, user_id, parent_comment_id, content, like_count, " +
                "is_deleted, deleted_at, created_at, updated_at " +
                "FROM template_comments WHERE template_id = ? AND (parent_comment_id IS NULL OR parent_comment_id = 0) " +
                "AND is_deleted = FALSE ORDER BY created_at ASC";
        return jdbcTemplate.query(sql, commentRowMapper, templateId);
    }

    public List<TemplateCommentDTO> findRepliesByParentId(Long parentCommentId) {
        String sql = "SELECT comment_id, template_id, user_id, parent_comment_id, content, like_count, " +
                "is_deleted, deleted_at, created_at, updated_at " +
                "FROM template_comments WHERE parent_comment_id = ? AND is_deleted = FALSE ORDER BY created_at ASC";
        return jdbcTemplate.query(sql, commentRowMapper, parentCommentId);
    }

    public Optional<TemplateCommentDTO> findById(Long commentId) {
        String sql = "SELECT comment_id, template_id, user_id, parent_comment_id, content, like_count, " +
                "is_deleted, deleted_at, created_at, updated_at " +
                "FROM template_comments WHERE comment_id = ?";
        List<TemplateCommentDTO> result = jdbcTemplate.query(sql, commentRowMapper, commentId);
        return result.stream().findFirst();
    }

    public Long insert(TemplateCommentDTO comment) {
        String sql = "INSERT INTO template_comments " +
                "(template_id, user_id, parent_comment_id, content, like_count, is_deleted, created_at, updated_at) " +
                "VALUES (?, ?, ?, ?, 0, FALSE, NOW(), NOW())";
        
        jdbcTemplate.update(sql,
                comment.getTemplateId(),
                comment.getUserId(),
                comment.getParentCommentId(),
                comment.getContent()
        );
        
        // 템플릿 댓글수 증가
        jdbcTemplate.update("UPDATE templates SET comment_count = comment_count + 1 WHERE template_id = ?", 
                comment.getTemplateId());
        
        String idSql = "SELECT LAST_INSERT_ID()";
        return jdbcTemplate.queryForObject(idSql, Long.class);
    }

    public int update(Long commentId, String content, Long userId) {
        String sql = "UPDATE template_comments SET content = ?, updated_at = NOW() " +
                "WHERE comment_id = ? AND user_id = ? AND is_deleted = FALSE";
        return jdbcTemplate.update(sql, content, commentId, userId);
    }

    public int delete(Long commentId, Long userId) {
        // Soft Delete
        String sql = "UPDATE template_comments SET is_deleted = TRUE, deleted_at = NOW() " +
                "WHERE comment_id = ? AND user_id = ?";
        int result = jdbcTemplate.update(sql, commentId, userId);
        
        if (result > 0) {
            // 템플릿 댓글수 감소
            jdbcTemplate.update(
                    "UPDATE templates SET comment_count = GREATEST(comment_count - 1, 0) " +
                    "WHERE template_id = (SELECT template_id FROM template_comments WHERE comment_id = ?)",
                    commentId
            );
        }
        
        return result;
    }

    // 관리자용 삭제 (강제 삭제)
    public int adminDelete(Long commentId) {
        String sql = "UPDATE template_comments SET is_deleted = TRUE, deleted_at = NOW() WHERE comment_id = ?";
        int result = jdbcTemplate.update(sql, commentId);
        
        if (result > 0) {
            jdbcTemplate.update(
                    "UPDATE templates SET comment_count = GREATEST(comment_count - 1, 0) " +
                    "WHERE template_id = (SELECT template_id FROM template_comments WHERE comment_id = ?)",
                    commentId
            );
        }
        
        return result;
    }

    public int countByTemplateId(Long templateId) {
        String sql = "SELECT COUNT(*) FROM template_comments WHERE template_id = ? AND is_deleted = FALSE";
        Integer count = jdbcTemplate.queryForObject(sql, Integer.class, templateId);
        return count != null ? count : 0;
    }
}

