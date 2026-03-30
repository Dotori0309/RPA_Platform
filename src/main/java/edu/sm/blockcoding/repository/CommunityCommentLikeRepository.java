package edu.sm.blockcoding.repository;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class CommunityCommentLikeRepository {

    private final JdbcTemplate jdbcTemplate;

    public CommunityCommentLikeRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public boolean exists(Long commentId, Long userId) {
        String sql = "SELECT COUNT(*) FROM community_comment_likes WHERE comment_id = ? AND user_id = ?";
        Integer count = jdbcTemplate.queryForObject(sql, Integer.class, commentId, userId);
        return count != null && count > 0;
    }

    public int insert(Long commentId, Long userId) {
        String sql = "INSERT INTO community_comment_likes (comment_id, user_id, created_at) VALUES (?, ?, NOW())";
        return jdbcTemplate.update(sql, commentId, userId);
    }

    public int delete(Long commentId, Long userId) {
        String sql = "DELETE FROM community_comment_likes WHERE comment_id = ? AND user_id = ?";
        return jdbcTemplate.update(sql, commentId, userId);
    }
}

