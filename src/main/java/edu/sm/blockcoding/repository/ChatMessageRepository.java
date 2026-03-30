package edu.sm.blockcoding.repository;

import edu.sm.blockcoding.dto.ChatMessageDTO;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.List;

@Repository
public class ChatMessageRepository {

    private final JdbcTemplate jdbcTemplate;

    public ChatMessageRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    private final RowMapper<ChatMessageDTO> messageRowMapper = new RowMapper<ChatMessageDTO>() {
        @Override
        public ChatMessageDTO mapRow(ResultSet rs, int rowNum) throws SQLException {
            ChatMessageDTO message = new ChatMessageDTO();
            message.setMessageId(rs.getLong("message_id"));
            message.setConversationId(rs.getLong("conversation_id"));
            message.setSenderId(rs.getLong("sender_id"));
            message.setContent(rs.getString("content"));
            message.setIsRead(rs.getBoolean("is_read"));
            
            Timestamp createdTs = rs.getTimestamp("created_at");
            if (createdTs != null) {
                message.setCreatedAt(createdTs.toLocalDateTime());
            }
            
            return message;
        }
    };

    public List<ChatMessageDTO> findByConversationId(Long conversationId) {
        String sql = "SELECT message_id, conversation_id, sender_id, content, is_read, created_at " +
                "FROM chat_messages " +
                "WHERE conversation_id = ? " +
                "ORDER BY created_at ASC";
        return jdbcTemplate.query(sql, messageRowMapper, conversationId);
    }

    public List<ChatMessageDTO> findUnreadByConversationId(Long conversationId, Long userId) {
        String sql = "SELECT message_id, conversation_id, sender_id, content, is_read, created_at " +
                "FROM chat_messages " +
                "WHERE conversation_id = ? AND sender_id != ? AND is_read = FALSE " +
                "ORDER BY created_at ASC";
        return jdbcTemplate.query(sql, messageRowMapper, conversationId, userId);
    }

    public Long insert(ChatMessageDTO message) {
        String sql = "INSERT INTO chat_messages (conversation_id, sender_id, content, created_at) " +
                "VALUES (?, ?, ?, NOW())";
        
        jdbcTemplate.update(sql,
                message.getConversationId(),
                message.getSenderId(),
                message.getContent());
        
        String selectSql = "SELECT LAST_INSERT_ID()";
        return jdbcTemplate.queryForObject(selectSql, Long.class);
    }

    public int markAsRead(Long conversationId, Long userId) {
        String sql = "UPDATE chat_messages SET is_read = TRUE " +
                "WHERE conversation_id = ? AND sender_id != ? AND is_read = FALSE";
        return jdbcTemplate.update(sql, conversationId, userId);
    }
}

