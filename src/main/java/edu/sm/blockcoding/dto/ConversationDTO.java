package edu.sm.blockcoding.dto;

import lombok.Data;
import java.time.LocalDateTime;
import java.util.List;

@Data
public class ConversationDTO {
    private Long conversationId;
    private Long templateId;
    private Long buyerId;
    private Long sellerId;
    private LocalDateTime lastMessageAt;
    private Integer buyerUnreadCount;
    private Integer sellerUnreadCount;
    private Boolean isActive;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
    
    // 조인된 데이터
    private UserAccountDTO buyer; // 구매자 정보
    private UserAccountDTO seller; // 판매자 정보
    private TemplateDTO template; // 템플릿 정보 (있는 경우)
    private ChatMessageDTO lastMessage; // 마지막 메시지
}

