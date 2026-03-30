package edu.sm.blockcoding.repository;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class CommunityPostLikeRepository {

    private final JdbcTemplate jdbcTemplate;

    public CommunityPostLikeRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public boolean exists(Long postId, Long userId) {
        String sql = "SELECT COUNT(*) FROM community_post_likes WHERE post_id = ? AND user_id = ?";
        Integer count = jdbcTemplate.queryForObject(sql, Integer.class, postId, userId);
        return count != null && count > 0;
    }

    public int insert(Long postId, Long userId) {
        String sql = "INSERT INTO community_post_likes (post_id, user_id, created_at) VALUES (?, ?, NOW())";
        return jdbcTemplate.update(sql, postId, userId);
    }

    public int delete(Long postId, Long userId) {
        String sql = "DELETE FROM community_post_likes WHERE post_id = ? AND user_id = ?";
        return jdbcTemplate.update(sql, postId, userId);
    }
}

