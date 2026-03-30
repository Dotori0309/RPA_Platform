package edu.sm.blockcoding.controller;

import edu.sm.blockcoding.dto.ChatMessageDTO;
import edu.sm.blockcoding.dto.ConversationDTO;
import edu.sm.blockcoding.dto.UserAccountDTO;
import edu.sm.blockcoding.service.ChatService;
import jakarta.servlet.http.HttpSession;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@RestController
@RequestMapping("/api/chat")
@RequiredArgsConstructor
public class ChatController {

    private final ChatService chatService;

    // 대화방 목록 조회
    @GetMapping("/conversations")
    public ResponseEntity<Map<String, Object>> getConversations(HttpSession session) {
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return ResponseEntity.status(401).body(Map.of("error", "로그인이 필요합니다."));
        }
        
        List<ConversationDTO> conversations = chatService.getUserConversations(loginUser.getUserId());
        int unreadCount = chatService.getUnreadCount(loginUser.getUserId());
        
        Map<String, Object> response = new HashMap<>();
        response.put("conversations", conversations);
        response.put("unreadCount", unreadCount);
        
        return ResponseEntity.ok(response);
    }

    // 대화방 조회 또는 생성
    @GetMapping("/conversation")
    public ResponseEntity<Map<String, Object>> getOrCreateConversation(
            @RequestParam(value = "templateId", required = false) String templateIdStr,
            @RequestParam(value = "sellerId", required = false) String sellerIdStr,
            HttpSession session) {
        
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return ResponseEntity.status(401).body(Map.of("error", "로그인이 필요합니다."));
        }
        
        // sellerId 파싱
        if (sellerIdStr == null || sellerIdStr.trim().isEmpty() 
                || sellerIdStr.equals("null") || sellerIdStr.equals("undefined")) {
            return ResponseEntity.badRequest().body(Map.of("error", "판매자 정보가 필요합니다."));
        }
        
        Long sellerId;
        try {
            sellerId = Long.parseLong(sellerIdStr);
        } catch (NumberFormatException e) {
            return ResponseEntity.badRequest().body(Map.of("error", "유효하지 않은 판매자 정보입니다."));
        }
        
        if (loginUser.getUserId().equals(sellerId)) {
            return ResponseEntity.badRequest().body(Map.of("error", "자신에게 메시지를 보낼 수 없습니다."));
        }
        
        // templateId 파싱 (null, "null", "undefined" 처리)
        Long templateId = null;
        if (templateIdStr != null && !templateIdStr.trim().isEmpty() 
                && !templateIdStr.equals("null") && !templateIdStr.equals("undefined")) {
            try {
                templateId = Long.parseLong(templateIdStr);
            } catch (NumberFormatException e) {
                // 숫자로 변환할 수 없으면 null로 처리
                templateId = null;
            }
        }
        
        Optional<ConversationDTO> conversationOpt = chatService.getOrCreateConversation(
                templateId, loginUser.getUserId(), sellerId);
        
        if (conversationOpt.isEmpty()) {
            return ResponseEntity.badRequest().body(Map.of("error", "대화방을 생성할 수 없습니다."));
        }
        
        return ResponseEntity.ok(Map.of("conversation", conversationOpt.get()));
    }

    // 특정 대화방 조회
    @GetMapping("/conversation/{id}")
    public ResponseEntity<Map<String, Object>> getConversation(
            @PathVariable("id") Long conversationId,
            HttpSession session) {
        
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return ResponseEntity.status(401).body(Map.of("error", "로그인이 필요합니다."));
        }
        
        Optional<ConversationDTO> conversationOpt = chatService.getConversationById(conversationId, loginUser.getUserId());
        
        if (conversationOpt.isEmpty()) {
            return ResponseEntity.notFound().build();
        }
        
        return ResponseEntity.ok(Map.of("conversation", conversationOpt.get()));
    }

    // 메시지 목록 조회
    @GetMapping("/conversation/{id}/messages")
    public ResponseEntity<Map<String, Object>> getMessages(
            @PathVariable("id") Long conversationId,
            HttpSession session) {
        
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return ResponseEntity.status(401).body(Map.of("error", "로그인이 필요합니다."));
        }
        
        List<ChatMessageDTO> messages = chatService.getMessages(conversationId, loginUser.getUserId());
        
        return ResponseEntity.ok(Map.of("messages", messages));
    }

    // 메시지 전송
    @PostMapping("/conversation/{id}/message")
    public ResponseEntity<Map<String, Object>> sendMessage(
            @PathVariable("id") Long conversationId,
            @RequestParam("content") String content,
            HttpSession session) {
        
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return ResponseEntity.status(401).body(Map.of("error", "로그인이 필요합니다."));
        }
        
        if (content == null || content.trim().isEmpty()) {
            return ResponseEntity.badRequest().body(Map.of("error", "메시지 내용을 입력하세요."));
        }
        
        try {
            ChatMessageDTO message = chatService.sendMessage(conversationId, loginUser.getUserId(), content.trim());
            return ResponseEntity.ok(Map.of("message", message));
        } catch (IllegalStateException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }

    // 미읽음 메시지 수 조회
    @GetMapping("/unread-count")
    public ResponseEntity<Map<String, Object>> getUnreadCount(HttpSession session) {
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            return ResponseEntity.ok(Map.of("unreadCount", 0));
        }
        
        int unreadCount = chatService.getUnreadCount(loginUser.getUserId());
        return ResponseEntity.ok(Map.of("unreadCount", unreadCount));
    }
}

