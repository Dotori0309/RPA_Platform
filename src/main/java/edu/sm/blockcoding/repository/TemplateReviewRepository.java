package edu.sm.blockcoding.repository;

import edu.sm.blockcoding.dto.TemplateReviewDTO;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Repository
public class TemplateReviewRepository {

    private final JdbcTemplate jdbcTemplate;

    public TemplateReviewRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    private final RowMapper<TemplateReviewDTO> reviewRowMapper = new RowMapper<TemplateReviewDTO>() {
        @Override
        public TemplateReviewDTO mapRow(ResultSet rs, int rowNum) throws SQLException {
            TemplateReviewDTO review = new TemplateReviewDTO();
            review.setReviewId(rs.getLong("review_id"));
            review.setTemplateId(rs.getLong("template_id"));
            review.setUserId(rs.getLong("user_id"));
            
            Long purchaseId = rs.getLong("purchase_id");
            if (!rs.wasNull()) {
                review.setPurchaseId(purchaseId);
            }
            
            review.setRating(rs.getInt("rating"));
            review.setContent(rs.getString("content"));
            review.setIsVerifiedPurchase(rs.getBoolean("is_verified_purchase"));
            review.setHelpfulCount(rs.getInt("helpful_count"));
            
            Timestamp createdTs = rs.getTimestamp("created_at");
            if (createdTs != null) {
                review.setCreatedAt(createdTs.toLocalDateTime());
            }
            
            Timestamp updatedTs = rs.getTimestamp("updated_at");
            if (updatedTs != null) {
                review.setUpdatedAt(updatedTs.toLocalDateTime());
            }
            
            return review;
        }
    };

    public List<TemplateReviewDTO> findByTemplateId(Long templateId) {
        String sql = "SELECT review_id, template_id, user_id, purchase_id, rating, content, " +
                "is_verified_purchase, helpful_count, created_at, updated_at " +
                "FROM template_reviews WHERE template_id = ? ORDER BY created_at DESC";
        return jdbcTemplate.query(sql, reviewRowMapper, templateId);
    }

    public Optional<TemplateReviewDTO> findById(Long reviewId) {
        String sql = "SELECT review_id, template_id, user_id, purchase_id, rating, content, " +
                "is_verified_purchase, helpful_count, created_at, updated_at " +
                "FROM template_reviews WHERE review_id = ?";
        List<TemplateReviewDTO> result = jdbcTemplate.query(sql, reviewRowMapper, reviewId);
        return result.stream().findFirst();
    }

    public Optional<TemplateReviewDTO> findByTemplateIdAndUserId(Long templateId, Long userId) {
        String sql = "SELECT review_id, template_id, user_id, purchase_id, rating, content, " +
                "is_verified_purchase, helpful_count, created_at, updated_at " +
                "FROM template_reviews WHERE template_id = ? AND user_id = ?";
        List<TemplateReviewDTO> result = jdbcTemplate.query(sql, reviewRowMapper, templateId, userId);
        return result.stream().findFirst();
    }

    public Long insert(TemplateReviewDTO review) {
        String sql = "INSERT INTO template_reviews " +
                "(template_id, user_id, purchase_id, rating, content, is_verified_purchase, helpful_count, created_at, updated_at) " +
                "VALUES (?, ?, ?, ?, ?, ?, 0, NOW(), NOW())";
        
        jdbcTemplate.update(sql,
                review.getTemplateId(),
                review.getUserId(),
                review.getPurchaseId(),
                review.getRating(),
                review.getContent(),
                review.getIsVerifiedPurchase()
        );
        
        // 템플릿 평점 업데이트
        updateTemplateRating(review.getTemplateId());
        
        String idSql = "SELECT LAST_INSERT_ID()";
        return jdbcTemplate.queryForObject(idSql, Long.class);
    }

    public int update(Long reviewId, int rating, String content) {
        String sql = "UPDATE template_reviews SET rating = ?, content = ?, updated_at = NOW() WHERE review_id = ?";
        int result = jdbcTemplate.update(sql, rating, content, reviewId);
        
        if (result > 0) {
            // 템플릿 평점 업데이트
            String templateIdSql = "SELECT template_id FROM template_reviews WHERE review_id = ?";
            Long templateId = jdbcTemplate.queryForObject(templateIdSql, Long.class, reviewId);
            updateTemplateRating(templateId);
        }
        
        return result;
    }

    public int delete(Long reviewId) {
        String sql = "DELETE FROM template_reviews WHERE review_id = ?";
        String templateIdSql = "SELECT template_id FROM template_reviews WHERE review_id = ?";
        Long templateId = jdbcTemplate.queryForObject(templateIdSql, Long.class, reviewId);
        
        int result = jdbcTemplate.update(sql, reviewId);
        
        if (result > 0) {
            // 템플릿 평점 업데이트
            updateTemplateRating(templateId);
        }
        
        return result;
    }

    private void updateTemplateRating(Long templateId) {
        // 평균 평점 계산
        String avgSql = "SELECT AVG(rating) FROM template_reviews WHERE template_id = ?";
        Double avgRating = jdbcTemplate.queryForObject(avgSql, Double.class, templateId);
        
        // 평점 개수 계산
        String countSql = "SELECT COUNT(*) FROM template_reviews WHERE template_id = ?";
        Integer count = jdbcTemplate.queryForObject(countSql, Integer.class, templateId);
        
        // 템플릿 업데이트
        String updateSql = "UPDATE templates SET rating_average = ?, rating_count = ? WHERE template_id = ?";
        jdbcTemplate.update(updateSql, avgRating != null ? avgRating : 0, count != null ? count : 0, templateId);
    }
}

