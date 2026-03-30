package edu.sm.blockcoding.repository;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class TemplateCommentLikeRepository {

    private final JdbcTemplate jdbcTemplate;

    public TemplateCommentLikeRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public boolean exists(Long commentId, Long userId) {
        String sql = "SELECT COUNT(*) FROM template_comment_likes WHERE comment_id = ? AND user_id = ?";
        Integer count = jdbcTemplate.queryForObject(sql, Integer.class, commentId, userId);
        return count != null && count > 0;
    }

    public int insert(Long commentId, Long userId) {
        String sql = "INSERT INTO template_comment_likes (comment_id, user_id, created_at) VALUES (?, ?, NOW()) " +
                "ON DUPLICATE KEY UPDATE created_at = created_at";
        int result = jdbcTemplate.update(sql, commentId, userId);
        
        if (result > 0) {
            // 댓글 좋아요수 증가
            jdbcTemplate.update("UPDATE template_comments SET like_count = like_count + 1 WHERE comment_id = ?", commentId);
        }
        
        return result;
    }

    public int delete(Long commentId, Long userId) {
        String sql = "DELETE FROM template_comment_likes WHERE comment_id = ? AND user_id = ?";
        int result = jdbcTemplate.update(sql, commentId, userId);
        
        if (result > 0) {
            // 댓글 좋아요수 감소
            jdbcTemplate.update("UPDATE template_comments SET like_count = GREATEST(like_count - 1, 0) WHERE comment_id = ?", commentId);
        }
        
        return result;
    }
}

