package edu.sm.blockcoding.dto;

import lombok.Data;
import java.time.LocalDateTime;
import java.util.List;

@Data
public class TemplateCommentDTO {
    private Long commentId;
    private Long templateId;
    private Long userId;
    private Long parentCommentId;
    private String content;
    private Integer likeCount;
    private Boolean isDeleted;
    private LocalDateTime deletedAt;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
    
    // 조인된 데이터
    private UserAccountDTO author; // 작성자 정보
    
    // 대댓글 목록
    private List<TemplateCommentDTO> replies;
    
    // 현재 사용자 관련
    private Boolean isLiked; // 현재 사용자가 좋아요 했는지
    
    // 시간 표시용
    private String timestamp; // "1시간 전" 형식
}

