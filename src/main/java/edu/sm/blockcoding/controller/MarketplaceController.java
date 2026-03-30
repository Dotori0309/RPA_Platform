package edu.sm.blockcoding.controller;

import edu.sm.blockcoding.dto.*;
import edu.sm.blockcoding.service.MarketplaceService;
import jakarta.servlet.http.HttpSession;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

@Slf4j
@Controller
@RequestMapping("/marketplace")
@RequiredArgsConstructor
public class MarketplaceController {

    private final MarketplaceService marketplaceService;
    private final edu.sm.blockcoding.service.FileStorageService fileStorageService;
    private final edu.sm.blockcoding.service.CommunityService communityService;

    @GetMapping("/test")
    public String test(Model model) {
        model.addAttribute("message", "테스트 성공!");
        return "test";
    }

    @GetMapping("/json-to-code")
    public String jsonToCode(HttpSession session, Model model) {
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        model.addAttribute("loginUser", loginUser);
        return "marketplace/json-to-code";
    }

    @GetMapping({"", "/"})
    public String feed(
            @RequestParam(value = "category", required = false) String category,
            @RequestParam(value = "search", required = false) String searchQuery,
            @RequestParam(value = "sort", defaultValue = "latest") String sortBy,
            @RequestParam(value = "page", defaultValue = "0") int page,
            HttpSession session,
            Model model) {
        
        // 현재 사용자 ID 가져오기
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        Long currentUserId = (loginUser != null) ? loginUser.getUserId() : null;
        
        // 카테고리 목록
        List<CategoryDTO> categories = marketplaceService.getCategories();
        
        int size = 20; // 페이지당 항목 수
        
        // 템플릿 목록
        List<TemplateDTO> templates = marketplaceService.getTemplates(category, searchQuery, sortBy, page, size, currentUserId);
        
        // 총 템플릿 개수 (페이징용)
        long totalCount = marketplaceService.getTemplateCount(category, searchQuery);
        int totalPages = (int) Math.ceil((double) totalCount / size);
        
        // 트렌딩 토픽 (더미 데이터 - 추후 구현)
        List<TrendingTopicDTO> trendingTopics = getMockTrendingTopics();
        
        // 통계 조회
        java.util.Map<String, Object> statistics = marketplaceService.getStatistics();
        
        log.info("Feed page loaded: category={}, search={}, sort={}, page={}, totalCount={}, totalPages={}", 
                category, searchQuery, sortBy, page, totalCount, totalPages);
        
        model.addAttribute("categories", categories);
        model.addAttribute("products", templates); // JSP에서 products로 사용
        model.addAttribute("trendingTopics", trendingTopics);
        model.addAttribute("currentCategory", category);
        model.addAttribute("currentSearch", searchQuery);
        model.addAttribute("currentSort", sortBy);
        model.addAttribute("loginUser", loginUser);
        model.addAttribute("statistics", statistics);
        
        // 페이징 정보
        model.addAttribute("currentPage", page);
        model.addAttribute("totalPages", totalPages);
        model.addAttribute("totalCount", totalCount);
        model.addAttribute("pageSize", size);
        model.addAttribute("hasNext", page < totalPages - 1);
        model.addAttribute("hasPrev", page > 0);
        
        return "marketplace/feed";
    }

    @GetMapping("/new")
    public String newPost(
            @RequestParam(value = "templateId", required = false) Long templateId,
            HttpSession session,
            Model model) {
        // 로그인 확인
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "redirect:/login";
        }
        
        List<CategoryDTO> categories = marketplaceService.getCategories();
        model.addAttribute("categories", categories);
        model.addAttribute("loginUser", loginUser);
        
        // templateId가 있으면 기존 템플릿 정보 로드
        if (templateId != null) {
            log.info("Loading template for editing: templateId={}, userId={}", templateId, loginUser.getUserId());
            java.util.Optional<TemplateDTO> templateOpt = 
                    marketplaceService.getTemplateById(templateId, loginUser.getUserId());
            if (templateOpt.isPresent()) {
                TemplateDTO template = templateOpt.get();
                log.info("Template loaded: templateId={}, title={}, userId={}, templateUserId={}", 
                        template.getTemplateId(), template.getTitle(), loginUser.getUserId(), template.getUserId());
                // 권한 확인
                if (template.getUserId().equals(loginUser.getUserId())) {
                    model.addAttribute("editTemplate", template);
                    log.info("Template added to model as editTemplate");
                } else {
                    log.warn("User {} does not have permission to edit template {}", loginUser.getUserId(), templateId);
                }
            } else {
                log.warn("Template not found: templateId={}", templateId);
            }
        }
        
        return "marketplace/new";
    }

    @PostMapping("/post")
    public String createPost(
            @RequestParam("title") String title,
            @RequestParam("description") String description,
            @RequestParam(value = "categoryId", required = false) Long categoryId,
            @RequestParam(value = "price", defaultValue = "0") BigDecimal price,
            @RequestParam(value = "status", defaultValue = "판매중") String status,
            @RequestParam(value = "tags", required = false) String tags,
            @RequestParam(value = "thumbnail", required = false) org.springframework.web.multipart.MultipartFile thumbnail,
            @RequestParam(value = "templateFiles", required = false) org.springframework.web.multipart.MultipartFile[] templateFiles,
            @RequestParam(value = "templateId", required = false) String templateIdStr,
            HttpSession session) {
        
        // 로그인 확인
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "redirect:/login";
        }
        
        // templateId 파싱
        Long templateId = null;
        if (templateIdStr != null && !templateIdStr.trim().isEmpty()) {
            try {
                templateId = Long.parseLong(templateIdStr.trim());
                log.info("Template update requested for templateId: {}", templateId);
            } catch (NumberFormatException e) {
                log.warn("Invalid templateId format: {}", templateIdStr);
            }
        } else {
            log.info("No templateId provided, creating new template");
        }
        
        // templateId가 있으면 업데이트, 없으면 새로 생성
        if (templateId != null) {
            // 기존 템플릿 조회
            java.util.Optional<TemplateDTO> existingOpt = marketplaceService.getTemplateById(templateId, loginUser.getUserId());
            if (existingOpt.isEmpty() || !existingOpt.get().getUserId().equals(loginUser.getUserId())) {
                return "redirect:/marketplace/my?error=템플릿을 찾을 수 없거나 권한이 없습니다";
            }
            
            TemplateDTO template = existingOpt.get();
            // 기존 blocks_data 유지 (중요!)
            String existingBlocksData = template.getBlocksData();
            
            template.setTitle(title);
            template.setDescription(description);
            template.setCategoryId(categoryId);
            template.setPrice(price);
            template.setStatus(status);
            // blocks_data 유지
            template.setBlocksData(existingBlocksData);
            
            if (tags != null && !tags.trim().isEmpty()) {
                template.setTags(Arrays.asList(tags.split(",")));
            }
            
            // 파일 리스트 준비
            List<org.springframework.web.multipart.MultipartFile> thumbnailList = new ArrayList<>();
            if (thumbnail != null && !thumbnail.isEmpty()) {
                thumbnailList.add(thumbnail);
            }
            
            List<org.springframework.web.multipart.MultipartFile> templateFileList = new ArrayList<>();
            if (templateFiles != null) {
                templateFileList = Arrays.asList(templateFiles);
            }
            
            marketplaceService.updateTemplateWithFiles(template, loginUser.getUserId(), thumbnailList, templateFileList);
            
            // 세션에 성공 메시지 저장 (URL 인코딩 문제 방지)
            session.setAttribute("successMessage", "템플릿이 게시되었습니다");
            return "redirect:/marketplace/my";
        } else {
            // 새 템플릿 생성
            TemplateDTO template = new TemplateDTO();
            template.setTitle(title);
            template.setDescription(description);
            template.setCategoryId(categoryId);
            template.setPrice(price);
            template.setStatus(status);
            
            if (tags != null && !tags.trim().isEmpty()) {
                template.setTags(Arrays.asList(tags.split(",")));
            }
            
            // 파일 리스트 준비
            List<org.springframework.web.multipart.MultipartFile> thumbnailList = new ArrayList<>();
            if (thumbnail != null && !thumbnail.isEmpty()) {
                thumbnailList.add(thumbnail);
            }
            
            List<org.springframework.web.multipart.MultipartFile> templateFileList = new ArrayList<>();
            if (templateFiles != null) {
                templateFileList = Arrays.asList(templateFiles);
            }
            
            Long newTemplateId = marketplaceService.createTemplate(template, loginUser.getUserId(), thumbnailList, templateFileList);
            
            return "redirect:/marketplace/post/" + newTemplateId;
        }
    }

    @GetMapping("/post/{id}")
    public String postDetail(
            @PathVariable("id") Long id,
            @RequestParam(value = "reviewed", required = false) String reviewed,
            HttpSession session,
            Model model) {
        
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        Long currentUserId = (loginUser != null) ? loginUser.getUserId() : null;
        
        // 템플릿 상세 조회
        java.util.Optional<TemplateDTO> templateOpt = marketplaceService.getTemplateById(id, currentUserId);
        if (templateOpt.isEmpty()) {
            return "redirect:/marketplace";
        }
        
        TemplateDTO template = templateOpt.get();
        
        // 댓글 목록
        List<TemplateCommentDTO> comments = marketplaceService.getComments(id, currentUserId);
        
        // 리뷰 목록
        List<TemplateReviewDTO> reviews = marketplaceService.getReviews(id, currentUserId);
        
        // 에러 메시지 확인
        String errorMessage = (String) session.getAttribute("errorMessage");
        if (errorMessage != null) {
            model.addAttribute("errorMessage", errorMessage);
            session.removeAttribute("errorMessage");
        }
        
        if (reviewed != null) {
            model.addAttribute("successMessage", "리뷰가 작성되었습니다.");
        }
        
        model.addAttribute("template", template);
        model.addAttribute("post", template); // JSP에서 post로도 사용
        model.addAttribute("comments", comments);
        model.addAttribute("reviews", reviews);
        model.addAttribute("loginUser", loginUser);
        
        return "marketplace/post-detail";
    }

    @PostMapping("/post/{id}/comment")
    public String addComment(
            @PathVariable("id") Long id,
            @RequestParam("content") String content,
            @RequestParam(value = "parentCommentId", required = false) Long parentCommentId,
            HttpSession session) {
        
        // 로그인 확인
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "redirect:/login";
        }
        
        TemplateCommentDTO comment = new TemplateCommentDTO();
        comment.setTemplateId(id);
        comment.setContent(content);
        comment.setParentCommentId(parentCommentId);
        
        marketplaceService.createComment(comment, loginUser.getUserId());
        
        return "redirect:/marketplace/post/" + id;
    }

    @PostMapping("/post/{id}/like")
    @ResponseBody
    public String toggleLike(@PathVariable("id") Long id, HttpSession session) {
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "{\"success\": false, \"message\": \"로그인이 필요합니다.\"}";
        }
        
        boolean isLiked = marketplaceService.toggleLike(id, loginUser.getUserId());
        return "{\"success\": true, \"isLiked\": " + isLiked + "}";
    }

    @PostMapping("/post/{id}/bookmark")
    @ResponseBody
    public String toggleBookmark(@PathVariable("id") Long id, HttpSession session) {
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "{\"success\": false, \"message\": \"로그인이 필요합니다.\"}";
        }
        
        boolean isBookmarked = marketplaceService.toggleBookmark(id, loginUser.getUserId());
        return "{\"success\": true, \"isBookmarked\": " + isBookmarked + "}";
    }

    @PostMapping("/post/{id}/purchase")
    public String purchaseTemplate(
            @PathVariable("id") Long id,
            @RequestParam(value = "paymentMethod", defaultValue = "CARD") String paymentMethod,
            HttpSession session) {
        
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "redirect:/login";
        }
        
        try {
            marketplaceService.purchaseTemplate(id, loginUser.getUserId(), paymentMethod);
            return "redirect:/marketplace/post/" + id + "?purchased=true";
        } catch (RuntimeException e) {
            return "redirect:/marketplace/post/" + id + "?error=" + e.getMessage();
        }
    }

    @GetMapping("/profile")
    public String myProfile(HttpSession session) {
        // 로그인 확인
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "redirect:/login";
        }
        
        // username이 있으면 username으로, 없으면 userId로 프로필 페이지로 리다이렉트
        if (loginUser.getUsername() != null && !loginUser.getUsername().isEmpty()) {
            return "redirect:/marketplace/user/" + loginUser.getUsername();
        } else {
            // username이 없으면 userId를 사용 (임시로)
            return "redirect:/marketplace/user/user" + loginUser.getUserId();
        }
    }

    @GetMapping("/user/{username}")
    public String userProfile(
            @PathVariable("username") String username,
            HttpSession session,
            Model model) {
        
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        Long currentUserId = (loginUser != null) ? loginUser.getUserId() : null;
        
        // username이 "user{userId}" 형식인 경우 userId로 조회
        UserAccountDTO user;
        if (username.startsWith("user") && username.length() > 4) {
            try {
                Long userId = Long.parseLong(username.substring(4));
                java.util.Optional<UserAccountDTO> userOpt = marketplaceService.getUserById(userId);
                if (userOpt.isEmpty()) {
                    return "redirect:/marketplace";
                }
                user = userOpt.get();
            } catch (NumberFormatException e) {
                // username으로 조회 시도
                java.util.Optional<UserAccountDTO> userOpt = marketplaceService.getUserProfile(username);
                if (userOpt.isEmpty()) {
                    return "redirect:/marketplace";
                }
                user = userOpt.get();
            }
        } else {
            // 일반 username으로 조회
            java.util.Optional<UserAccountDTO> userOpt = marketplaceService.getUserProfile(username);
            if (userOpt.isEmpty()) {
                return "redirect:/marketplace";
            }
            user = userOpt.get();
        }
        
        // 사용자 템플릿 목록
        List<TemplateDTO> userTemplates = marketplaceService.getUserTemplates(user.getUserId(), currentUserId);
        
        // 북마크한 템플릿 목록 (본인 프로필일 때만)
        List<TemplateDTO> bookmarkedTemplates = new ArrayList<>();
        // 좋아요한 템플릿 목록 (본인 프로필일 때만)
        List<TemplateDTO> likedTemplates = new ArrayList<>();
        // 커뮤니티 게시글 목록 (미디어 탭용)
        List<edu.sm.blockcoding.dto.CommunityPostDTO> communityPosts = new ArrayList<>();
        if (loginUser != null && loginUser.getUserId().equals(user.getUserId())) {
            bookmarkedTemplates = marketplaceService.getBookmarkedTemplates(user.getUserId(), currentUserId);
            likedTemplates = marketplaceService.getLikedTemplates(user.getUserId(), currentUserId);
            communityPosts = communityService.getUserPosts(user.getUserId(), currentUserId);
        }
        
        model.addAttribute("user", user);
        model.addAttribute("userPosts", userTemplates); // JSP에서 userPosts로 사용
        model.addAttribute("bookmarkedTemplates", bookmarkedTemplates); // 북마크 목록
        model.addAttribute("likedTemplates", likedTemplates); // 좋아요 목록
        model.addAttribute("communityPosts", communityPosts); // 커뮤니티 게시글 목록 (미디어 탭)
        model.addAttribute("loginUser", loginUser);
        
        return "marketplace/user-profile";
    }

    @GetMapping("/profile/edit")
    public String editProfileForm(HttpSession session, Model model) {
        // 로그인 확인
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "redirect:/login";
        }
        
        // 최신 사용자 정보 조회 (세션의 사용자 정보를 최신화)
        java.util.Optional<UserAccountDTO> userOpt = marketplaceService.getUserById(loginUser.getUserId());
        if (userOpt.isEmpty()) {
            return "redirect:/marketplace";
        }
        
        UserAccountDTO updatedUser = userOpt.get();
        // 세션도 최신 정보로 업데이트
        session.setAttribute("loginUser", updatedUser);
        
        model.addAttribute("user", updatedUser);
        model.addAttribute("loginUser", updatedUser);
        
        return "marketplace/edit-profile";
    }

    @PostMapping("/profile/edit")
    public String updateProfile(
            @RequestParam(value = "displayName", required = false) String displayName,
            @RequestParam(value = "bio", required = false) String bio,
            @RequestParam(value = "avatar", required = false) org.springframework.web.multipart.MultipartFile avatar,
            @RequestParam(value = "website", required = false) String website,
            @RequestParam(value = "location", required = false) String location,
            @RequestParam(value = "username", required = false) String username,
            HttpSession session) {
        
        // 로그인 확인
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "redirect:/login";
        }
        
        try {
            String avatarUrl = null;
            if (avatar != null && !avatar.isEmpty()) {
                try {
                    avatarUrl = fileStorageService.storeFile(avatar, "avatars");
                } catch (java.io.IOException e) {
                    session.setAttribute("errorMessage", "파일 업로드 중 오류가 발생했습니다.");
                    return "redirect:/marketplace/profile/edit";
                }
            } else {
                // 기존 avatarUrl 유지
                java.util.Optional<UserAccountDTO> userOpt = marketplaceService.getUserById(loginUser.getUserId());
                if (userOpt.isPresent()) {
                    avatarUrl = userOpt.get().getAvatarUrl();
                }
            }
            
            marketplaceService.updateUserProfile(
                loginUser.getUserId(),
                displayName,
                bio,
                avatarUrl,
                website,
                location,
                username
            );
            
            // 세션 업데이트
            java.util.Optional<UserAccountDTO> updatedUserOpt = marketplaceService.getUserById(loginUser.getUserId());
            if (updatedUserOpt.isPresent()) {
                session.setAttribute("loginUser", updatedUserOpt.get());
            }
            
            return "redirect:/marketplace/profile";
        } catch (IllegalStateException e) {
            session.setAttribute("errorMessage", e.getMessage());
            return "redirect:/marketplace/profile/edit";
        }
    }

    @GetMapping("/my")
    public String myTemplates(
            @RequestParam(value = "status", required = false) String status,
            @RequestParam(value = "sort", defaultValue = "latest") String sortBy,
            HttpSession session,
            Model model) {
        
        // 로그인 확인
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "redirect:/login";
        }
        
        // 내 템플릿 목록 조회
        List<TemplateDTO> myTemplates = marketplaceService.getMyTemplates(loginUser.getUserId(), status, sortBy);
        
        // 통계 계산
        int totalDownloads = myTemplates.stream().mapToInt(t -> t.getDownloadCount() != null ? t.getDownloadCount() : 0).sum();
        int totalLikes = myTemplates.stream().mapToInt(t -> t.getLikeCount() != null ? t.getLikeCount() : 0).sum();
        
        model.addAttribute("myTemplates", myTemplates);
        model.addAttribute("totalDownloads", totalDownloads);
        model.addAttribute("totalLikes", totalLikes);
        model.addAttribute("loginUser", loginUser);
        
        return "marketplace/my-templates";
    }

    @GetMapping("/post/{id}/edit")
    public String editTemplate(
            @PathVariable("id") Long id,
            HttpSession session,
            Model model) {
        
        // 로그인 확인
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "redirect:/login";
        }
        
        // 템플릿 조회
        java.util.Optional<TemplateDTO> templateOpt = marketplaceService.getTemplateById(id, loginUser.getUserId());
        if (templateOpt.isEmpty()) {
            return "redirect:/marketplace";
        }
        
        TemplateDTO template = templateOpt.get();
        
        // 권한 확인 (본인 또는 관리자)
        if (!template.getUserId().equals(loginUser.getUserId()) && !"ADMIN".equals(loginUser.getRole())) {
            return "redirect:/marketplace/post/" + id + "?error=수정 권한이 없습니다";
        }
        
        // 카테고리 목록
        List<CategoryDTO> categories = marketplaceService.getCategories();
        
        model.addAttribute("template", template);
        model.addAttribute("categories", categories);
        model.addAttribute("loginUser", loginUser);
        
        return "marketplace/edit-template";
    }

    @PostMapping("/post/{id}/publish")
    public String publishTemplate(
            @PathVariable("id") Long id,
            HttpSession session) {
        
        // 로그인 확인
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "redirect:/login";
        }
        
        // 템플릿 조회
        java.util.Optional<TemplateDTO> templateOpt = marketplaceService.getTemplateById(id, loginUser.getUserId());
        if (templateOpt.isEmpty()) {
            return "redirect:/marketplace/my?error=템플릿을 찾을 수 없습니다";
        }
        
        TemplateDTO template = templateOpt.get();
        
        // 권한 확인
        if (!template.getUserId().equals(loginUser.getUserId())) {
            return "redirect:/marketplace/my?error=권한이 없습니다";
        }
        
        // 상태를 판매중으로 변경
        template.setStatus("판매중");
        marketplaceService.updateTemplate(template, loginUser.getUserId());
        
        return "redirect:/marketplace/my?success=템플릿이 등록되었습니다";
    }

    @PostMapping("/post/{id}/edit")
    public String updateTemplate(
            @PathVariable("id") Long id,
            @RequestParam("title") String title,
            @RequestParam("description") String description,
            @RequestParam(value = "categoryId", required = false) Long categoryId,
            @RequestParam(value = "price", defaultValue = "0") BigDecimal price,
            @RequestParam(value = "status", defaultValue = "판매중") String status,
            @RequestParam(value = "tags", required = false) String tags,
            @RequestParam(value = "thumbnail", required = false) org.springframework.web.multipart.MultipartFile thumbnail,
            HttpSession session) {
        
        // 로그인 확인
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "redirect:/login";
        }
        
        // 기존 템플릿 조회 (blocks_data 유지용)
        java.util.Optional<TemplateDTO> existingOpt = marketplaceService.getTemplateById(id, loginUser.getUserId());
        if (existingOpt.isEmpty()) {
            return "redirect:/marketplace/post/" + id + "/edit?error=템플릿을 찾을 수 없습니다";
        }
        
        TemplateDTO existing = existingOpt.get();
        // 권한 확인
        if (!existing.getUserId().equals(loginUser.getUserId()) && !"ADMIN".equals(loginUser.getRole())) {
            return "redirect:/marketplace/post/" + id + "/edit?error=수정 권한이 없습니다";
        }
        
        TemplateDTO template = new TemplateDTO();
        template.setTemplateId(id);
        template.setTitle(title);
        template.setDescription(description);
        template.setCategoryId(categoryId);
        template.setPrice(price);
        template.setStatus(status);
        // blocks_data 유지 (중요!)
        template.setBlocksData(existing.getBlocksData());
        
        // 썸네일 파일 업로드
        if (thumbnail != null && !thumbnail.isEmpty()) {
            try {
                String thumbnailUrl = marketplaceService.uploadThumbnail(thumbnail);
                template.setThumbnailUrl(thumbnailUrl);
            } catch (Exception e) {
                log.error("Thumbnail upload failed for template {}", id, e);
                return "redirect:/marketplace/post/" + id + "/edit?error=썸네일 업로드 실패";
            }
        } else {
            // 기존 썸네일 유지
            template.setThumbnailUrl(existing.getThumbnailUrl());
        }
        
        if (tags != null && !tags.trim().isEmpty()) {
            template.setTags(Arrays.asList(tags.split(",")));
        } else {
            template.setTags(new ArrayList<>());
        }
        
        try {
            marketplaceService.updateTemplate(template, loginUser.getUserId());
            return "redirect:/marketplace/post/" + id;
        } catch (RuntimeException e) {
            log.error("Template update failed for template {}", id, e);
            return "redirect:/marketplace/post/" + id + "/edit?error=" + e.getMessage();
        }
    }

    @DeleteMapping("/post/{id}")
    @ResponseBody
    public String deleteTemplate(
            @PathVariable("id") Long id,
            HttpSession session) {
        
        // 로그인 확인
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "{\"success\": false, \"message\": \"로그인이 필요합니다.\"}";
        }
        
        try {
            marketplaceService.deleteTemplate(id, loginUser.getUserId());
            return "{\"success\": true}";
        } catch (RuntimeException e) {
            return "{\"success\": false, \"message\": \"" + e.getMessage() + "\"}";
        }
    }

    @GetMapping("/post/{id}/download")
    public void downloadTemplate(
            @PathVariable("id") Long id,
            HttpSession session,
            jakarta.servlet.http.HttpServletResponse response) throws java.io.IOException {
        
        // 로그인 확인
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            response.sendError(jakarta.servlet.http.HttpServletResponse.SC_UNAUTHORIZED, "로그인이 필요합니다.");
            return;
        }
        
        try {
            // 템플릿 조회 (권한 확인 전에 먼저 조회)
            java.util.Optional<TemplateDTO> templateOpt = marketplaceService.getTemplateById(id, loginUser.getUserId());
            if (templateOpt.isEmpty()) {
                response.sendError(jakarta.servlet.http.HttpServletResponse.SC_NOT_FOUND, "템플릿을 찾을 수 없습니다.");
                return;
            }
            
            TemplateDTO template = templateOpt.get();
            
            // 다운로드 권한 확인 및 카운트 증가
            try {
                marketplaceService.downloadTemplate(id, loginUser.getUserId());
            } catch (RuntimeException e) {
                // 권한 오류는 무시하고 계속 진행 (무료 템플릿인 경우)
                // 로그만 남기고 계속 진행
                java.util.logging.Logger.getLogger(getClass().getName()).warning("Download permission check failed: " + e.getMessage());
            }
            
            // 블록 데이터를 JSON으로 변환하여 다운로드
            String blocksJson = template.getBlocksData();
            if (blocksJson == null || blocksJson.isEmpty()) {
                response.sendError(jakarta.servlet.http.HttpServletResponse.SC_BAD_REQUEST, "템플릿 데이터가 없습니다.");
                return;
            }
            
            // 파일명 생성 (특수문자 제거)
            String title = template.getTitle();
            if (title == null || title.trim().isEmpty()) {
                title = "template_" + id;
            }
            String filename = title.replaceAll("[^a-zA-Z0-9가-힣\\s]", "").trim();
            if (filename.isEmpty()) {
                filename = "template_" + id;
            }
            
            // 파일 다운로드 응답 설정
            response.setContentType("application/json; charset=UTF-8");
            String encodedFilename = java.net.URLEncoder.encode(filename, "UTF-8").replace("+", "%20");
            response.setHeader("Content-Disposition", "attachment; filename*=UTF-8''" + encodedFilename + ".json");
            response.setCharacterEncoding("UTF-8");
            
            // JSON 데이터를 응답에 작성
            java.io.PrintWriter writer = response.getWriter();
            writer.write(blocksJson);
            writer.flush();
            writer.close();
        } catch (RuntimeException e) {
            response.sendError(jakarta.servlet.http.HttpServletResponse.SC_BAD_REQUEST, e.getMessage());
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).severe("Download error: " + e.getMessage());
            e.printStackTrace();
            response.sendError(jakarta.servlet.http.HttpServletResponse.SC_INTERNAL_SERVER_ERROR, 
                    "다운로드 중 오류가 발생했습니다: " + e.getMessage());
        }
    }

    @PostMapping("/post/{id}/comment/{commentId}/like")
    @ResponseBody
    public String toggleCommentLike(
            @PathVariable("id") Long id,
            @PathVariable("commentId") Long commentId,
            HttpSession session) {
        
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "{\"success\": false, \"message\": \"로그인이 필요합니다.\"}";
        }
        
        boolean isLiked = marketplaceService.toggleCommentLike(commentId, loginUser.getUserId());
        return "{\"success\": true, \"isLiked\": " + isLiked + "}";
    }

    @PostMapping("/post/{id}/review")
    public String createReview(
            @PathVariable("id") Long id,
            @RequestParam("rating") int rating,
            @RequestParam("content") String content,
            HttpSession session,
            Model model) {
        
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "redirect:/login";
        }
        
        TemplateReviewDTO review = new TemplateReviewDTO();
        review.setTemplateId(id);
        review.setRating(rating);
        review.setContent(content);
        
        try {
            marketplaceService.createReview(review, loginUser.getUserId());
            return "redirect:/marketplace/post/" + id + "?reviewed=true";
        } catch (RuntimeException e) {
            // 에러 메시지를 세션에 저장하여 전달
            session.setAttribute("errorMessage", e.getMessage());
            return "redirect:/marketplace/post/" + id;
        }
    }

    @PostMapping("/post/{id}/review/{reviewId}/delete")
    public String deleteReview(
            @PathVariable("id") Long id,
            @PathVariable("reviewId") Long reviewId,
            HttpSession session) {
        
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "redirect:/login";
        }
        
        try {
            marketplaceService.deleteReview(reviewId, loginUser.getUserId());
            return "redirect:/marketplace/post/" + id;
        } catch (RuntimeException e) {
            return "redirect:/marketplace/post/" + id + "?error=" + e.getMessage();
        }
    }

    @PostMapping("/report")
    public String createReport(
            @RequestParam("reportType") String reportType,
            @RequestParam("targetId") Long targetId,
            @RequestParam("reason") String reason,
            @RequestParam(value = "description", required = false) String description,
            HttpSession session) {
        
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "redirect:/login";
        }
        
        ReportDTO report = new ReportDTO();
        report.setReportType(reportType);
        report.setTargetId(targetId);
        report.setReason(reason);
        report.setDescription(description);
        
        try {
            marketplaceService.createReport(report, loginUser.getUserId());
            return "redirect:/marketplace?reported=true";
        } catch (RuntimeException e) {
            return "redirect:/marketplace?error=" + e.getMessage();
        }
    }

    // Mock data methods (트렌딩 토픽 등 일부 더미 데이터)
    private List<TrendingTopicDTO> getMockTrendingTopics() {
        List<TrendingTopicDTO> topics = new ArrayList<>();

        topics.add(new TrendingTopicDTO("워크플로 팁", 1234, "+12%"));
        topics.add(new TrendingTopicDTO("자동화 핵심 노하우", 892, "+8%"));
        topics.add(new TrendingTopicDTO("블록 코딩", 756, "+15%"));
        topics.add(new TrendingTopicDTO("AI 연동", 654, "+23%"));
        topics.add(new TrendingTopicDTO("업무 생산성", 543, "+5%"));

        return topics;
    }

    // ========== 커뮤니티 관련 엔드포인트 ==========
    
    @GetMapping("/community")
    public String communityFeed(
            @RequestParam(value = "search", required = false) String searchQuery,
            @RequestParam(value = "sort", defaultValue = "latest") String sortBy,
            @RequestParam(value = "page", defaultValue = "0") int page,
            HttpSession session,
            Model model) {
        
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        Long currentUserId = (loginUser != null) ? loginUser.getUserId() : null;
        
        List<edu.sm.blockcoding.dto.CommunityPostDTO> posts = 
            communityService.getPosts(searchQuery, sortBy, page, 20, currentUserId);
        
        model.addAttribute("posts", posts);
        model.addAttribute("currentSearch", searchQuery);
        model.addAttribute("currentSort", sortBy);
        model.addAttribute("loginUser", loginUser);
        
        return "marketplace/community/feed";
    }

    @GetMapping("/community/new")
    public String newCommunityPost(HttpSession session, Model model) {
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "redirect:/login";
        }
        
        model.addAttribute("loginUser", loginUser);
        return "marketplace/community/new";
    }

    @PostMapping("/community/post")
    public String createCommunityPost(
            @RequestParam("title") String title,
            @RequestParam("content") String content,
            @RequestParam(value = "image", required = false) org.springframework.web.multipart.MultipartFile image,
            HttpSession session) {
        
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "redirect:/login";
        }
        
        try {
            edu.sm.blockcoding.dto.CommunityPostDTO post = new edu.sm.blockcoding.dto.CommunityPostDTO();
            post.setTitle(title);
            post.setContent(content);
            
            if (image != null && !image.isEmpty()) {
                try {
                    String imageUrl = fileStorageService.storeFile(image, "community");
                    post.setImageUrl(imageUrl);
                } catch (java.io.IOException e) {
                    session.setAttribute("errorMessage", "이미지 업로드 중 오류가 발생했습니다.");
                    return "redirect:/marketplace/community/new";
                }
            }
            
            Long postId = communityService.createPost(post, loginUser.getUserId());
            return "redirect:/marketplace/community/post/" + postId;
        } catch (Exception e) {
            session.setAttribute("errorMessage", "게시글 작성 중 오류가 발생했습니다.");
            return "redirect:/marketplace/community/new";
        }
    }

    @GetMapping("/community/post/{id}")
    public String communityPostDetail(
            @PathVariable("id") Long id,
            HttpSession session,
            Model model) {
        
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        Long currentUserId = (loginUser != null) ? loginUser.getUserId() : null;
        
        java.util.Optional<edu.sm.blockcoding.dto.CommunityPostDTO> postOpt = 
            communityService.getPostById(id, currentUserId);
        
        if (postOpt.isEmpty()) {
            return "redirect:/marketplace/community";
        }
        
        List<edu.sm.blockcoding.dto.CommunityCommentDTO> comments = 
            communityService.getComments(id, currentUserId);
        
        model.addAttribute("post", postOpt.get());
        model.addAttribute("comments", comments);
        model.addAttribute("loginUser", loginUser);
        
        return "marketplace/community/post-detail";
    }

    @PostMapping("/community/post/{id}/like")
    @ResponseBody
    public String toggleCommunityPostLike(@PathVariable("id") Long id, HttpSession session) {
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "{\"success\": false, \"message\": \"로그인이 필요합니다.\"}";
        }
        
        boolean isLiked = communityService.togglePostLike(id, loginUser.getUserId());
        return "{\"success\": true, \"isLiked\": " + isLiked + "}";
    }

    @PostMapping("/community/post/{id}/comment")
    public String addCommunityComment(
            @PathVariable("id") Long id,
            @RequestParam("content") String content,
            @RequestParam(value = "parentCommentId", required = false) Long parentCommentId,
            HttpSession session) {
        
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "redirect:/login";
        }
        
        edu.sm.blockcoding.dto.CommunityCommentDTO comment = new edu.sm.blockcoding.dto.CommunityCommentDTO();
        comment.setPostId(id);
        comment.setContent(content);
        comment.setParentCommentId(parentCommentId);
        
        communityService.createComment(comment, loginUser.getUserId());
        
        return "redirect:/marketplace/community/post/" + id;
    }

    @PostMapping("/community/comment/{id}/like")
    @ResponseBody
    public String toggleCommunityCommentLike(@PathVariable("id") Long id, HttpSession session) {
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return "{\"success\": false, \"message\": \"로그인이 필요합니다.\"}";
        }
        
        boolean isLiked = communityService.toggleCommentLike(id, loginUser.getUserId());
        return "{\"success\": true, \"isLiked\": " + isLiked + "}";
    }
}

