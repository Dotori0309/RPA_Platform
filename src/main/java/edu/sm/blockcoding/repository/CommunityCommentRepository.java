package edu.sm.blockcoding.repository;

import edu.sm.blockcoding.dto.CommunityCommentDTO;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.List;
import java.util.Optional;

@Repository
public class CommunityCommentRepository {

    private final JdbcTemplate jdbcTemplate;

    public CommunityCommentRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    private final RowMapper<CommunityCommentDTO> commentRowMapper = new RowMapper<CommunityCommentDTO>() {
        @Override
        public CommunityCommentDTO mapRow(ResultSet rs, int rowNum) throws SQLException {
            CommunityCommentDTO comment = new CommunityCommentDTO();
            comment.setCommentId(rs.getLong("comment_id"));
            comment.setPostId(rs.getLong("post_id"));
            comment.setUserId(rs.getLong("user_id"));
            Long parentCommentId = rs.getLong("parent_comment_id");
            if (!rs.wasNull()) {
                comment.setParentCommentId(parentCommentId);
            }
            comment.setContent(rs.getString("content"));
            comment.setLikeCount(rs.getInt("like_count"));
            comment.setIsActive(rs.getBoolean("is_active"));
            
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

    public List<CommunityCommentDTO> findByPostId(Long postId) {
        String sql = "SELECT comment_id, post_id, user_id, parent_comment_id, content, " +
                "like_count, is_active, deleted_at, created_at, updated_at " +
                "FROM community_post_comments " +
                "WHERE post_id = ? AND deleted_at IS NULL AND is_active = TRUE " +
                "ORDER BY created_at ASC";
        return jdbcTemplate.query(sql, commentRowMapper, postId);
    }

    public Optional<CommunityCommentDTO> findById(Long commentId) {
        String sql = "SELECT comment_id, post_id, user_id, parent_comment_id, content, " +
                "like_count, is_active, deleted_at, created_at, updated_at " +
                "FROM community_post_comments WHERE comment_id = ? AND deleted_at IS NULL";
        List<CommunityCommentDTO> result = jdbcTemplate.query(sql, commentRowMapper, commentId);
        return result.stream().findFirst();
    }

    public Long insert(CommunityCommentDTO comment) {
        String sql = "INSERT INTO community_post_comments (post_id, user_id, parent_comment_id, content, created_at) " +
                "VALUES (?, ?, ?, ?, NOW())";
        
        jdbcTemplate.update(sql,
                comment.getPostId(),
                comment.getUserId(),
                comment.getParentCommentId(),
                comment.getContent());
        
        String selectSql = "SELECT LAST_INSERT_ID()";
        return jdbcTemplate.queryForObject(selectSql, Long.class);
    }

    public int update(CommunityCommentDTO comment) {
        String sql = "UPDATE community_post_comments SET content = ?, updated_at = NOW() " +
                "WHERE comment_id = ? AND user_id = ?";
        return jdbcTemplate.update(sql,
                comment.getContent(),
                comment.getCommentId(),
                comment.getUserId());
    }

    public int delete(Long commentId, Long userId) {
        String sql = "UPDATE community_post_comments SET deleted_at = NOW() WHERE comment_id = ? AND user_id = ?";
        return jdbcTemplate.update(sql, commentId, userId);
    }

    public int updateLikeCount(Long commentId, int delta) {
        String sql = "UPDATE community_post_comments SET like_count = like_count + ? WHERE comment_id = ?";
        return jdbcTemplate.update(sql, delta, commentId);
    }
}

