package edu.sm.blockcoding.repository;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class TemplateBookmarkRepository {

    private final JdbcTemplate jdbcTemplate;

    public TemplateBookmarkRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public boolean exists(Long templateId, Long userId) {
        String sql = "SELECT COUNT(*) FROM template_bookmarks WHERE template_id = ? AND user_id = ?";
        Integer count = jdbcTemplate.queryForObject(sql, Integer.class, templateId, userId);
        return count != null && count > 0;
    }

    public int insert(Long templateId, Long userId) {
        String sql = "INSERT INTO template_bookmarks (template_id, user_id, created_at) VALUES (?, ?, NOW()) " +
                "ON DUPLICATE KEY UPDATE created_at = created_at";
        int result = jdbcTemplate.update(sql, templateId, userId);
        
        if (result > 0) {
            // 템플릿 북마크수 증가
            jdbcTemplate.update("UPDATE templates SET bookmark_count = bookmark_count + 1 WHERE template_id = ?", templateId);
        }
        
        return result;
    }

    public int delete(Long templateId, Long userId) {
        String sql = "DELETE FROM template_bookmarks WHERE template_id = ? AND user_id = ?";
        int result = jdbcTemplate.update(sql, templateId, userId);
        
        if (result > 0) {
            // 템플릿 북마크수 감소
            jdbcTemplate.update("UPDATE templates SET bookmark_count = GREATEST(bookmark_count - 1, 0) WHERE template_id = ?", templateId);
        }
        
        return result;
    }

    public List<Long> findTemplateIdsByUserId(Long userId) {
        String sql = "SELECT template_id FROM template_bookmarks WHERE user_id = ? ORDER BY created_at DESC";
        return jdbcTemplate.queryForList(sql, Long.class, userId);
    }
    
    /**
     * 여러 템플릿 ID에 대한 북마크 여부 일괄 조회 (N+1 쿼리 방지)
     */
    public java.util.Map<Long, Boolean> existsBatch(List<Long> templateIds, Long userId) {
        if (templateIds == null || templateIds.isEmpty() || userId == null) {
            return new java.util.HashMap<>();
        }
        
        String placeholders = templateIds.stream().map(id -> "?").collect(java.util.stream.Collectors.joining(","));
        String sql = "SELECT template_id FROM template_bookmarks WHERE template_id IN (" + placeholders + ") AND user_id = ?";
        
        List<Object> params = new java.util.ArrayList<>(templateIds);
        params.add(userId);
        
        List<Long> bookmarkedTemplateIds = jdbcTemplate.queryForList(sql, Long.class, params.toArray());
        
        java.util.Map<Long, Boolean> result = new java.util.HashMap<>();
        for (Long templateId : templateIds) {
            result.put(templateId, bookmarkedTemplateIds.contains(templateId));
        }
        
        return result;
    }
}

