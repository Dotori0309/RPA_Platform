package edu.sm.blockcoding.service;

import edu.sm.blockcoding.dto.*;
import edu.sm.blockcoding.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
public class CommunityService {

    private final CommunityPostRepository communityPostRepository;
    private final CommunityPostLikeRepository communityPostLikeRepository;
    private final CommunityCommentRepository communityCommentRepository;
    private final CommunityCommentLikeRepository communityCommentLikeRepository;
    private final UserAccountRepository userAccountRepository;
    private final FileStorageService fileStorageService;

    public CommunityService(
            CommunityPostRepository communityPostRepository,
            CommunityPostLikeRepository communityPostLikeRepository,
            CommunityCommentRepository communityCommentRepository,
            CommunityCommentLikeRepository communityCommentLikeRepository,
            UserAccountRepository userAccountRepository,
            FileStorageService fileStorageService) {
        this.communityPostRepository = communityPostRepository;
        this.communityPostLikeRepository = communityPostLikeRepository;
        this.communityCommentRepository = communityCommentRepository;
        this.communityCommentLikeRepository = communityCommentLikeRepository;
        this.userAccountRepository = userAccountRepository;
        this.fileStorageService = fileStorageService;
    }

    public List<CommunityPostDTO> getPosts(String searchQuery, String sortBy, int page, int size, Long currentUserId) {
        List<CommunityPostDTO> posts = communityPostRepository.findAll(searchQuery, sortBy, page, size);
        
        for (CommunityPostDTO post : posts) {
            enrichPost(post, currentUserId);
        }
        
        return posts;
    }

    public Optional<CommunityPostDTO> getPostById(Long postId, Long currentUserId) {
        Optional<CommunityPostDTO> postOpt = communityPostRepository.findById(postId);
        if (postOpt.isEmpty()) {
            return Optional.empty();
        }
        
        CommunityPostDTO post = postOpt.get();
        enrichPost(post, currentUserId);
        
        // 조회수 증가
        communityPostRepository.incrementViewCount(postId);
        post.setViewCount(post.getViewCount() + 1);
        
        return Optional.of(post);
    }

    public List<CommunityPostDTO> getUserPosts(Long userId, Long currentUserId) {
        List<CommunityPostDTO> posts = communityPostRepository.findByUserId(userId);
        
        for (CommunityPostDTO post : posts) {
            enrichPost(post, currentUserId);
        }
        
        return posts;
    }

    @Transactional
    public Long createPost(CommunityPostDTO post, Long userId) {
        post.setUserId(userId);
        Long postId = communityPostRepository.insert(post);
        return postId;
    }

    @Transactional
    public void updatePost(CommunityPostDTO post, Long userId) {
        // 권한 확인
        Optional<CommunityPostDTO> existingPostOpt = communityPostRepository.findById(post.getPostId());
        if (existingPostOpt.isEmpty()) {
            throw new IllegalStateException("게시글을 찾을 수 없습니다.");
        }
        
        CommunityPostDTO existingPost = existingPostOpt.get();
        if (!existingPost.getUserId().equals(userId)) {
            throw new IllegalStateException("수정 권한이 없습니다.");
        }
        
        post.setUserId(userId);
        communityPostRepository.update(post);
    }

    @Transactional
    public void deletePost(Long postId, Long userId) {
        // 권한 확인
        Optional<CommunityPostDTO> existingPostOpt = communityPostRepository.findById(postId);
        if (existingPostOpt.isEmpty()) {
            throw new IllegalStateException("게시글을 찾을 수 없습니다.");
        }
        
        CommunityPostDTO existingPost = existingPostOpt.get();
        if (!existingPost.getUserId().equals(userId)) {
            throw new IllegalStateException("삭제 권한이 없습니다.");
        }
        
        communityPostRepository.delete(postId, userId);
    }

    @Transactional
    public boolean togglePostLike(Long postId, Long userId) {
        boolean isLiked = communityPostLikeRepository.exists(postId, userId);
        
        if (isLiked) {
            communityPostLikeRepository.delete(postId, userId);
            communityPostRepository.updateLikeCount(postId, -1);
            return false;
        } else {
            communityPostLikeRepository.insert(postId, userId);
            communityPostRepository.updateLikeCount(postId, 1);
            return true;
        }
    }

    public List<CommunityCommentDTO> getComments(Long postId, Long currentUserId) {
        List<CommunityCommentDTO> comments = communityCommentRepository.findByPostId(postId);
        
        for (CommunityCommentDTO comment : comments) {
            enrichComment(comment, currentUserId);
        }
        
        // 대댓글 구조화
        List<CommunityCommentDTO> topLevelComments = comments.stream()
                .filter(c -> c.getParentCommentId() == null)
                .collect(Collectors.toList());
        
        for (CommunityCommentDTO topComment : topLevelComments) {
            List<CommunityCommentDTO> replies = comments.stream()
                    .filter(c -> topComment.getCommentId().equals(c.getParentCommentId()))
                    .collect(Collectors.toList());
            topComment.setReplies(replies);
        }
        
        return topLevelComments;
    }

    @Transactional
    public Long createComment(CommunityCommentDTO comment, Long userId) {
        comment.setUserId(userId);
        Long commentId = communityCommentRepository.insert(comment);
        
        // 게시글 댓글 수 증가
        communityPostRepository.updateCommentCount(comment.getPostId(), 1);
        
        return commentId;
    }

    @Transactional
    public void updateComment(CommunityCommentDTO comment, Long userId) {
        // 권한 확인
        Optional<CommunityCommentDTO> existingCommentOpt = communityCommentRepository.findById(comment.getCommentId());
        if (existingCommentOpt.isEmpty()) {
            throw new IllegalStateException("댓글을 찾을 수 없습니다.");
        }
        
        CommunityCommentDTO existingComment = existingCommentOpt.get();
        if (!existingComment.getUserId().equals(userId)) {
            throw new IllegalStateException("수정 권한이 없습니다.");
        }
        
        comment.setUserId(userId);
        communityCommentRepository.update(comment);
    }

    @Transactional
    public void deleteComment(Long commentId, Long userId) {
        // 권한 확인
        Optional<CommunityCommentDTO> existingCommentOpt = communityCommentRepository.findById(commentId);
        if (existingCommentOpt.isEmpty()) {
            throw new IllegalStateException("댓글을 찾을 수 없습니다.");
        }
        
        CommunityCommentDTO existingComment = existingCommentOpt.get();
        if (!existingComment.getUserId().equals(userId)) {
            throw new IllegalStateException("삭제 권한이 없습니다.");
        }
        
        communityCommentRepository.delete(commentId, userId);
        
        // 게시글 댓글 수 감소
        communityPostRepository.updateCommentCount(existingComment.getPostId(), -1);
    }

    @Transactional
    public boolean toggleCommentLike(Long commentId, Long userId) {
        boolean isLiked = communityCommentLikeRepository.exists(commentId, userId);
        
        if (isLiked) {
            communityCommentLikeRepository.delete(commentId, userId);
            communityCommentRepository.updateLikeCount(commentId, -1);
            return false;
        } else {
            communityCommentLikeRepository.insert(commentId, userId);
            communityCommentRepository.updateLikeCount(commentId, 1);
            return true;
        }
    }

    private void enrichPost(CommunityPostDTO post, Long currentUserId) {
        // 작성자 정보
        Optional<UserAccountDTO> authorOpt = userAccountRepository.findById(post.getUserId());
        if (authorOpt.isPresent()) {
            UserAccountDTO author = authorOpt.get();
            post.setAuthor(author);
        }
        
        // 좋아요 여부
        if (currentUserId != null) {
            boolean isLiked = communityPostLikeRepository.exists(post.getPostId(), currentUserId);
            post.setIsLiked(isLiked);
        } else {
            post.setIsLiked(false);
        }
        
        // 시간 표시
        if (post.getCreatedAt() != null) {
            post.setCreatedAtDisplay(formatTimeAgo(post.getCreatedAt()));
        }
    }

    private void enrichComment(CommunityCommentDTO comment, Long currentUserId) {
        // 작성자 정보
        Optional<UserAccountDTO> authorOpt = userAccountRepository.findById(comment.getUserId());
        if (authorOpt.isPresent()) {
            UserAccountDTO author = authorOpt.get();
            comment.setAuthor(author);
        }
        
        // 좋아요 여부
        if (currentUserId != null) {
            boolean isLiked = communityCommentLikeRepository.exists(comment.getCommentId(), currentUserId);
            comment.setIsLiked(isLiked);
        } else {
            comment.setIsLiked(false);
        }
        
        // 시간 표시
        if (comment.getCreatedAt() != null) {
            comment.setCreatedAtDisplay(formatTimeAgo(comment.getCreatedAt()));
        }
        
        // 대댓글도 enrich
        if (comment.getReplies() != null) {
            for (CommunityCommentDTO reply : comment.getReplies()) {
                enrichComment(reply, currentUserId);
            }
        }
    }

    private String formatTimeAgo(LocalDateTime dateTime) {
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
        } else if (days < 7) {
            return days + "일 전";
        } else {
            return dateTime.getYear() + "년 " + dateTime.getMonthValue() + "월 " + dateTime.getDayOfMonth() + "일";
        }
    }
}

