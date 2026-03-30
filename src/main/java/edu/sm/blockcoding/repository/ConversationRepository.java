package edu.sm.blockcoding.repository;

import edu.sm.blockcoding.dto.ConversationDTO;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.List;
import java.util.Optional;

@Repository
public class ConversationRepository {

    private final JdbcTemplate jdbcTemplate;

    public ConversationRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    private final RowMapper<ConversationDTO> conversationRowMapper = new RowMapper<ConversationDTO>() {
        @Override
        public ConversationDTO mapRow(ResultSet rs, int rowNum) throws SQLException {
            ConversationDTO conversation = new ConversationDTO();
            conversation.setConversationId(rs.getLong("conversation_id"));
            Long templateId = rs.getLong("template_id");
            if (!rs.wasNull()) {
                conversation.setTemplateId(templateId);
            }
            conversation.setBuyerId(rs.getLong("buyer_id"));
            conversation.setSellerId(rs.getLong("seller_id"));
            
            Timestamp lastMessageTs = rs.getTimestamp("last_message_at");
            if (lastMessageTs != null) {
                conversation.setLastMessageAt(lastMessageTs.toLocalDateTime());
            }
            
            conversation.setBuyerUnreadCount(rs.getInt("buyer_unread_count"));
            conversation.setSellerUnreadCount(rs.getInt("seller_unread_count"));
            conversation.setIsActive(rs.getBoolean("is_active"));
            
            Timestamp createdTs = rs.getTimestamp("created_at");
            if (createdTs != null) {
                conversation.setCreatedAt(createdTs.toLocalDateTime());
            }
            
            Timestamp updatedTs = rs.getTimestamp("updated_at");
            if (updatedTs != null) {
                conversation.setUpdatedAt(updatedTs.toLocalDateTime());
            }
            
            return conversation;
        }
    };

    public Optional<ConversationDTO> findByTemplateAndUsers(Long templateId, Long buyerId, Long sellerId) {
        String sql;
        List<ConversationDTO> result;
        
        if (templateId != null) {
            sql = "SELECT conversation_id, template_id, buyer_id, seller_id, last_message_at, " +
                    "buyer_unread_count, seller_unread_count, is_active, created_at, updated_at " +
                    "FROM conversations " +
                    "WHERE template_id = ? AND buyer_id = ? AND seller_id = ? AND is_active = TRUE";
            result = jdbcTemplate.query(sql, conversationRowMapper, templateId, buyerId, sellerId);
        } else {
            // templateId가 null인 경우, buyer와 seller만으로 검색 (템플릿과 무관한 일반 대화)
            sql = "SELECT conversation_id, template_id, buyer_id, seller_id, last_message_at, " +
                    "buyer_unread_count, seller_unread_count, is_active, created_at, updated_at " +
                    "FROM conversations " +
                    "WHERE template_id IS NULL AND buyer_id = ? AND seller_id = ? AND is_active = TRUE";
            result = jdbcTemplate.query(sql, conversationRowMapper, buyerId, sellerId);
        }
        
        return result.stream().findFirst();
    }

    public Optional<ConversationDTO> findById(Long conversationId) {
        String sql = "SELECT conversation_id, template_id, buyer_id, seller_id, last_message_at, " +
                "buyer_unread_count, seller_unread_count, is_active, created_at, updated_at " +
                "FROM conversations WHERE conversation_id = ? AND is_active = TRUE";
        List<ConversationDTO> result = jdbcTemplate.query(sql, conversationRowMapper, conversationId);
        return result.stream().findFirst();
    }

    public List<ConversationDTO> findByUserId(Long userId) {
        String sql = "SELECT conversation_id, template_id, buyer_id, seller_id, last_message_at, " +
                "buyer_unread_count, seller_unread_count, is_active, created_at, updated_at " +
                "FROM conversations " +
                "WHERE (buyer_id = ? OR seller_id = ?) AND is_active = TRUE " +
                "ORDER BY last_message_at DESC, created_at DESC";
        return jdbcTemplate.query(sql, conversationRowMapper, userId, userId);
    }

    public Long insert(ConversationDTO conversation) {
        String sql = "INSERT INTO conversations (template_id, buyer_id, seller_id, created_at) " +
                "VALUES (?, ?, ?, NOW())";
        
        jdbcTemplate.update(sql,
                conversation.getTemplateId(), // null 허용
                conversation.getBuyerId(),
                conversation.getSellerId());
        
        String selectSql = "SELECT LAST_INSERT_ID()";
        return jdbcTemplate.queryForObject(selectSql, Long.class);
    }

    public int updateLastMessageAt(Long conversationId) {
        String sql = "UPDATE conversations SET last_message_at = NOW(), updated_at = NOW() WHERE conversation_id = ?";
        return jdbcTemplate.update(sql, conversationId);
    }

    public int incrementUnreadCount(Long conversationId, boolean isBuyer) {
        String sql = isBuyer ?
                "UPDATE conversations SET buyer_unread_count = buyer_unread_count + 1, updated_at = NOW() WHERE conversation_id = ?" :
                "UPDATE conversations SET seller_unread_count = seller_unread_count + 1, updated_at = NOW() WHERE conversation_id = ?";
        return jdbcTemplate.update(sql, conversationId);
    }

    public int resetUnreadCount(Long conversationId, boolean isBuyer) {
        String sql = isBuyer ?
                "UPDATE conversations SET buyer_unread_count = 0, updated_at = NOW() WHERE conversation_id = ?" :
                "UPDATE conversations SET seller_unread_count = 0, updated_at = NOW() WHERE conversation_id = ?";
        return jdbcTemplate.update(sql, conversationId);
    }
}

