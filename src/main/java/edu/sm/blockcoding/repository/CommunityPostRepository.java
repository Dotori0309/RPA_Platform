package edu.sm.blockcoding.repository;

import edu.sm.blockcoding.dto.CommunityPostDTO;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.List;
import java.util.Optional;

@Repository
public class CommunityPostRepository {

    private final JdbcTemplate jdbcTemplate;

    public CommunityPostRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    private final RowMapper<CommunityPostDTO> postRowMapper = new RowMapper<CommunityPostDTO>() {
        @Override
        public CommunityPostDTO mapRow(ResultSet rs, int rowNum) throws SQLException {
            CommunityPostDTO post = new CommunityPostDTO();
            post.setPostId(rs.getLong("post_id"));
            post.setUserId(rs.getLong("user_id"));
            post.setTitle(rs.getString("title"));
            post.setContent(rs.getString("content"));
            post.setImageUrl(rs.getString("image_url"));
            post.setViewCount(rs.getInt("view_count"));
            post.setLikeCount(rs.getInt("like_count"));
            post.setCommentCount(rs.getInt("comment_count"));
            post.setIsActive(rs.getBoolean("is_active"));
            
            Timestamp deletedTs = rs.getTimestamp("deleted_at");
            if (deletedTs != null) {
                post.setDeletedAt(deletedTs.toLocalDateTime());
            }
            
            Timestamp createdTs = rs.getTimestamp("created_at");
            if (createdTs != null) {
                post.setCreatedAt(createdTs.toLocalDateTime());
            }
            
            Timestamp updatedTs = rs.getTimestamp("updated_at");
            if (updatedTs != null) {
                post.setUpdatedAt(updatedTs.toLocalDateTime());
            }
            
            return post;
        }
    };

    public List<CommunityPostDTO> findAll(String searchQuery, String sortBy, int page, int size) {
        StringBuilder sql = new StringBuilder(
                "SELECT post_id, user_id, title, content, image_url, view_count, " +
                "like_count, comment_count, is_active, deleted_at, created_at, updated_at " +
                "FROM community_posts WHERE deleted_at IS NULL AND is_active = TRUE "
        );
        
        List<Object> params = new java.util.ArrayList<>();
        
        // 검색 조건
        if (searchQuery != null && !searchQuery.trim().isEmpty()) {
            sql.append("AND (title LIKE ? OR content LIKE ?) ");
            String searchPattern = "%" + searchQuery + "%";
            params.add(searchPattern);
            params.add(searchPattern);
        }
        
        // 정렬
        switch (sortBy) {
            case "popular":
                sql.append("ORDER BY like_count DESC, view_count DESC ");
                break;
            case "latest":
            default:
                sql.append("ORDER BY created_at DESC ");
                break;
        }
        
        sql.append("LIMIT ? OFFSET ?");
        params.add(size);
        params.add(page * size);
        
        return jdbcTemplate.query(sql.toString(), postRowMapper, params.toArray());
    }

    public Optional<CommunityPostDTO> findById(Long postId) {
        String sql = "SELECT post_id, user_id, title, content, image_url, view_count, " +
                "like_count, comment_count, is_active, deleted_at, created_at, updated_at " +
                "FROM community_posts WHERE post_id = ? AND deleted_at IS NULL";
        List<CommunityPostDTO> result = jdbcTemplate.query(sql, postRowMapper, postId);
        return result.stream().findFirst();
    }

    public List<CommunityPostDTO> findByUserId(Long userId) {
        String sql = "SELECT post_id, user_id, title, content, image_url, view_count, " +
                "like_count, comment_count, is_active, deleted_at, created_at, updated_at " +
                "FROM community_posts WHERE user_id = ? AND deleted_at IS NULL AND is_active = TRUE " +
                "ORDER BY created_at DESC";
        return jdbcTemplate.query(sql, postRowMapper, userId);
    }

    public Long insert(CommunityPostDTO post) {
        String sql = "INSERT INTO community_posts (user_id, title, content, image_url, created_at) " +
                "VALUES (?, ?, ?, ?, NOW())";
        
        jdbcTemplate.update(sql,
                post.getUserId(),
                post.getTitle(),
                post.getContent(),
                post.getImageUrl());
        
        // 생성된 ID 조회
        String selectSql = "SELECT LAST_INSERT_ID()";
        return jdbcTemplate.queryForObject(selectSql, Long.class);
    }

    public int update(CommunityPostDTO post) {
        String sql = "UPDATE community_posts SET title = ?, content = ?, image_url = ?, updated_at = NOW() " +
                "WHERE post_id = ? AND user_id = ?";
        return jdbcTemplate.update(sql,
                post.getTitle(),
                post.getContent(),
                post.getImageUrl(),
                post.getPostId(),
                post.getUserId());
    }

    public int delete(Long postId, Long userId) {
        String sql = "UPDATE community_posts SET deleted_at = NOW() WHERE post_id = ? AND user_id = ?";
        return jdbcTemplate.update(sql, postId, userId);
    }

    public int incrementViewCount(Long postId) {
        String sql = "UPDATE community_posts SET view_count = view_count + 1 WHERE post_id = ?";
        return jdbcTemplate.update(sql, postId);
    }

    public int updateLikeCount(Long postId, int delta) {
        String sql = "UPDATE community_posts SET like_count = like_count + ? WHERE post_id = ?";
        return jdbcTemplate.update(sql, delta, postId);
    }

    public int updateCommentCount(Long postId, int delta) {
        String sql = "UPDATE community_posts SET comment_count = comment_count + ? WHERE post_id = ?";
        return jdbcTemplate.update(sql, delta, postId);
    }
}

