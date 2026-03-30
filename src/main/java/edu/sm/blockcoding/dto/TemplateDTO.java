package edu.sm.blockcoding.dto;

import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@Data
public class TemplateDTO {
    private Long templateId;
    private Long userId;
    private Long categoryId;
    private String title;
    private String description;
    private BigDecimal price;
    private String status; // 판매중, 무료, 프리미엄, 판매중지
    private String thumbnailUrl;
    private String previewImageUrl;
    private Integer viewCount;
    private Integer downloadCount;
    private Integer likeCount;
    private Integer bookmarkCount;
    private Integer commentCount;
    private BigDecimal ratingAverage;
    private Integer ratingCount;
    private Boolean isActive;
    private String blocksData; // 블록 에디터 블록 데이터 (JSON)
    private LocalDateTime deletedAt;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
    
    // 조인된 데이터
    private UserAccountDTO author; // 제작자 정보
    private CategoryDTO category; // 카테고리 정보
    private List<TemplateFileDTO> files; // 파일 목록
    private List<String> tags; // 태그 목록
    
    // 현재 사용자 관련
    private Boolean isLiked; // 현재 사용자가 좋아요 했는지
    private Boolean isBookmarked; // 현재 사용자가 북마크 했는지
    private Boolean isPurchased; // 현재 사용자가 구매했는지
    
    // 시간 표시용 (JSP에서 사용)
    private String createdAtDisplay; // "1시간 전" 형식
}

