package edu.sm.blockcoding.service;

import edu.sm.blockcoding.dto.*;
import edu.sm.blockcoding.repository.*;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.*;

@Slf4j
@Service
public class MarketplaceService {

    private final CategoryRepository categoryRepository;
    private final TemplateRepository templateRepository;
    private final TemplateFileRepository templateFileRepository;
    private final TemplateTagRepository templateTagRepository;
    private final TemplateLikeRepository templateLikeRepository;
    private final TemplateBookmarkRepository templateBookmarkRepository;
    private final TemplateCommentRepository templateCommentRepository;
    private final TemplateCommentLikeRepository templateCommentLikeRepository;
    private final TemplatePurchaseRepository templatePurchaseRepository;
    private final TemplateReviewRepository templateReviewRepository;
    private final ReportRepository reportRepository;
    private final UserAccountRepository userAccountRepository;
    private final FileStorageService fileStorageService;
    private final org.springframework.jdbc.core.JdbcTemplate jdbcTemplate;
    private final org.springframework.core.env.Environment environment;

    public MarketplaceService(
            CategoryRepository categoryRepository,
            TemplateRepository templateRepository,
            TemplateFileRepository templateFileRepository,
            TemplateTagRepository templateTagRepository,
            TemplateLikeRepository templateLikeRepository,
            TemplateBookmarkRepository templateBookmarkRepository,
            TemplateCommentRepository templateCommentRepository,
            TemplateCommentLikeRepository templateCommentLikeRepository,
            TemplatePurchaseRepository templatePurchaseRepository,
            TemplateReviewRepository templateReviewRepository,
            ReportRepository reportRepository,
            UserAccountRepository userAccountRepository,
            FileStorageService fileStorageService,
            org.springframework.jdbc.core.JdbcTemplate jdbcTemplate,
            org.springframework.core.env.Environment environment) {
        this.categoryRepository = categoryRepository;
        this.templateRepository = templateRepository;
        this.templateFileRepository = templateFileRepository;
        this.templateTagRepository = templateTagRepository;
        this.templateLikeRepository = templateLikeRepository;
        this.templateBookmarkRepository = templateBookmarkRepository;
        this.templateCommentRepository = templateCommentRepository;
        this.templateCommentLikeRepository = templateCommentLikeRepository;
        this.templatePurchaseRepository = templatePurchaseRepository;
        this.templateReviewRepository = templateReviewRepository;
        this.reportRepository = reportRepository;
        this.userAccountRepository = userAccountRepository;
        this.fileStorageService = fileStorageService;
        this.jdbcTemplate = jdbcTemplate;
        this.environment = environment;
    }

    // 카테고리 목록 조회
    public List<CategoryDTO> getCategories() {
        return categoryRepository.findAll();
    }

    // 템플릿 목록 조회 (피드)
    public List<TemplateDTO> getTemplates(String category, String searchQuery, String sortBy, int page, int size, Long currentUserId) {
        List<TemplateDTO> templates = templateRepository.findAll(category, searchQuery, sortBy, page, size);
        
        // N+1 쿼리 최적화: 일괄 조회
        if (!templates.isEmpty()) {
            try {
                enrichTemplatesBatch(templates, currentUserId);
            } catch (Exception e) {
                // 배치 조회 실패 시 기존 방식으로 fallback
                log.warn("Batch enrichment failed, falling back to individual queries", e);
                for (TemplateDTO template : templates) {
                    enrichTemplate(template, currentUserId);
                }
            }
        }
        
        return templates;
    }
    
    /**
     * 템플릿 총 개수 조회 (페이징용)
     */
    public long getTemplateCount(String category, String searchQuery) {
        return templateRepository.countAll(category, searchQuery);
    }
    
    /**
     * 템플릿 목록 일괄 조회 최적화 (N+1 쿼리 방지)
     */
    private void enrichTemplatesBatch(List<TemplateDTO> templates, Long currentUserId) {
        if (templates.isEmpty()) {
            return;
        }
        
        // 템플릿 ID 목록 추출
        List<Long> templateIds = templates.stream()
                .map(TemplateDTO::getTemplateId)
                .collect(java.util.stream.Collectors.toList());
        
        // 사용자 ID 목록 추출
        List<Long> userIds = templates.stream()
                .map(TemplateDTO::getUserId)
                .filter(java.util.Objects::nonNull)
                .distinct()
                .collect(java.util.stream.Collectors.toList());
        
        // 카테고리 ID 목록 추출
        List<Long> categoryIds = templates.stream()
                .map(TemplateDTO::getCategoryId)
                .filter(java.util.Objects::nonNull)
                .distinct()
                .collect(java.util.stream.Collectors.toList());
        
        // 일괄 조회: 사용자 정보
        Map<Long, UserAccountDTO> userMap = new HashMap<>();
        if (!userIds.isEmpty()) {
            List<UserAccountDTO> users = userAccountRepository.findByIds(userIds);
            for (UserAccountDTO user : users) {
                userMap.put(user.getUserId(), user);
            }
        }
        
        // 일괄 조회: 카테고리 정보
        Map<Long, CategoryDTO> categoryMap = new HashMap<>();
        if (!categoryIds.isEmpty()) {
            List<CategoryDTO> categories = categoryRepository.findByIds(categoryIds);
            for (CategoryDTO category : categories) {
                categoryMap.put(category.getCategoryId(), category);
            }
        }
        
        // 일괄 조회: 파일 목록
        Map<Long, List<TemplateFileDTO>> filesMap = templateFileRepository.findByTemplateIds(templateIds);
        
        // 일괄 조회: 태그 목록
        Map<Long, List<String>> tagsMap = templateTagRepository.findByTemplateIds(templateIds);
        
        // 일괄 조회: 좋아요, 북마크, 구매 여부 (현재 사용자가 있는 경우)
        Map<Long, Boolean> likedMap = new HashMap<>();
        Map<Long, Boolean> bookmarkedMap = new HashMap<>();
        Map<Long, Boolean> purchasedMap = new HashMap<>();
        if (currentUserId != null && !templateIds.isEmpty()) {
            likedMap = templateLikeRepository.existsBatch(templateIds, currentUserId);
            bookmarkedMap = templateBookmarkRepository.existsBatch(templateIds, currentUserId);
            purchasedMap = templatePurchaseRepository.existsBatch(templateIds, currentUserId);
        }
        
        // 템플릿에 데이터 채우기
        for (TemplateDTO template : templates) {
            // 작성자 정보
            if (template.getUserId() != null) {
                template.setAuthor(userMap.get(template.getUserId()));
            }
            
            // 카테고리 정보
            if (template.getCategoryId() != null) {
                template.setCategory(categoryMap.get(template.getCategoryId()));
            }
            
            // 파일 목록
            template.setFiles(filesMap.getOrDefault(template.getTemplateId(), new ArrayList<>()));
            
            // 태그 목록
            template.setTags(tagsMap.getOrDefault(template.getTemplateId(), new ArrayList<>()));
            
            // 현재 사용자 관련 정보
            if (currentUserId != null) {
                template.setIsLiked(likedMap.getOrDefault(template.getTemplateId(), false));
                template.setIsBookmarked(bookmarkedMap.getOrDefault(template.getTemplateId(), false));
                template.setIsPurchased(purchasedMap.getOrDefault(template.getTemplateId(), false));
            } else {
                template.setIsLiked(false);
                template.setIsBookmarked(false);
                template.setIsPurchased(false);
            }
            
            // 시간 표시용 문자열 생성
            template.setCreatedAtDisplay(formatTimeAgo(template.getCreatedAt()));
        }
    }

    // 템플릿 상세 조회
    @Transactional
    public Optional<TemplateDTO> getTemplateById(Long templateId, Long currentUserId) {
        Optional<TemplateDTO> templateOpt = templateRepository.findById(templateId);
        
        if (templateOpt.isEmpty()) {
            return Optional.empty();
        }
        
        TemplateDTO template = templateOpt.get();
        
        // 조회수 증가
        templateRepository.incrementViewCount(templateId);
        template.setViewCount(template.getViewCount() + 1);
        
        // 조인된 데이터 채우기
        enrichTemplate(template, currentUserId);
        
        return Optional.of(template);
    }

    // 템플릿 상세 정보 채우기 (작성자, 카테고리, 파일, 태그, 좋아요, 북마크, 구매 여부)
    private void enrichTemplate(TemplateDTO template, Long currentUserId) {
        // 작성자 정보
        if (template.getUserId() != null) {
            userAccountRepository.findById(template.getUserId()).ifPresent(template::setAuthor);
            // 디버깅: author가 설정되지 않은 경우 로그
            if (template.getAuthor() == null) {
                System.err.println("WARNING: Template " + template.getTemplateId() + " has userId " + template.getUserId() + " but author not found in app_user table");
            }
        }
        
        // 카테고리 정보
        if (template.getCategoryId() != null) {
            categoryRepository.findById(template.getCategoryId()).ifPresent(template::setCategory);
        }
        
        // 파일 목록
        List<TemplateFileDTO> files = templateFileRepository.findByTemplateId(template.getTemplateId());
        template.setFiles(files);
        
        // 태그 목록
        List<String> tags = templateTagRepository.findByTemplateId(template.getTemplateId());
        template.setTags(tags);
        
        // 현재 사용자 관련 정보
        if (currentUserId != null) {
            template.setIsLiked(templateLikeRepository.exists(template.getTemplateId(), currentUserId));
            template.setIsBookmarked(templateBookmarkRepository.exists(template.getTemplateId(), currentUserId));
            template.setIsPurchased(templatePurchaseRepository.exists(template.getTemplateId(), currentUserId));
        } else {
            template.setIsLiked(false);
            template.setIsBookmarked(false);
            template.setIsPurchased(false);
        }
        
        // 시간 표시용 문자열 생성
        template.setCreatedAtDisplay(formatTimeAgo(template.getCreatedAt()));
    }

    // 사용자 프로필 조회
    public Optional<UserAccountDTO> getUserProfile(String username) {
        return userAccountRepository.findByUsername(username);
    }

    // 사용자 프로필 조회 (userId로)
    public Optional<UserAccountDTO> getUserById(Long userId) {
        return userAccountRepository.findById(userId);
    }

    @Transactional
    public void updateUserProfile(Long userId, String displayName, String bio, String avatarUrl, String website, String location, String username) {
        // username 중복 체크 (본인 제외)
        if (username != null && !username.trim().isEmpty()) {
            Optional<UserAccountDTO> existingUser = userAccountRepository.findByUsername(username);
            if (existingUser.isPresent() && !existingUser.get().getUserId().equals(userId)) {
                throw new IllegalStateException("이미 사용 중인 사용자명입니다.");
            }
        }
        
        // display_name 업데이트
        if (displayName != null && !displayName.trim().isEmpty()) {
            String updateDisplayNameSql = "UPDATE app_user SET display_name = ?, updated_at = NOW() WHERE user_id = ?";
            jdbcTemplate.update(updateDisplayNameSql, displayName, userId);
        }
        
        // 프로필 정보 업데이트
        userAccountRepository.updateProfile(userId, bio, avatarUrl, website, location, username);
    }

    // 사용자 템플릿 목록 조회
    public List<TemplateDTO> getUserTemplates(Long userId, Long currentUserId) {
        List<TemplateDTO> templates = templateRepository.findByUserId(userId);
        
        for (TemplateDTO template : templates) {
            enrichTemplate(template, currentUserId);
        }
        
        return templates;
    }

    // 북마크한 템플릿 목록 조회
    public List<TemplateDTO> getBookmarkedTemplates(Long userId, Long currentUserId) {
        List<Long> templateIds = templateBookmarkRepository.findTemplateIdsByUserId(userId);
        List<TemplateDTO> templates = new ArrayList<>();
        
        for (Long templateId : templateIds) {
            templateRepository.findById(templateId).ifPresent(template -> {
                enrichTemplate(template, currentUserId);
                templates.add(template);
            });
        }
        
        return templates;
    }

    // 좋아요한 템플릿 목록 조회
    public List<TemplateDTO> getLikedTemplates(Long userId, Long currentUserId) {
        List<Long> templateIds = templateLikeRepository.findTemplateIdsByUserId(userId);
        List<TemplateDTO> templates = new ArrayList<>();
        
        for (Long templateId : templateIds) {
            templateRepository.findById(templateId).ifPresent(template -> {
                enrichTemplate(template, currentUserId);
                templates.add(template);
            });
        }
        
        return templates;
    }

    // 내 템플릿 목록 조회 (필터링 및 정렬)
    public List<TemplateDTO> getMyTemplates(Long userId, String status, String sortBy) {
        List<TemplateDTO> templates = templateRepository.findByUserId(userId);
        
        // 상태 필터링
        if (status != null && !status.isEmpty()) {
            templates = templates.stream()
                    .filter(t -> status.equals(t.getStatus()))
                    .collect(java.util.stream.Collectors.toList());
        }
        
        // 정렬
        switch (sortBy) {
            case "popular":
                templates.sort((a, b) -> Integer.compare(
                        b.getDownloadCount() != null ? b.getDownloadCount() : 0,
                        a.getDownloadCount() != null ? a.getDownloadCount() : 0
                ));
                break;
            case "downloads":
                templates.sort((a, b) -> Integer.compare(
                        b.getDownloadCount() != null ? b.getDownloadCount() : 0,
                        a.getDownloadCount() != null ? a.getDownloadCount() : 0
                ));
                break;
            case "latest":
            default:
                templates.sort((a, b) -> {
                    if (a.getCreatedAt() == null) return 1;
                    if (b.getCreatedAt() == null) return -1;
                    return b.getCreatedAt().compareTo(a.getCreatedAt());
                });
                break;
        }
        
        // 조인된 데이터 채우기
        for (TemplateDTO template : templates) {
            enrichTemplate(template, userId);
        }
        
        return templates;
    }

    // 템플릿 생성 (블록 데이터 포함)
    @Transactional
    public Long createTemplateWithBlocks(TemplateDTO templateDTO, Long userId, String blocksData) {
        // 권한 확인
        Optional<UserAccountDTO> userOpt = userAccountRepository.findById(userId);
        if (userOpt.isEmpty()) {
            throw new RuntimeException("사용자를 찾을 수 없습니다.");
        }
        
        templateDTO.setUserId(userId);
        templateDTO.setIsActive(true);
        templateDTO.setBlocksData(blocksData);
        
        // 기본값 설정
        if (templateDTO.getPrice() == null) {
            templateDTO.setPrice(BigDecimal.ZERO);
        }
        if (templateDTO.getStatus() == null || templateDTO.getStatus().isEmpty()) {
            templateDTO.setStatus("판매중");
        }
        if (templateDTO.getViewCount() == null) {
            templateDTO.setViewCount(0);
        }
        if (templateDTO.getDownloadCount() == null) {
            templateDTO.setDownloadCount(0);
        }
        if (templateDTO.getLikeCount() == null) {
            templateDTO.setLikeCount(0);
        }
        if (templateDTO.getBookmarkCount() == null) {
            templateDTO.setBookmarkCount(0);
        }
        if (templateDTO.getCommentCount() == null) {
            templateDTO.setCommentCount(0);
        }
        
        Long templateId = templateRepository.insert(templateDTO);
        
        // 태그 저장
        if (templateDTO.getTags() != null && !templateDTO.getTags().isEmpty()) {
            for (String tag : templateDTO.getTags()) {
                templateTagRepository.insert(templateId, tag);
            }
        }
        
        return templateId;
    }

    // 템플릿 생성
    @Transactional
    public Long createTemplate(TemplateDTO templateDTO, Long userId, List<org.springframework.web.multipart.MultipartFile> thumbnailFiles, List<org.springframework.web.multipart.MultipartFile> templateFiles) {
        // 권한 확인 (일반 사용자 이상)
        Optional<UserAccountDTO> userOpt = userAccountRepository.findById(userId);
        if (userOpt.isEmpty()) {
            throw new RuntimeException("사용자를 찾을 수 없습니다.");
        }
        
        templateDTO.setUserId(userId);
        templateDTO.setIsActive(true);
        
        // 기본값 설정
        if (templateDTO.getPrice() == null) {
            templateDTO.setPrice(BigDecimal.ZERO);
        }
        if (templateDTO.getStatus() == null || templateDTO.getStatus().isEmpty()) {
            templateDTO.setStatus("판매중");
        }
        if (templateDTO.getViewCount() == null) {
            templateDTO.setViewCount(0);
        }
        if (templateDTO.getDownloadCount() == null) {
            templateDTO.setDownloadCount(0);
        }
        if (templateDTO.getLikeCount() == null) {
            templateDTO.setLikeCount(0);
        }
        if (templateDTO.getBookmarkCount() == null) {
            templateDTO.setBookmarkCount(0);
        }
        if (templateDTO.getCommentCount() == null) {
            templateDTO.setCommentCount(0);
        }
        
        // 썸네일 파일 업로드
        if (thumbnailFiles != null && !thumbnailFiles.isEmpty() && !thumbnailFiles.get(0).isEmpty()) {
            try {
                String thumbnailUrl = fileStorageService.storeFile(thumbnailFiles.get(0), "thumbnails");
                templateDTO.setThumbnailUrl(thumbnailUrl);
            } catch (IOException e) {
                throw new RuntimeException("썸네일 파일 업로드 실패: " + e.getMessage());
            }
        }
        
        Long templateId = templateRepository.insert(templateDTO);
        
        // 태그 저장
        if (templateDTO.getTags() != null && !templateDTO.getTags().isEmpty()) {
            for (String tag : templateDTO.getTags()) {
                templateTagRepository.insert(templateId, tag);
            }
        }
        
        // 템플릿 파일 업로드 및 저장
        if (templateFiles != null && !templateFiles.isEmpty()) {
            int fileOrder = 0;
            for (org.springframework.web.multipart.MultipartFile multipartFile : templateFiles) {
                if (!multipartFile.isEmpty()) {
                    try {
                        String filePath = fileStorageService.storeFile(multipartFile, "templates/" + templateId);
                        
                        TemplateFileDTO file = new TemplateFileDTO();
                        file.setTemplateId(templateId);
                        file.setFileName(multipartFile.getOriginalFilename());
                        file.setFilePath(filePath);
                        file.setFileSize(multipartFile.getSize());
                        file.setFileType(getFileType(multipartFile.getOriginalFilename()));
                        file.setFileOrder(fileOrder++);
                        file.setIsMain(fileOrder == 1);
                        
                        templateFileRepository.insert(file);
                    } catch (IOException e) {
                        throw new RuntimeException("템플릿 파일 업로드 실패: " + e.getMessage());
                    }
                }
            }
        }
        
        return templateId;
    }

    // 썸네일 업로드
    public String uploadThumbnail(org.springframework.web.multipart.MultipartFile thumbnail) throws IOException {
        return fileStorageService.storeFile(thumbnail, "thumbnails");
    }

    // 파일 타입 추출
    private String getFileType(String filename) {
        if (filename == null) {
            return "unknown";
        }
        String extension = "";
        if (filename.contains(".")) {
            extension = filename.substring(filename.lastIndexOf(".") + 1).toLowerCase();
        }
        return extension;
    }

    // 템플릿 수정
    @Transactional
    public boolean updateTemplate(TemplateDTO templateDTO, Long userId) {
        // 권한 확인 (본인 또는 관리자)
        Optional<TemplateDTO> existingOpt = templateRepository.findById(templateDTO.getTemplateId());
        if (existingOpt.isEmpty()) {
            return false;
        }
        
        TemplateDTO existing = existingOpt.get();
        Optional<UserAccountDTO> userOpt = userAccountRepository.findById(userId);
        if (userOpt.isEmpty() || (!existing.getUserId().equals(userId) && !"ADMIN".equals(userOpt.get().getRole()))) {
            throw new RuntimeException("템플릿을 수정할 권한이 없습니다.");
        }
        
        templateDTO.setUserId(existing.getUserId());
        int result = templateRepository.update(templateDTO);
        
        if (result > 0 && templateDTO.getTags() != null) {
            // 태그 업데이트
            templateTagRepository.deleteByTemplateId(templateDTO.getTemplateId());
            for (String tag : templateDTO.getTags()) {
                templateTagRepository.insert(templateDTO.getTemplateId(), tag);
            }
        }
        
        return result > 0;
    }

    // 템플릿 수정 (파일 포함)
    @Transactional
    public boolean updateTemplateWithFiles(TemplateDTO templateDTO, Long userId, 
            List<org.springframework.web.multipart.MultipartFile> thumbnailFiles, 
            List<org.springframework.web.multipart.MultipartFile> templateFiles) {
        // 권한 확인 (본인 또는 관리자)
        Optional<TemplateDTO> existingOpt = templateRepository.findById(templateDTO.getTemplateId());
        if (existingOpt.isEmpty()) {
            return false;
        }
        
        TemplateDTO existing = existingOpt.get();
        Optional<UserAccountDTO> userOpt = userAccountRepository.findById(userId);
        if (userOpt.isEmpty() || (!existing.getUserId().equals(userId) && !"ADMIN".equals(userOpt.get().getRole()))) {
            throw new RuntimeException("템플릿을 수정할 권한이 없습니다.");
        }
        
        templateDTO.setUserId(existing.getUserId());
        
        // 썸네일 파일 업로드 (새 파일이 있으면)
        if (thumbnailFiles != null && !thumbnailFiles.isEmpty() && !thumbnailFiles.get(0).isEmpty()) {
            try {
                String thumbnailUrl = fileStorageService.storeFile(thumbnailFiles.get(0), "thumbnails");
                templateDTO.setThumbnailUrl(thumbnailUrl);
            } catch (java.io.IOException e) {
                throw new RuntimeException("썸네일 파일 업로드 실패: " + e.getMessage());
            }
        } else {
            // 기존 썸네일 유지
            templateDTO.setThumbnailUrl(existing.getThumbnailUrl());
        }
        
        // 템플릿 파일 업로드 (새 파일이 있으면)
        if (templateFiles != null && !templateFiles.isEmpty()) {
            // 기존 파일 삭제 (선택사항 - 필요시 구현)
            // templateFileRepository.deleteByTemplateId(templateDTO.getTemplateId());
            
            // 새 파일 저장
            for (org.springframework.web.multipart.MultipartFile file : templateFiles) {
                if (!file.isEmpty()) {
                    try {
                        String filePath = fileStorageService.storeFile(file, "templates/" + templateDTO.getTemplateId());
                        // TemplateFileDTO 생성 및 저장
                        TemplateFileDTO templateFile = new TemplateFileDTO();
                        templateFile.setTemplateId(templateDTO.getTemplateId());
                        templateFile.setFileName(file.getOriginalFilename());
                        templateFile.setFilePath(filePath);
                        templateFile.setFileSize(file.getSize());
                        templateFile.setFileType(getFileType(file.getOriginalFilename()));
                        templateFile.setFileOrder(0);
                        templateFile.setIsMain(false);
                        templateFileRepository.insert(templateFile);
                    } catch (java.io.IOException e) {
                        throw new RuntimeException("템플릿 파일 업로드 실패: " + e.getMessage());
                    }
                }
            }
        }
        
        // blocks_data 유지 (기존 값 유지)
        if (templateDTO.getBlocksData() == null || templateDTO.getBlocksData().isEmpty()) {
            templateDTO.setBlocksData(existing.getBlocksData());
        }
        
        int result = templateRepository.update(templateDTO);
        
        if (result > 0 && templateDTO.getTags() != null) {
            // 태그 업데이트
            templateTagRepository.deleteByTemplateId(templateDTO.getTemplateId());
            for (String tag : templateDTO.getTags()) {
                templateTagRepository.insert(templateDTO.getTemplateId(), tag);
            }
        }
        
        return result > 0;
    }

    // 템플릿 삭제 (게시글 삭제 시 상태를 임시저장으로 변경)
    @Transactional
    public boolean deleteTemplate(Long templateId, Long userId) {
        // 권한 확인 (본인 또는 관리자)
        Optional<TemplateDTO> templateOpt = templateRepository.findById(templateId);
        if (templateOpt.isEmpty()) {
            return false;
        }
        
        TemplateDTO template = templateOpt.get();
        Optional<UserAccountDTO> userOpt = userAccountRepository.findById(userId);
        if (userOpt.isEmpty() || (!template.getUserId().equals(userId) && !"ADMIN".equals(userOpt.get().getRole()))) {
            throw new RuntimeException("템플릿을 삭제할 권한이 없습니다.");
        }
        
        // 관리자는 강제 삭제
        if ("ADMIN".equals(userOpt.get().getRole())) {
            return templateRepository.adminDelete(templateId) > 0;
        }
        
        // 일반 사용자는 게시글 삭제 시 상태를 "임시저장"으로 변경 (실제 삭제가 아님)
        // 게시된 템플릿(status가 "임시저장"이 아닌 경우)만 상태 변경
        if (template.getStatus() != null && !template.getStatus().equals("임시저장")) {
            template.setStatus("임시저장");
            templateRepository.update(template);
            return true;
        } else {
            // 이미 임시저장 상태이면 실제 삭제 (Soft Delete)
            return templateRepository.delete(templateId, userId) > 0;
        }
    }

    // 좋아요 토글
    @Transactional
    public boolean toggleLike(Long templateId, Long userId) {
        if (templateLikeRepository.exists(templateId, userId)) {
            templateLikeRepository.delete(templateId, userId);
            return false;
        } else {
            templateLikeRepository.insert(templateId, userId);
            return true;
        }
    }

    // 북마크 토글
    @Transactional
    public boolean toggleBookmark(Long templateId, Long userId) {
        if (templateBookmarkRepository.exists(templateId, userId)) {
            templateBookmarkRepository.delete(templateId, userId);
            return false;
        } else {
            templateBookmarkRepository.insert(templateId, userId);
            return true;
        }
    }

    // 댓글 목록 조회
    public List<TemplateCommentDTO> getComments(Long templateId, Long currentUserId) {
        List<TemplateCommentDTO> comments = templateCommentRepository.findByTemplateId(templateId);
        
        for (TemplateCommentDTO comment : comments) {
            enrichComment(comment, currentUserId);
            
            // 대댓글 조회
            List<TemplateCommentDTO> replies = templateCommentRepository.findRepliesByParentId(comment.getCommentId());
            for (TemplateCommentDTO reply : replies) {
                enrichComment(reply, currentUserId);
            }
            comment.setReplies(replies);
        }
        
        return comments;
    }

    // 댓글 정보 채우기 (작성자, 좋아요)
    private void enrichComment(TemplateCommentDTO comment, Long currentUserId) {
        // 작성자 정보
        userAccountRepository.findById(comment.getUserId()).ifPresent(comment::setAuthor);
        
        // 현재 사용자 좋아요 여부
        if (currentUserId != null) {
            comment.setIsLiked(templateCommentLikeRepository.exists(comment.getCommentId(), currentUserId));
        } else {
            comment.setIsLiked(false);
        }
        
        // 시간 표시용
        if (comment.getCreatedAt() != null) {
            comment.setTimestamp(formatTimeAgo(comment.getCreatedAt()));
        }
    }

    // 댓글 생성
    @Transactional
    public Long createComment(TemplateCommentDTO commentDTO, Long userId) {
        commentDTO.setUserId(userId);
        return templateCommentRepository.insert(commentDTO);
    }

    // 댓글 수정
    @Transactional
    public boolean updateComment(Long commentId, String content, Long userId) {
        // 권한 확인 (본인 또는 관리자)
        Optional<TemplateCommentDTO> commentOpt = templateCommentRepository.findById(commentId);
        if (commentOpt.isEmpty()) {
            return false;
        }
        
        TemplateCommentDTO comment = commentOpt.get();
        Optional<UserAccountDTO> userOpt = userAccountRepository.findById(userId);
        if (userOpt.isEmpty() || (!comment.getUserId().equals(userId) && !"ADMIN".equals(userOpt.get().getRole()))) {
            throw new RuntimeException("댓글을 수정할 권한이 없습니다.");
        }
        
        return templateCommentRepository.update(commentId, content, userId) > 0;
    }

    // 댓글 삭제
    @Transactional
    public boolean deleteComment(Long commentId, Long userId) {
        // 권한 확인 (본인 또는 관리자)
        Optional<TemplateCommentDTO> commentOpt = templateCommentRepository.findById(commentId);
        if (commentOpt.isEmpty()) {
            return false;
        }
        
        TemplateCommentDTO comment = commentOpt.get();
        Optional<UserAccountDTO> userOpt = userAccountRepository.findById(userId);
        if (userOpt.isEmpty() || (!comment.getUserId().equals(userId) && !"ADMIN".equals(userOpt.get().getRole()))) {
            throw new RuntimeException("댓글을 삭제할 권한이 없습니다.");
        }
        
        // 관리자는 강제 삭제
        if ("ADMIN".equals(userOpt.get().getRole())) {
            return templateCommentRepository.adminDelete(commentId) > 0;
        }
        
        // 일반 사용자는 Soft Delete
        return templateCommentRepository.delete(commentId, userId) > 0;
    }

    // 템플릿 구매
    @Transactional
    public Long purchaseTemplate(Long templateId, Long buyerId, String paymentMethod) {
        // 템플릿 조회
        Optional<TemplateDTO> templateOpt = templateRepository.findById(templateId);
        if (templateOpt.isEmpty()) {
            throw new RuntimeException("템플릿을 찾을 수 없습니다.");
        }
        
        TemplateDTO template = templateOpt.get();
        
        // 무료 템플릿인지 확인
        if ("무료".equals(template.getStatus()) || template.getPrice().compareTo(BigDecimal.ZERO) == 0) {
            throw new RuntimeException("무료 템플릿은 구매할 수 없습니다.");
        }
        
        // 이미 구매했는지 확인
        if (templatePurchaseRepository.exists(templateId, buyerId)) {
            throw new RuntimeException("이미 구매한 템플릿입니다.");
        }
        
        // 구매 정보 생성
        TemplatePurchaseDTO purchase = new TemplatePurchaseDTO();
        purchase.setTemplateId(templateId);
        purchase.setBuyerId(buyerId);
        purchase.setSellerId(template.getUserId());
        purchase.setPrice(template.getPrice());
        purchase.setPaymentMethod(paymentMethod);
        purchase.setPaymentStatus("COMPLETED");
        
        return templatePurchaseRepository.insert(purchase);
    }

    // 템플릿 다운로드
    @Transactional
    public boolean downloadTemplate(Long templateId, Long userId) {
        // 템플릿 조회
        Optional<TemplateDTO> templateOpt = templateRepository.findById(templateId);
        if (templateOpt.isEmpty()) {
            return false;
        }
        
        TemplateDTO template = templateOpt.get();
        
        // 무료 템플릿이거나 본인 템플릿이면 바로 다운로드 가능
        boolean isFree = template.getPrice() == null || template.getPrice().compareTo(BigDecimal.ZERO) == 0;
        boolean isOwnTemplate = template.getUserId().equals(userId);
        if ("무료".equals(template.getStatus()) || isFree || isOwnTemplate) {
            templateRepository.incrementDownloadCount(templateId);
            return true;
        }
        
        // 구매 확인
        Optional<TemplatePurchaseDTO> purchaseOpt = templatePurchaseRepository.findByTemplateIdAndBuyerId(templateId, userId);
        if (purchaseOpt.isEmpty()) {
            throw new RuntimeException("구매한 템플릿만 다운로드할 수 있습니다.");
        }
        
        // 다운로드 기록 업데이트
        TemplatePurchaseDTO purchase = purchaseOpt.get();
        templatePurchaseRepository.updateDownloadCount(purchase.getPurchaseId());
        templateRepository.incrementDownloadCount(templateId);
        
        return true;
    }

    // 댓글 좋아요 토글
    @Transactional
    public boolean toggleCommentLike(Long commentId, Long userId) {
        if (templateCommentLikeRepository.exists(commentId, userId)) {
            templateCommentLikeRepository.delete(commentId, userId);
            return false;
        } else {
            templateCommentLikeRepository.insert(commentId, userId);
            return true;
        }
    }

    // 리뷰 목록 조회
    public List<TemplateReviewDTO> getReviews(Long templateId, Long currentUserId) {
        List<TemplateReviewDTO> reviews = templateReviewRepository.findByTemplateId(templateId);
        
        for (TemplateReviewDTO review : reviews) {
            userAccountRepository.findById(review.getUserId()).ifPresent(review::setAuthor);
            if (review.getCreatedAt() != null) {
                review.setTimestamp(formatTimeAgo(review.getCreatedAt()));
            }
        }
        
        return reviews;
    }

    // 리뷰 생성
    @Transactional
    public Long createReview(TemplateReviewDTO reviewDTO, Long userId) {
        // 이미 리뷰가 있는지 확인
        Optional<TemplateReviewDTO> existingReviewOpt = templateReviewRepository.findByTemplateIdAndUserId(
                reviewDTO.getTemplateId(), userId);
        
        if (existingReviewOpt.isPresent()) {
            // 기존 리뷰가 있으면 업데이트
            TemplateReviewDTO existingReview = existingReviewOpt.get();
            templateReviewRepository.update(existingReview.getReviewId(), reviewDTO.getRating(), reviewDTO.getContent());
            return existingReview.getReviewId();
        }
        
        // 구매 확인 (구매 후 리뷰만 가능)
        boolean hasPurchased = templatePurchaseRepository.exists(reviewDTO.getTemplateId(), userId);
        reviewDTO.setIsVerifiedPurchase(hasPurchased);
        
        if (hasPurchased) {
            Optional<TemplatePurchaseDTO> purchaseOpt = templatePurchaseRepository.findByTemplateIdAndBuyerId(
                    reviewDTO.getTemplateId(), userId);
            purchaseOpt.ifPresent(p -> reviewDTO.setPurchaseId(p.getPurchaseId()));
        }
        
        reviewDTO.setUserId(userId);
        return templateReviewRepository.insert(reviewDTO);
    }

    // 리뷰 수정
    @Transactional
    public boolean updateReview(Long reviewId, int rating, String content, Long userId) {
        Optional<TemplateReviewDTO> reviewOpt = templateReviewRepository.findById(reviewId);
        
        if (reviewOpt.isEmpty() || !reviewOpt.get().getUserId().equals(userId)) {
            throw new RuntimeException("리뷰를 수정할 권한이 없습니다.");
        }
        
        return templateReviewRepository.update(reviewId, rating, content) > 0;
    }

    // 리뷰 삭제
    @Transactional
    public boolean deleteReview(Long reviewId, Long userId) {
        Optional<TemplateReviewDTO> reviewOpt = templateReviewRepository.findById(reviewId);
        
        if (reviewOpt.isEmpty() || !reviewOpt.get().getUserId().equals(userId)) {
            throw new RuntimeException("리뷰를 삭제할 권한이 없습니다.");
        }
        
        return templateReviewRepository.delete(reviewId) > 0;
    }

    // 신고 생성
    @Transactional
    public Long createReport(ReportDTO reportDTO, Long userId) {
        reportDTO.setReporterUserId(userId);
        return reportRepository.insert(reportDTO);
    }

    // 신고 목록 조회 (관리자용)
    public List<ReportDTO> getReports(String status) {
        List<ReportDTO> reports = reportRepository.findAll(status);
        
        for (ReportDTO report : reports) {
            userAccountRepository.findById(report.getReporterUserId()).ifPresent(report::setReporter);
            if (report.getAdminUserId() != null) {
                userAccountRepository.findById(report.getAdminUserId()).ifPresent(report::setAdmin);
            }
        }
        
        return reports;
    }

    // 신고 처리 (관리자용)
    @Transactional
    public boolean processReport(Long reportId, Long adminUserId, String status, String adminComment) {
        Optional<UserAccountDTO> adminOpt = userAccountRepository.findById(adminUserId);
        if (adminOpt.isEmpty() || !"ADMIN".equals(adminOpt.get().getRole())) {
            throw new RuntimeException("관리자 권한이 필요합니다.");
        }
        
        return reportRepository.processReport(reportId, adminUserId, status, adminComment) > 0;
    }

    // 통계 조회 (관리자용)
    public java.util.Map<String, Object> getStatistics() {
        java.util.Map<String, Object> stats = new java.util.HashMap<>();
        
        // JdbcTemplate 가져오기 (CategoryRepository를 통해)
        org.springframework.jdbc.core.JdbcTemplate jdbcTemplate = categoryRepository.getJdbcTemplate();
        
        // 전체 템플릿 수
        String templateCountSql = "SELECT COUNT(*) FROM templates WHERE deleted_at IS NULL";
        Integer totalTemplates = jdbcTemplate.queryForObject(templateCountSql, Integer.class);
        stats.put("totalTemplates", totalTemplates != null ? totalTemplates : 0);
        
        // 전체 사용자 수
        String userCountSql = "SELECT COUNT(*) FROM app_user";
        Integer totalUsers = jdbcTemplate.queryForObject(userCountSql, Integer.class);
        stats.put("totalUsers", totalUsers != null ? totalUsers : 0);
        
        // 대기 중인 신고 수
        String reportCountSql = "SELECT COUNT(*) FROM reports WHERE status = '대기'";
        Integer pendingReports = jdbcTemplate.queryForObject(reportCountSql, Integer.class);
        stats.put("pendingReports", pendingReports != null ? pendingReports : 0);
        
        // 오늘 등록된 템플릿 수
        String todayTemplateSql = "SELECT COUNT(*) FROM templates WHERE DATE(created_at) = CURDATE() AND deleted_at IS NULL";
        Integer todayTemplates = jdbcTemplate.queryForObject(todayTemplateSql, Integer.class);
        stats.put("todayTemplates", todayTemplates != null ? todayTemplates : 0);
        
        // 총 다운로드 수
        String totalDownloadsSql = "SELECT COALESCE(SUM(download_count), 0) FROM templates WHERE deleted_at IS NULL";
        Long totalDownloads = jdbcTemplate.queryForObject(totalDownloadsSql, Long.class);
        stats.put("totalDownloads", totalDownloads != null ? totalDownloads : 0L);
        
        // 총 판매액
        String totalSalesSql = "SELECT COALESCE(SUM(total_sales), 0) FROM app_user";
        java.math.BigDecimal totalSales = jdbcTemplate.queryForObject(totalSalesSql, java.math.BigDecimal.class);
        stats.put("totalSales", totalSales != null ? totalSales : java.math.BigDecimal.ZERO);
        
        return stats;
    }

    // 시간 차이를 "1시간 전" 형식으로 변환
    private String formatTimeAgo(LocalDateTime dateTime) {
        if (dateTime == null) {
            return "";
        }
        
        LocalDateTime now = LocalDateTime.now();
        long minutes = ChronoUnit.MINUTES.between(dateTime, now);
        long hours = ChronoUnit.HOURS.between(dateTime, now);
        long days = ChronoUnit.DAYS.between(dateTime, now);
        
        if (minutes < 1) {
            return "방금 전";
        } else if (minutes < 60) {
            return minutes + "분 전";
        } else if (hours < 24) {
            return hours + "시간 전";
        } else if (days < 30) {
            return days + "일 전";
        } else {
            return dateTime.toLocalDate().toString();
        }
    }

    // ChatGPT API를 사용하여 자연어를 블록으로 변환
    public Map<String, Object> generateBlocksFromAI(String instruction) {
        try {
            // application.properties에서 API 키 읽기
            String apiKey = environment.getProperty("chatgpt.api.key");
            if (apiKey == null || apiKey.trim().isEmpty()) {
                throw new RuntimeException("ChatGPT API 키가 설정되지 않았습니다. application.properties에 chatgpt.api.key를 설정해주세요.");
            }
            
            // 사용 가능한 블록 타입 정의
            String blockTypesJson = """
                [
                  {"id": "browser-start", "name": "크롬 브라우저 열기", "params": []},
                  {"id": "browser-navigate", "name": "URL 열기", "params": ["url"]},
                  {"id": "browser-click", "name": "요소 클릭", "params": ["selector"]},
                  {"id": "browser-input", "name": "텍스트 입력", "params": ["selector", "text"]},
                  {"id": "browser-wait", "name": "페이지 로드 대기", "params": ["seconds"]},
                  {"id": "mouse-move", "name": "마우스 이동", "params": ["x", "y"]},
                  {"id": "mouse-click", "name": "마우스 클릭", "params": []},
                  {"id": "keyboard-input", "name": "키보드 입력", "params": ["keys"]},
                  {"id": "screenshot", "name": "스크린샷 저장", "params": ["filename"]},
                  {"id": "excel-read", "name": "엑셀 읽기", "params": ["path", "sheet", "cell"]},
                  {"id": "excel-write", "name": "엑셀 쓰기", "params": ["path", "sheet", "cell", "value"]},
                  {"id": "email-send", "name": "메일 보내기", "params": ["to", "subject", "body"]},
                  {"id": "loop-repeat", "name": "반복", "params": ["count"]},
                  {"id": "condition-if", "name": "조건문", "params": ["condition"]},
                  {"id": "schedule-daily", "name": "매일 실행", "params": ["hour", "minute"]},
                  {"id": "schedule-time", "name": "특정 시간 실행", "params": ["hour", "minute"]}
                ]
                """;
            
            String prompt = "다음 한국어 지시사항을 파싱하여 자동화 블록 시퀀스로 변환해주세요.\n\n" +
                    "사용 가능한 블록 타입:\n" + blockTypesJson + "\n\n" +
                    "중요: 지시사항에 '매일', '오전', '오후', '시', '분', '시간', '스케줄' 등의 단어가 포함되어 있으면 " +
                    "반드시 'schedule-daily' 블록을 첫 번째로 추가하고, hour와 minute 파라미터를 추출하세요.\n\n" +
                    "지시사항: \"" + instruction + "\"\n\n" +
                    "다음 JSON 형식으로 응답해주세요:\n" +
                    "{\n" +
                    "  \"blocks\": [\n" +
                    "    {\n" +
                    "      \"type\": \"블록 타입 ID\",\n" +
                    "      \"params\": {\n" +
                    "        \"파라미터명\": \"값\"\n" +
                    "      },\n" +
                    "      \"description\": \"블록 설명\"\n" +
                    "    }\n" +
                    "  ]\n" +
                    "}\n\n" +
                    "블록은 순차적으로 실행되어야 합니다. 스케줄링 블록이 있으면 반드시 첫 번째 블록이어야 합니다.";

            // OpenAI API 호출
            java.net.http.HttpClient client = java.net.http.HttpClient.newHttpClient();
            String requestBody = String.format(
                "{\"model\":\"gpt-4o-mini\",\"messages\":[{\"role\":\"system\",\"content\":\"You are a helpful assistant that parses natural language instructions into automation block sequences. Always respond with valid JSON only.\"},{\"role\":\"user\",\"content\":\"%s\"}],\"temperature\":0.3,\"max_tokens\":2000}",
                prompt.replace("\"", "\\\"").replace("\n", "\\n")
            );

            java.net.http.HttpRequest httpRequest = java.net.http.HttpRequest.newBuilder()
                    .uri(java.net.URI.create("https://api.openai.com/v1/chat/completions"))
                    .header("Content-Type", "application/json")
                    .header("Authorization", "Bearer " + apiKey)
                    .POST(java.net.http.HttpRequest.BodyPublishers.ofString(requestBody))
                    .build();

            java.net.http.HttpResponse<String> response = client.send(httpRequest, 
                    java.net.http.HttpResponse.BodyHandlers.ofString());

            if (response.statusCode() != 200) {
                throw new RuntimeException("OpenAI API error: " + response.body());
            }

            // JSON 파싱
            com.fasterxml.jackson.databind.ObjectMapper objectMapper = 
                    new com.fasterxml.jackson.databind.ObjectMapper();
            Map<String, Object> apiResponse = objectMapper.readValue(response.body(), Map.class);
            
            @SuppressWarnings("unchecked")
            java.util.List<Map<String, Object>> choices = 
                    (java.util.List<Map<String, Object>>) apiResponse.get("choices");
            if (choices == null || choices.isEmpty()) {
                throw new RuntimeException("No choices in API response");
            }
            
            Map<String, Object> message = (Map<String, Object>) choices.get(0).get("message");
            String content = (String) message.get("content");
            
            // JSON 추출 (마크다운 코드 블록 제거)
            String jsonContent = content.trim();
            if (jsonContent.startsWith("```json")) {
                jsonContent = jsonContent.replaceFirst("^```json\\n?", "").replaceFirst("\\n?```$", "");
            } else if (jsonContent.startsWith("```")) {
                jsonContent = jsonContent.replaceFirst("^```\\n?", "").replaceFirst("\\n?```$", "");
            }

            Map<String, Object> parsed = objectMapper.readValue(jsonContent, Map.class);
            
            @SuppressWarnings("unchecked")
            java.util.List<Map<String, Object>> apiBlocks = 
                    (java.util.List<Map<String, Object>>) parsed.get("blocks");
            
            if (apiBlocks == null) {
                throw new RuntimeException("No blocks in parsed response");
            }

            // 블록 변환
            long timestamp = System.currentTimeMillis();
            java.util.List<Map<String, Object>> validBlocks = new java.util.ArrayList<>();
            
            for (int i = 0; i < apiBlocks.size(); i++) {
                Map<String, Object> apiBlock = apiBlocks.get(i);
                String blockType = (String) apiBlock.get("type");
                
                // 블록 타입 검증 (간단한 검증)
                if (blockType == null || blockType.isEmpty()) continue;
                
                @SuppressWarnings("unchecked")
                Map<String, String> params = (Map<String, String>) apiBlock.get("params");
                if (params == null) {
                    params = new java.util.HashMap<>();
                }
                
                String blockId = blockType + "-" + timestamp + "-" + i;
                Map<String, Object> block = new java.util.HashMap<>();
                block.put("id", blockId);
                block.put("type", blockType);
                block.put("x", 100);
                block.put("y", 50 + i * 120);
                block.put("inputs", params);
                block.put("connections", new java.util.HashMap<>());
                block.put("executionOrder", i + 1);
                
                validBlocks.add(block);
            }
            
            // 블록 간 연결 설정
            for (int i = 0; i < validBlocks.size() - 1; i++) {
                @SuppressWarnings("unchecked")
                Map<String, Object> connections = 
                        (Map<String, Object>) validBlocks.get(i).get("connections");
                connections.put("next", validBlocks.get(i + 1).get("id"));
                
                @SuppressWarnings("unchecked")
                Map<String, Object> nextConnections = 
                        (Map<String, Object>) validBlocks.get(i + 1).get("connections");
                nextConnections.put("previous", validBlocks.get(i).get("id"));
            }
            
            Map<String, Object> result = new java.util.HashMap<>();
            result.put("blocks", validBlocks);
            return result;
            
        } catch (Exception e) {
            throw new RuntimeException("Failed to generate blocks: " + e.getMessage(), e);
        }
    }

    // 블록을 파이썬 코드로 변환
    public String generatePythonCode(java.util.List<Map<String, Object>> blocks, 
                                     java.util.List<Map<String, Object>> blockTypes) {
        java.util.Set<String> imports = new java.util.HashSet<>();
        java.util.List<String> codeLines = new java.util.ArrayList<>();
        
        // 블록 연결 정보 추출 및 실행 순서 결정
        java.util.Map<String, java.util.List<String>> blockConnections = new java.util.HashMap<>();
        for (Map<String, Object> block : blocks) {
            @SuppressWarnings("unchecked")
            Map<String, Object> connections = (Map<String, Object>) block.get("connections");
            if (connections != null && connections.containsKey("next")) {
                String blockId = (String) block.get("id");
                String nextId = (String) connections.get("next");
                blockConnections.computeIfAbsent(blockId, k -> new java.util.ArrayList<>()).add(nextId);
            }
        }
        
        // 블록을 연결 순서대로 정렬
        java.util.List<Map<String, Object>> sortedBlocks = new java.util.ArrayList<>();
        java.util.Set<String> visited = new java.util.HashSet<>();
        java.util.Set<String> allBlockIds = new java.util.HashSet<>();
        for (Map<String, Object> block : blocks) {
            allBlockIds.add((String) block.get("id"));
        }
        
        // 시작 블록 찾기 (다른 블록이 가리키지 않는 블록)
        java.util.Set<String> targetBlocks = new java.util.HashSet<>();
        for (java.util.List<String> children : blockConnections.values()) {
            targetBlocks.addAll(children);
        }
        
        java.util.List<String> startBlocks = new java.util.ArrayList<>();
        for (String blockId : allBlockIds) {
            if (!targetBlocks.contains(blockId)) {
                startBlocks.add(blockId);
            }
        }
        
        // 연결 순서대로 블록 수집 (재귀 함수를 별도 메서드로 분리)
        for (String startId : startBlocks) {
            traverseBlocks(startId, blocks, blockConnections, visited, sortedBlocks);
        }
        
        // 연결되지 않은 블록들 추가
        for (Map<String, Object> block : blocks) {
            String blockId = (String) block.get("id");
            if (!visited.contains(blockId)) {
                sortedBlocks.add(block);
            }
        }
        
        // 실행 순서가 있는 경우 그것을 우선 사용 (연결 정보가 없을 때)
        if (sortedBlocks.isEmpty() || (blockConnections.isEmpty() && blocks.stream().anyMatch(b -> b.get("executionOrder") != null))) {
            sortedBlocks.clear();
            sortedBlocks.addAll(blocks);
            sortedBlocks.sort((a, b) -> {
                Integer orderA = (Integer) a.get("executionOrder");
                Integer orderB = (Integer) b.get("executionOrder");
                if (orderA == null) orderA = 0;
                if (orderB == null) orderB = 0;
                return orderA.compareTo(orderB);
            });
        }
        
        // 스케줄링 블록이 있는지 확인
        boolean hasScheduleBlock = sortedBlocks.stream()
            .anyMatch(b -> {
                String type = (String) b.get("type");
                return "schedule-daily".equals(type) || "schedule-time".equals(type);
            });
        
        // 스케줄링 블록이 있으면 함수 내부 코드를 별도로 저장
        java.util.List<String> functionCodeLines = new java.util.ArrayList<>();
        
        for (Map<String, Object> block : sortedBlocks) {
            String blockType = (String) block.get("type");
            if (blockType == null) continue;
            
            // 스케줄링 블록은 건너뛰고 나중에 처리
            if ("schedule-daily".equals(blockType) || "schedule-time".equals(blockType)) {
                continue;
            }
            
            // 스케줄링 블록이 있으면 함수 내부에, 없으면 일반 코드에 추가
            java.util.List<String> targetCodeLines = hasScheduleBlock ? functionCodeLines : codeLines;
            
            @SuppressWarnings("unchecked")
            Map<String, Object> inputsMap = (Map<String, Object>) block.get("inputs");
            if (inputsMap == null) {
                inputsMap = new java.util.HashMap<>();
            }
            final Map<String, Object> inputs = inputsMap;
            
            // 헬퍼 메서드: inputs에서 값을 안전하게 String으로 변환
            java.util.function.Function<String, String> getInput = (key) -> {
                Object value = inputs.get(key);
                if (value == null) return "";
                return String.valueOf(value);
            };
            
            // targetCodeLines를 사용하여 코드 추가
            
            switch (blockType) {
                case "browser-start":
                    imports.add("import undetected_chromedriver as uc");
                    targetCodeLines.add("# 브라우저 열기 (봇 감지 우회)");
                    if (hasScheduleBlock) {
                        // global 선언은 함수 시작 부분에서만 한 번
                    }
                    targetCodeLines.add("driver = uc.Chrome()");
                    break;
                    
                case "browser-navigate": {
                    String url = getInput.apply("url");
                    if (url.isEmpty()) {
                        url = "https://www.naver.com"; // 기본값
                    }
                    // URL에 프로토콜이 없으면 추가
                    if (!url.startsWith("http://") && !url.startsWith("https://")) {
                        url = "https://" + url;
                    }
                    targetCodeLines.add("# URL 열기: " + url);
                    targetCodeLines.add("driver.get(\"" + url + "\")");
                    imports.add("import time");
                    targetCodeLines.add("time.sleep(2)  # 페이지 로드 대기");
                    break;
                }
                    
                case "browser-click": {
                    String selector = getInput.apply("selector");
                    targetCodeLines.add("# 요소 클릭: " + selector);
                    imports.add("from selenium.webdriver.common.by import By");
                    imports.add("from selenium.webdriver.support.ui import WebDriverWait");
                    imports.add("from selenium.webdriver.support import expected_conditions as EC");
                    imports.add("import time");
                    targetCodeLines.add("wait = WebDriverWait(driver, 10)");
                    // 구글 검색 버튼의 경우 Enter 키 사용이 더 안정적
                    if (selector.contains("input[type='submit']") || selector.contains("button[type='submit']")) {
                        targetCodeLines.add("# 검색 버튼 클릭 대신 Enter 키 사용 (더 안정적)");
                        imports.add("from selenium.webdriver.common.keys import Keys");
                        targetCodeLines.add("# 검색 입력 필드에 Enter 키 전송 (이전 단계의 element 변수 사용)");
                        targetCodeLines.add("element.send_keys(Keys.RETURN)");
                        targetCodeLines.add("time.sleep(3)  # 검색 결과 로드 대기");
                    } else {
                        targetCodeLines.add("element = wait.until(EC.element_to_be_clickable((By.CSS_SELECTOR, \"" + selector + "\")))");
                        targetCodeLines.add("element.click()");
                        targetCodeLines.add("time.sleep(1)  # 클릭 후 대기");
                    }
                    break;
                }
                    
                case "browser-input": {
                    String selector = getInput.apply("selector");
                    String text = getInput.apply("text");
                    targetCodeLines.add("# 텍스트 입력: " + selector + " = \"" + text + "\"");
                    imports.add("from selenium.webdriver.common.by import By");
                    imports.add("from selenium.webdriver.support.ui import WebDriverWait");
                    imports.add("from selenium.webdriver.support import expected_conditions as EC");
                    imports.add("import time");
                    // wait 변수가 이미 선언되었는지 확인
                    if (!targetCodeLines.stream().anyMatch(line -> line.contains("wait = WebDriverWait"))) {
                        targetCodeLines.add("wait = WebDriverWait(driver, 10)");
                    }
                    // 구글 검색 입력 필드의 경우 여러 셀렉터 시도
                    if (selector.contains("input[name='q']") || selector.contains("textarea[name='q']")) {
                        targetCodeLines.add("# 구글 검색 입력 필드 찾기 (여러 셀렉터 시도)");
                        targetCodeLines.add("try:");
                        targetCodeLines.add("    element = wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, \"textarea[name='q']\")))");
                        targetCodeLines.add("except:");
                        targetCodeLines.add("    try:");
                        targetCodeLines.add("        element = wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, \"input[name='q']\")))");
                        targetCodeLines.add("    except:");
                        targetCodeLines.add("        element = wait.until(EC.presence_of_element_located((By.NAME, \"q\")))");
                    } else {
                        targetCodeLines.add("element = wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, \"" + selector + "\")))");
                    }
                    targetCodeLines.add("element.clear()");
                    targetCodeLines.add("element.send_keys(\"" + text + "\")");
                    targetCodeLines.add("time.sleep(1)");
                    break;
                }
                    
                case "browser-wait": {
                    String seconds = getInput.apply("seconds");
                    if (seconds.isEmpty()) seconds = "3";
                    targetCodeLines.add("# 대기: " + seconds + "초");
                    imports.add("import time");
                    targetCodeLines.add("time.sleep(" + seconds + ")");
                    break;
                }
                    
                case "mouse-move": {
                    String x = getInput.apply("x");
                    if (x.isEmpty()) x = "0";
                    String y = getInput.apply("y");
                    if (y.isEmpty()) y = "0";
                    targetCodeLines.add("# 마우스 이동: (" + x + ", " + y + ")");
                    imports.add("import pyautogui");
                    targetCodeLines.add("pyautogui.moveTo(" + x + ", " + y + ")");
                    break;
                }
                    
                case "mouse-click":
                    targetCodeLines.add("# 마우스 클릭");
                    imports.add("import pyautogui");
                    targetCodeLines.add("pyautogui.click()");
                    break;
                    
                case "keyboard-input": {
                    String keys = getInput.apply("keys");
                    targetCodeLines.add("# 키보드 입력: " + keys);
                    imports.add("import pyautogui");
                    targetCodeLines.add("pyautogui.hotkey(*\"" + keys + "\".split('+'))");
                    break;
                }
                    
                case "screenshot": {
                    String filename = getInput.apply("filename");
                    if (filename.isEmpty()) {
                        // 기본 파일명 생성 (타임스탬프 포함)
                        filename = "screenshot_" + System.currentTimeMillis() + ".png";
                    }
                    // 파일명에 확장자가 없으면 추가
                    if (!filename.contains(".")) {
                        filename = filename + ".png";
                    }
                    targetCodeLines.add("# 스크린샷 저장: " + filename);
                    targetCodeLines.add("driver.save_screenshot(\"" + filename + "\")");
                    break;
                }
                    
                case "excel-read": {
                    String path = getInput.apply("path");
                    String sheet = getInput.apply("sheet");
                    if (sheet.isEmpty()) sheet = "Sheet1";
                    String cell = getInput.apply("cell");
                    if (cell.isEmpty()) cell = "A1";
                    targetCodeLines.add("# 엑셀 읽기: " + path + " - " + sheet + "!" + cell);
                    imports.add("import openpyxl");
                    targetCodeLines.add("wb = openpyxl.load_workbook(\"" + path + "\")");
                    targetCodeLines.add("ws = wb[\"" + sheet + "\"]");
                    targetCodeLines.add("value = ws[\"" + cell + "\"].value");
                    break;
                }
                    
                case "excel-write": {
                    String path = getInput.apply("path");
                    String sheet = getInput.apply("sheet");
                    if (sheet.isEmpty()) sheet = "Sheet1";
                    String cell = getInput.apply("cell");
                    if (cell.isEmpty()) cell = "A1";
                    String value = getInput.apply("value");
                    targetCodeLines.add("# 엑셀 쓰기: " + path + " - " + sheet + "!" + cell + " = \"" + value + "\"");
                    imports.add("import openpyxl");
                    targetCodeLines.add("wb = openpyxl.load_workbook(\"" + path + "\")");
                    targetCodeLines.add("ws = wb[\"" + sheet + "\"]");
                    targetCodeLines.add("ws[\"" + cell + "\"] = \"" + value + "\"");
                    targetCodeLines.add("wb.save(\"" + path + "\")");
                    break;
                }
                    
                case "email-send": {
                    String to = getInput.apply("to");
                    String subject = getInput.apply("subject");
                    String body = getInput.apply("body");
                    targetCodeLines.add("# 이메일 발송: " + to);
                    imports.add("import smtplib");
                    imports.add("from email.mime.text import MIMEText");
                    imports.add("from email.mime.multipart import MIMEMultipart");
                    targetCodeLines.add("msg = MIMEMultipart()");
                    targetCodeLines.add("# 이메일 발신자 설정 (실제 사용 시 수정 필요)");
                    targetCodeLines.add("sender_email = \"your-email@example.com\"  # 실제 이메일 주소로 변경하세요");
                    targetCodeLines.add("sender_password = \"your-password\"  # 실제 비밀번호 또는 앱 비밀번호로 변경하세요");
                    targetCodeLines.add("smtp_server = \"smtp.gmail.com\"  # Gmail 사용 시, 다른 서비스는 해당 SMTP 서버로 변경");
                    targetCodeLines.add("smtp_port = 587");
                    targetCodeLines.add("");
                    targetCodeLines.add("msg[\"From\"] = sender_email");
                    targetCodeLines.add("msg[\"To\"] = \"" + to + "\"");
                    targetCodeLines.add("msg[\"Subject\"] = \"" + subject + "\"");
                    targetCodeLines.add("msg.attach(MIMEText(\"" + body.replace("\"", "\\\"") + "\", \"plain\"))");
                    targetCodeLines.add("");
                    targetCodeLines.add("try:");
                    targetCodeLines.add("    server = smtplib.SMTP(smtp_server, smtp_port)");
                    targetCodeLines.add("    server.starttls()");
                    targetCodeLines.add("    server.login(sender_email, sender_password)");
                    targetCodeLines.add("    server.send_message(msg)");
                    targetCodeLines.add("    server.quit()");
                    targetCodeLines.add("    print(f\"이메일이 {to}로 발송되었습니다.\")");
                    targetCodeLines.add("except Exception as e:");
                    targetCodeLines.add("    print(f\"이메일 발송 실패: {e}\")");
                    break;
                }
                    
                case "loop-repeat": {
                    String count = getInput.apply("count");
                    if (count.isEmpty()) count = "5";
                    targetCodeLines.add("# 반복: " + count + "회");
                    targetCodeLines.add("for i in range(" + count + "):");
                    targetCodeLines.add("    # 반복할 코드를 여기에 추가");
                    break;
                }
                    
                case "condition-if": {
                    String condition = getInput.apply("condition");
                    if (condition.isEmpty()) condition = "True";
                    targetCodeLines.add("# 조건문: " + condition);
                    targetCodeLines.add("if " + condition + ":");
                    targetCodeLines.add("    # 조건이 참일 때 실행할 코드");
                    break;
                }
                    
            }
            
            if (!hasScheduleBlock) {
                codeLines.add(""); // 빈 줄 추가
            }
        }
        
        // 스케줄링 블록 처리
        if (hasScheduleBlock) {
            // 스케줄링 블록 찾기
            Map<String, Object> scheduleBlock = sortedBlocks.stream()
                .filter(b -> {
                    String type = (String) b.get("type");
                    return "schedule-daily".equals(type) || "schedule-time".equals(type);
                })
                .findFirst()
                .orElse(null);
            
            if (scheduleBlock != null) {
                String scheduleType = (String) scheduleBlock.get("type");
                @SuppressWarnings("unchecked")
                Map<String, Object> scheduleInputs = (Map<String, Object>) scheduleBlock.get("inputs");
                if (scheduleInputs == null) {
                    scheduleInputs = new java.util.HashMap<>();
                }
                final Map<String, Object> finalScheduleInputs = scheduleInputs;
                
                java.util.function.Function<String, String> getScheduleInput = (key) -> {
                    Object value = finalScheduleInputs.get(key);
                    if (value == null) return "";
                    return String.valueOf(value);
                };
                
                String hour = getScheduleInput.apply("hour");
                if (hour.isEmpty()) hour = "9";
                String minute = getScheduleInput.apply("minute");
                if (minute.isEmpty()) minute = "0";
                
                // 함수 정의 시작
                codeLines.add("def run_task():");
                codeLines.add("    global driver");
                codeLines.add("    try:");
                // 함수 내부 코드를 들여쓰기해서 추가
                for (String line : functionCodeLines) {
                    // 이미 들여쓰기가 있는 경우를 고려
                    if (line.trim().isEmpty()) {
                        codeLines.add("");
                    } else {
                        codeLines.add("        " + line); // try 블록 안이므로 8칸 들여쓰기
                    }
                }
                codeLines.add("    finally:");
                codeLines.add("        # 작업 완료 후 브라우저 종료");
                codeLines.add("        try:");
                codeLines.add("            if driver is not None:");
                codeLines.add("                driver.quit()");
                codeLines.add("                driver = None");
                codeLines.add("        except Exception as e:");
                codeLines.add("            print(f\"브라우저 종료 중 오류: {e}\")");
                codeLines.add("");
                codeLines.add("");
                
                // 스케줄링 설정
                imports.add("import schedule");
                imports.add("import time");
                if ("schedule-daily".equals(scheduleType)) {
                    codeLines.add("# 매일 " + hour + "시 " + minute + "분에 실행");
                    codeLines.add("schedule.every().day.at(\"" + String.format("%02d", Integer.parseInt(hour)) + ":" + String.format("%02d", Integer.parseInt(minute)) + "\").do(run_task)");
                } else {
                    codeLines.add("# " + hour + "시 " + minute + "분에 실행");
                    codeLines.add("schedule.every().day.at(\"" + String.format("%02d", Integer.parseInt(hour)) + ":" + String.format("%02d", Integer.parseInt(minute)) + "\").do(run_task)");
                }
                codeLines.add("");
                codeLines.add("print(f\"스케줄 등록 완료: " + hour + "시 " + minute + "분에 실행\")");
                codeLines.add("print(\"스케줄러가 실행 중입니다. 종료하려면 Ctrl+C를 누르세요.\")");
                codeLines.add("");
                codeLines.add("# 스케줄러 실행");
                codeLines.add("while True:");
                codeLines.add("    schedule.run_pending()");
                codeLines.add("    time.sleep(60)  # 1분마다 확인");
            }
        }
        
        // 최종 파이썬 코드 생성
        java.util.List<String> importLines = new java.util.ArrayList<>(imports);
        java.util.Collections.sort(importLines);
        
        // 중복 제거 및 정리
        java.util.Set<String> uniqueImports = new java.util.LinkedHashSet<>();
        for (String imp : importLines) {
            uniqueImports.add(imp);
        }
        
        // wait 변수 중복 선언 제거
        boolean needsWait = uniqueImports.stream().anyMatch(imp -> imp.contains("WebDriverWait"));
        java.util.List<String> cleanedCodeLines = new java.util.ArrayList<>();
        boolean waitDeclared = false;
        
        for (String line : codeLines) {
            if (line.contains("wait = WebDriverWait")) {
                if (!waitDeclared) {
                    cleanedCodeLines.add(line);
                    waitDeclared = true;
                }
                // 중복 선언은 제거
            } else {
                cleanedCodeLines.add(line);
            }
        }
        
        java.util.List<String> finalCode = new java.util.ArrayList<>();
        finalCode.add("\"\"\"");
        finalCode.add("자동 생성된 파이썬 자동화 스크립트");
        finalCode.add("\"\"\"");
        finalCode.add("");
        finalCode.addAll(uniqueImports);
        finalCode.add("");
        
        // 스케줄링 블록이 있으면 driver를 전역 변수로 선언
        if (hasScheduleBlock) {
            finalCode.add("# 전역 변수 (스케줄링 함수에서 사용)");
            finalCode.add("driver = None");
            finalCode.add("");
        }
        
        // wait 변수가 필요한데 선언되지 않았다면 선언 추가
        if (needsWait && !waitDeclared && !hasScheduleBlock) {
            finalCode.add("wait = WebDriverWait(driver, 10)");
            finalCode.add("");
        }
        
        finalCode.addAll(cleanedCodeLines);
        finalCode.add("");
        // 스케줄링 블록이 없을 때만 브라우저 종료 (스케줄링이면 계속 실행 중이어야 함)
        if (!hasScheduleBlock) {
            finalCode.add("# 브라우저 종료 (driver가 있는 경우)");
            finalCode.add("try:");
            finalCode.add("    if 'driver' in globals() and driver is not None:");
            finalCode.add("        driver.quit()");
            finalCode.add("except Exception as e:");
            finalCode.add("    print(f\"브라우저 종료 중 오류: {e}\")");
        }
        
        return String.join("\n", finalCode);
    }
    
    // 블록 연결 순서대로 순회하는 재귀 메서드
    private void traverseBlocks(String blockId, 
                               java.util.List<Map<String, Object>> blocks,
                               java.util.Map<String, java.util.List<String>> blockConnections,
                               java.util.Set<String> visited,
                               java.util.List<Map<String, Object>> sortedBlocks) {
        if (visited.contains(blockId)) return;
        visited.add(blockId);
        
        Map<String, Object> block = blocks.stream()
            .filter(b -> blockId.equals(b.get("id")))
            .findFirst()
            .orElse(null);
        if (block != null) {
            sortedBlocks.add(block);
            java.util.List<String> children = blockConnections.get(blockId);
            if (children != null) {
                for (String childId : children) {
                    traverseBlocks(childId, blocks, blockConnections, visited, sortedBlocks);
                }
            }
        }
    }
}

