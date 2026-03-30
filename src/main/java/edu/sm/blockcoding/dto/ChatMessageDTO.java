package edu.sm.blockcoding.dto;

import lombok.Data;
import java.time.LocalDateTime;

@Data
public class ChatMessageDTO {
    private Long messageId;
    private Long conversationId;
    private Long senderId;
    private String content;
    private Boolean isRead;
    private LocalDateTime createdAt;
    
    // 조인된 데이터
    private UserAccountDTO sender; // 발신자 정보
    
    // 시간 표시용 (JSP에서 사용)
    private String createdAtDisplay; // "1시간 전" 형식
}

