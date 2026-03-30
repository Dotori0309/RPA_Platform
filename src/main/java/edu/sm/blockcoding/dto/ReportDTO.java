package edu.sm.blockcoding.dto;

import lombok.Data;
import java.time.LocalDateTime;

@Data
public class ReportDTO {
    private Long reportId;
    private Long reporterUserId;
    private String reportType; // template, comment, user
    private Long targetId;
    private String reason;
    private String description;
    private String status; // 대기, 처리중, 완료, 기각
    private Long adminUserId;
    private String adminComment;
    private LocalDateTime createdAt;
    private LocalDateTime processedAt;
    
    // 조인된 데이터
    private UserAccountDTO reporter; // 신고자 정보
    private UserAccountDTO admin; // 처리 관리자 정보
}

