package edu.sm.blockcoding.repository;

import edu.sm.blockcoding.dto.CategoryDTO;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.List;
import java.util.Optional;

@Repository
public class CategoryRepository {

    private final JdbcTemplate jdbcTemplate;

    public CategoryRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    private final RowMapper<CategoryDTO> categoryRowMapper = new RowMapper<CategoryDTO>() {
        @Override
        public CategoryDTO mapRow(ResultSet rs, int rowNum) throws SQLException {
            CategoryDTO category = new CategoryDTO();
            category.setCategoryId(rs.getLong("category_id"));
            category.setName(rs.getString("name"));
            category.setSlug(rs.getString("slug"));
            category.setDescription(rs.getString("description"));
            category.setIcon(rs.getString("icon"));
            category.setDisplayOrder(rs.getInt("display_order"));
            
            Timestamp ts = rs.getTimestamp("created_at");
            if (ts != null) {
                category.setCreatedAt(ts.toLocalDateTime());
            }
            
            return category;
        }
    };

    public List<CategoryDTO> findAll() {
        String sql = "SELECT category_id, name, slug, description, icon, display_order, created_at " +
                "FROM categories ORDER BY display_order ASC, name ASC";
        return jdbcTemplate.query(sql, categoryRowMapper);
    }

    public Optional<CategoryDTO> findById(Long categoryId) {
        String sql = "SELECT category_id, name, slug, description, icon, display_order, created_at " +
                "FROM categories WHERE category_id = ?";
        List<CategoryDTO> result = jdbcTemplate.query(sql, categoryRowMapper, categoryId);
        return result.stream().findFirst();
    }

    public Optional<CategoryDTO> findBySlug(String slug) {
        String sql = "SELECT category_id, name, slug, description, icon, display_order, created_at " +
                "FROM categories WHERE slug = ?";
        List<CategoryDTO> result = jdbcTemplate.query(sql, categoryRowMapper, slug);
        return result.stream().findFirst();
    }

    public JdbcTemplate getJdbcTemplate() {
        return jdbcTemplate;
    }
    
    /**
     * 여러 카테고리 ID로 일괄 조회 (N+1 쿼리 방지)
     */
    public List<CategoryDTO> findByIds(List<Long> categoryIds) {
        if (categoryIds == null || categoryIds.isEmpty()) {
            return new java.util.ArrayList<>();
        }
        
        String placeholders = categoryIds.stream().map(id -> "?").collect(java.util.stream.Collectors.joining(","));
        String sql = "SELECT category_id, name, slug, description, icon, display_order, created_at " +
                "FROM categories WHERE category_id IN (" + placeholders + ")";
        
        return jdbcTemplate.query(sql, categoryRowMapper, categoryIds.toArray());
    }
}

