package edu.sm.blockcoding.dto;

import lombok.Data;
import java.time.LocalDateTime;

@Data
public class TemplateReviewDTO {
    private Long reviewId;
    private Long templateId;
    private Long userId;
    private Long purchaseId;
    private Integer rating; // 1-5
    private String content;
    private Boolean isVerifiedPurchase;
    private Integer helpfulCount;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
    
    // 조인된 데이터
    private UserAccountDTO author; // 작성자 정보
    
    // 시간 표시용
    private String timestamp; // "1시간 전" 형식
}

