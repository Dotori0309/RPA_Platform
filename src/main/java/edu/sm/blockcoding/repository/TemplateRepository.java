package edu.sm.blockcoding.repository;

import edu.sm.blockcoding.dto.TemplateDTO;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.List;
import java.util.Optional;

@Repository
public class TemplateRepository {

    private final JdbcTemplate jdbcTemplate;

    public TemplateRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    private final RowMapper<TemplateDTO> templateRowMapper = new RowMapper<TemplateDTO>() {
        @Override
        public TemplateDTO mapRow(ResultSet rs, int rowNum) throws SQLException {
            TemplateDTO template = new TemplateDTO();
            template.setTemplateId(rs.getLong("template_id"));
            template.setUserId(rs.getLong("user_id"));
            Long categoryId = rs.getLong("category_id");
            if (!rs.wasNull()) {
                template.setCategoryId(categoryId);
            }
            template.setTitle(rs.getString("title"));
            template.setDescription(rs.getString("description"));
            template.setPrice(rs.getBigDecimal("price"));
            template.setStatus(rs.getString("status"));
            template.setThumbnailUrl(rs.getString("thumbnail_url"));
            template.setPreviewImageUrl(rs.getString("preview_image_url"));
            template.setViewCount(rs.getInt("view_count"));
            template.setDownloadCount(rs.getInt("download_count"));
            template.setLikeCount(rs.getInt("like_count"));
            template.setBookmarkCount(rs.getInt("bookmark_count"));
            template.setCommentCount(rs.getInt("comment_count"));
            template.setRatingAverage(rs.getBigDecimal("rating_average"));
            template.setRatingCount(rs.getInt("rating_count"));
            template.setIsActive(rs.getBoolean("is_active"));
            // blocks_data 컬럼이 있을 경우에만 읽기 (NULL 허용)
            // ResultSet의 메타데이터를 확인하여 컬럼 존재 여부 체크
            try {
                java.sql.ResultSetMetaData metaData = rs.getMetaData();
                int columnCount = metaData.getColumnCount();
                boolean hasBlocksData = false;
                for (int i = 1; i <= columnCount; i++) {
                    if ("blocks_data".equalsIgnoreCase(metaData.getColumnName(i))) {
                        hasBlocksData = true;
                        break;
                    }
                }
                if (hasBlocksData) {
                    template.setBlocksData(rs.getString("blocks_data"));
                } else {
                    template.setBlocksData(null);
                }
            } catch (SQLException e) {
                // 컬럼이 없으면 null로 설정
                template.setBlocksData(null);
            }
            
            Timestamp deletedTs = rs.getTimestamp("deleted_at");
            if (deletedTs != null) {
                template.setDeletedAt(deletedTs.toLocalDateTime());
            }
            
            Timestamp createdTs = rs.getTimestamp("created_at");
            if (createdTs != null) {
                template.setCreatedAt(createdTs.toLocalDateTime());
            }
            
            Timestamp updatedTs = rs.getTimestamp("updated_at");
            if (updatedTs != null) {
                template.setUpdatedAt(updatedTs.toLocalDateTime());
            }
            
            return template;
        }
    };

    public List<TemplateDTO> findAll(String category, String searchQuery, String sortBy, int page, int size) {
        StringBuilder sql = new StringBuilder(
                "SELECT template_id, user_id, category_id, title, description, price, status, " +
                "thumbnail_url, preview_image_url, view_count, download_count, like_count, " +
                "bookmark_count, comment_count, rating_average, rating_count, is_active, " +
                "deleted_at, created_at, updated_at " +
                "FROM templates WHERE deleted_at IS NULL AND is_active = TRUE AND status != '임시저장' "
        );
        
        List<Object> params = new java.util.ArrayList<>();
        
        if (category != null && !category.isEmpty() && !"전체".equals(category) && !"all".equals(category)) {
            sql.append("AND category_id = (SELECT category_id FROM categories WHERE name = ?) ");
            params.add(category);
        }
        
        if (searchQuery != null && !searchQuery.trim().isEmpty()) {
            sql.append("AND (title LIKE ? OR description LIKE ?) ");
            String search = "%" + searchQuery.trim() + "%";
            params.add(search);
            params.add(search);
        }
        
        // 정렬
        switch (sortBy) {
            case "popular":
                sql.append("ORDER BY download_count DESC, view_count DESC ");
                break;
            case "price":
                sql.append("ORDER BY price ASC ");
                break;
            case "latest":
            default:
                sql.append("ORDER BY created_at DESC ");
                break;
        }
        
        sql.append("LIMIT ? OFFSET ?");
        params.add(size);
        params.add(page * size);
        
        return jdbcTemplate.query(sql.toString(), templateRowMapper, params.toArray());
    }
    
    /**
     * 템플릿 총 개수 조회 (페이징용)
     */
    public long countAll(String category, String searchQuery) {
        StringBuilder sql = new StringBuilder(
                "SELECT COUNT(*) FROM templates WHERE deleted_at IS NULL AND is_active = TRUE AND status != '임시저장' "
        );
        
        List<Object> params = new java.util.ArrayList<>();
        
        if (category != null && !category.isEmpty() && !"전체".equals(category) && !"all".equals(category)) {
            sql.append("AND category_id = (SELECT category_id FROM categories WHERE name = ?) ");
            params.add(category);
        }
        
        if (searchQuery != null && !searchQuery.trim().isEmpty()) {
            sql.append("AND (title LIKE ? OR description LIKE ?) ");
            String search = "%" + searchQuery.trim() + "%";
            params.add(search);
            params.add(search);
        }
        
        Long count = jdbcTemplate.queryForObject(sql.toString(), Long.class, params.toArray());
        return count != null ? count : 0L;
    }

    public Optional<TemplateDTO> findById(Long templateId) {
        // 게시 페이지에서 템플릿을 수정할 때는 deleted_at 조건 없이 조회 (임시저장 템플릿도 포함)
        String sql = "SELECT template_id, user_id, category_id, title, description, price, status, " +
                "thumbnail_url, preview_image_url, view_count, download_count, like_count, " +
                "bookmark_count, comment_count, rating_average, rating_count, is_active, " +
                "blocks_data, deleted_at, created_at, updated_at " +
                "FROM templates WHERE template_id = ?";
        List<TemplateDTO> result = jdbcTemplate.query(sql, templateRowMapper, templateId);
        return result.stream().findFirst();
    }
    
    // 공개 템플릿 조회용 (deleted_at IS NULL 조건 포함)
    public Optional<TemplateDTO> findByIdForPublic(Long templateId) {
        String sql = "SELECT template_id, user_id, category_id, title, description, price, status, " +
                "thumbnail_url, preview_image_url, view_count, download_count, like_count, " +
                "bookmark_count, comment_count, rating_average, rating_count, is_active, " +
                "blocks_data, deleted_at, created_at, updated_at " +
                "FROM templates WHERE template_id = ? AND deleted_at IS NULL";
        List<TemplateDTO> result = jdbcTemplate.query(sql, templateRowMapper, templateId);
        return result.stream().findFirst();
    }

    public List<TemplateDTO> findByUserId(Long userId) {
        // 내 템플릿 조회 시에는 삭제된 템플릿도 포함하여 조회
        String sql = "SELECT template_id, user_id, category_id, title, description, price, status, " +
                "thumbnail_url, preview_image_url, view_count, download_count, like_count, " +
                "bookmark_count, comment_count, rating_average, rating_count, is_active, " +
                "blocks_data, deleted_at, created_at, updated_at " +
                "FROM templates WHERE user_id = ? " +
                "ORDER BY created_at DESC";
        return jdbcTemplate.query(sql, templateRowMapper, userId);
    }

    public Long insert(TemplateDTO template) {
        String sql = "INSERT INTO templates " +
                "(user_id, category_id, title, description, price, status, thumbnail_url, preview_image_url, blocks_data, created_at, updated_at) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, NOW(), NOW())";
        
        jdbcTemplate.update(sql,
                template.getUserId(),
                template.getCategoryId(),
                template.getTitle(),
                template.getDescription(),
                template.getPrice(),
                template.getStatus(),
                template.getThumbnailUrl(),
                template.getPreviewImageUrl(),
                template.getBlocksData()
        );
        
        // 생성된 ID 가져오기
        String idSql = "SELECT LAST_INSERT_ID()";
        Long templateId = jdbcTemplate.queryForObject(idSql, Long.class);
        
        // 제작자 템플릿 수 증가
        jdbcTemplate.update("UPDATE app_user SET template_count = template_count + 1 WHERE user_id = ?", 
                template.getUserId());
        
        return templateId;
    }

    public int update(TemplateDTO template) {
        // status가 "임시저장"이 아니면 is_active = TRUE, 아니면 FALSE
        boolean isActive = template.getStatus() != null && !template.getStatus().equals("임시저장");
        
        String sql = "UPDATE templates SET " +
                "category_id = ?, title = ?, description = ?, price = ?, status = ?, " +
                "thumbnail_url = ?, preview_image_url = ?, blocks_data = ?, is_active = ?, updated_at = NOW() " +
                "WHERE template_id = ? AND user_id = ?";
        
        return jdbcTemplate.update(sql,
                template.getCategoryId(),
                template.getTitle(),
                template.getDescription(),
                template.getPrice(),
                template.getStatus(),
                template.getThumbnailUrl(),
                template.getPreviewImageUrl(),
                template.getBlocksData(),
                isActive,
                template.getTemplateId(),
                template.getUserId()
        );
    }

    public int delete(Long templateId, Long userId) {
        // Soft Delete
        String sql = "UPDATE templates SET deleted_at = NOW(), is_active = FALSE " +
                "WHERE template_id = ? AND user_id = ?";
        int result = jdbcTemplate.update(sql, templateId, userId);
        
        if (result > 0) {
            // 제작자 템플릿 수 감소
            jdbcTemplate.update("UPDATE app_user SET template_count = template_count - 1 WHERE user_id = ?", userId);
        }
        
        return result;
    }

    public int incrementViewCount(Long templateId) {
        String sql = "UPDATE templates SET view_count = view_count + 1 WHERE template_id = ?";
        return jdbcTemplate.update(sql, templateId);
    }

    public int incrementDownloadCount(Long templateId) {
        String sql = "UPDATE templates SET download_count = download_count + 1 WHERE template_id = ?";
        return jdbcTemplate.update(sql, templateId);
    }

    // 관리자용 삭제 (강제 삭제)
    public int adminDelete(Long templateId) {
        String sql = "UPDATE templates SET deleted_at = NOW(), is_active = FALSE WHERE template_id = ?";
        return jdbcTemplate.update(sql, templateId);
    }
}

