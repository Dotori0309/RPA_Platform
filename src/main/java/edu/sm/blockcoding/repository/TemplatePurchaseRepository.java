package edu.sm.blockcoding.repository;

import edu.sm.blockcoding.dto.TemplatePurchaseDTO;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.List;
import java.util.Optional;

@Repository
public class TemplatePurchaseRepository {

    private final JdbcTemplate jdbcTemplate;

    public TemplatePurchaseRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    private final RowMapper<TemplatePurchaseDTO> purchaseRowMapper = new RowMapper<TemplatePurchaseDTO>() {
        @Override
        public TemplatePurchaseDTO mapRow(ResultSet rs, int rowNum) throws SQLException {
            TemplatePurchaseDTO purchase = new TemplatePurchaseDTO();
            purchase.setPurchaseId(rs.getLong("purchase_id"));
            purchase.setTemplateId(rs.getLong("template_id"));
            purchase.setBuyerId(rs.getLong("buyer_id"));
            purchase.setSellerId(rs.getLong("seller_id"));
            purchase.setPrice(rs.getBigDecimal("price"));
            purchase.setPaymentMethod(rs.getString("payment_method"));
            purchase.setPaymentStatus(rs.getString("payment_status"));
            
            Timestamp purchasedTs = rs.getTimestamp("purchased_at");
            if (purchasedTs != null) {
                purchase.setPurchasedAt(purchasedTs.toLocalDateTime());
            }
            
            Timestamp downloadedTs = rs.getTimestamp("downloaded_at");
            if (downloadedTs != null) {
                purchase.setDownloadedAt(downloadedTs.toLocalDateTime());
            }
            
            purchase.setDownloadCount(rs.getInt("download_count"));
            
            return purchase;
        }
    };

    public boolean exists(Long templateId, Long buyerId) {
        String sql = "SELECT COUNT(*) FROM template_purchases WHERE template_id = ? AND buyer_id = ? AND payment_status = 'COMPLETED'";
        Integer count = jdbcTemplate.queryForObject(sql, Integer.class, templateId, buyerId);
        return count != null && count > 0;
    }

    public Optional<TemplatePurchaseDTO> findByTemplateIdAndBuyerId(Long templateId, Long buyerId) {
        String sql = "SELECT purchase_id, template_id, buyer_id, seller_id, price, payment_method, payment_status, " +
                "purchased_at, downloaded_at, download_count " +
                "FROM template_purchases WHERE template_id = ? AND buyer_id = ? AND payment_status = 'COMPLETED' " +
                "ORDER BY purchased_at DESC LIMIT 1";
        List<TemplatePurchaseDTO> result = jdbcTemplate.query(sql, purchaseRowMapper, templateId, buyerId);
        return result.stream().findFirst();
    }

    public List<TemplatePurchaseDTO> findByBuyerId(Long buyerId) {
        String sql = "SELECT purchase_id, template_id, buyer_id, seller_id, price, payment_method, payment_status, " +
                "purchased_at, downloaded_at, download_count " +
                "FROM template_purchases WHERE buyer_id = ? ORDER BY purchased_at DESC";
        return jdbcTemplate.query(sql, purchaseRowMapper, buyerId);
    }

    public List<TemplatePurchaseDTO> findBySellerId(Long sellerId) {
        String sql = "SELECT purchase_id, template_id, buyer_id, seller_id, price, payment_method, payment_status, " +
                "purchased_at, downloaded_at, download_count " +
                "FROM template_purchases WHERE seller_id = ? ORDER BY purchased_at DESC";
        return jdbcTemplate.query(sql, purchaseRowMapper, sellerId);
    }

    public Long insert(TemplatePurchaseDTO purchase) {
        String sql = "INSERT INTO template_purchases " +
                "(template_id, buyer_id, seller_id, price, payment_method, payment_status, purchased_at, download_count) " +
                "VALUES (?, ?, ?, ?, ?, ?, NOW(), 0)";
        
        jdbcTemplate.update(sql,
                purchase.getTemplateId(),
                purchase.getBuyerId(),
                purchase.getSellerId(),
                purchase.getPrice(),
                purchase.getPaymentMethod(),
                purchase.getPaymentStatus()
        );
        
        // 판매자 총 판매액 증가
        jdbcTemplate.update("UPDATE app_user SET total_sales = total_sales + ? WHERE user_id = ?", 
                purchase.getPrice(), purchase.getSellerId());
        
        String idSql = "SELECT LAST_INSERT_ID()";
        return jdbcTemplate.queryForObject(idSql, Long.class);
    }

    public int updateDownloadCount(Long purchaseId) {
        String sql = "UPDATE template_purchases SET download_count = download_count + 1, downloaded_at = NOW() WHERE purchase_id = ?";
        return jdbcTemplate.update(sql, purchaseId);
    }

    public int countByTemplateId(Long templateId) {
        String sql = "SELECT COUNT(*) FROM template_purchases WHERE template_id = ? AND payment_status = 'COMPLETED'";
        Integer count = jdbcTemplate.queryForObject(sql, Integer.class, templateId);
        return count != null ? count : 0;
    }
    
    /**
     * 여러 템플릿 ID에 대한 구매 여부 일괄 조회 (N+1 쿼리 방지)
     */
    public java.util.Map<Long, Boolean> existsBatch(List<Long> templateIds, Long buyerId) {
        if (templateIds == null || templateIds.isEmpty() || buyerId == null) {
            return new java.util.HashMap<>();
        }
        
        String placeholders = templateIds.stream().map(id -> "?").collect(java.util.stream.Collectors.joining(","));
        String sql = "SELECT template_id FROM template_purchases WHERE template_id IN (" + placeholders + ") AND buyer_id = ? AND payment_status = 'COMPLETED'";
        
        List<Object> params = new java.util.ArrayList<>(templateIds);
        params.add(buyerId);
        
        List<Long> purchasedTemplateIds = jdbcTemplate.queryForList(sql, Long.class, params.toArray());
        
        java.util.Map<Long, Boolean> result = new java.util.HashMap<>();
        for (Long templateId : templateIds) {
            result.put(templateId, purchasedTemplateIds.contains(templateId));
        }
        
        return result;
    }
}

