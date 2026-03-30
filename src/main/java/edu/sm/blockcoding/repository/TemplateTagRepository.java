package edu.sm.blockcoding.repository;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class TemplateTagRepository {

    private final JdbcTemplate jdbcTemplate;

    public TemplateTagRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public List<String> findByTemplateId(Long templateId) {
        String sql = "SELECT tag_name FROM template_tags WHERE template_id = ? ORDER BY created_at ASC";
        return jdbcTemplate.queryForList(sql, String.class, templateId);
    }

    public int insert(Long templateId, String tagName) {
        String sql = "INSERT INTO template_tags (template_id, tag_name, created_at) VALUES (?, ?, NOW()) " +
                "ON DUPLICATE KEY UPDATE tag_name = tag_name";
        return jdbcTemplate.update(sql, templateId, tagName);
    }

    public int deleteByTemplateId(Long templateId) {
        String sql = "DELETE FROM template_tags WHERE template_id = ?";
        return jdbcTemplate.update(sql, templateId);
    }

    public int delete(Long templateId, String tagName) {
        String sql = "DELETE FROM template_tags WHERE template_id = ? AND tag_name = ?";
        return jdbcTemplate.update(sql, templateId, tagName);
    }
    
    /**
     * 여러 템플릿 ID로 일괄 조회 (N+1 쿼리 방지)
     */
    public java.util.Map<Long, List<String>> findByTemplateIds(List<Long> templateIds) {
        if (templateIds == null || templateIds.isEmpty()) {
            return new java.util.HashMap<>();
        }
        
        String placeholders = templateIds.stream().map(id -> "?").collect(java.util.stream.Collectors.joining(","));
        String sql = "SELECT template_id, tag_name FROM template_tags WHERE template_id IN (" + placeholders + ") ORDER BY template_id, created_at ASC";
        
        List<java.util.Map<String, Object>> rows = jdbcTemplate.queryForList(sql, templateIds.toArray());
        
        // 템플릿 ID별로 그룹화
        java.util.Map<Long, List<String>> result = new java.util.HashMap<>();
        for (java.util.Map<String, Object> row : rows) {
            Long templateId = ((Number) row.get("template_id")).longValue();
            String tagName = (String) row.get("tag_name");
            result.computeIfAbsent(templateId, k -> new java.util.ArrayList<>()).add(tagName);
        }
        
        // 템플릿 ID가 없는 경우 빈 리스트 추가
        for (Long templateId : templateIds) {
            result.putIfAbsent(templateId, new java.util.ArrayList<>());
        }
        
        return result;
    }
}

