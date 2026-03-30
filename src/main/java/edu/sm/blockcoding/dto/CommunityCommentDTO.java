package edu.sm.blockcoding.dto;

import lombok.Data;
import java.time.LocalDateTime;
import java.util.List;

@Data
public class CommunityCommentDTO {
    private Long commentId;
    private Long postId;
    private Long userId;
    private Long parentCommentId; // 대댓글용
    private String content;
    private Integer likeCount;
    private Boolean isActive;
    private LocalDateTime deletedAt;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
    
    // 조인된 데이터
    private UserAccountDTO author; // 작성자 정보
    private List<CommunityCommentDTO> replies; // 대댓글 목록
    
    // 현재 사용자 관련
    private Boolean isLiked; // 현재 사용자가 좋아요 했는지
    
    // 시간 표시용 (JSP에서 사용)
    private String createdAtDisplay; // "1시간 전" 형식
}

