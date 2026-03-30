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

@Service
public class ChatService {

    private final ConversationRepository conversationRepository;
    private final ChatMessageRepository chatMessageRepository;
    private final UserAccountRepository userAccountRepository;

    public ChatService(
            ConversationRepository conversationRepository,
            ChatMessageRepository chatMessageRepository,
            UserAccountRepository userAccountRepository) {
        this.conversationRepository = conversationRepository;
        this.chatMessageRepository = chatMessageRepository;
        this.userAccountRepository = userAccountRepository;
    }

    public List<ConversationDTO> getUserConversations(Long userId) {
        List<ConversationDTO> conversations = conversationRepository.findByUserId(userId);
        
        for (ConversationDTO conversation : conversations) {
            enrichConversation(conversation, userId);
        }
        
        return conversations;
    }

    public Optional<ConversationDTO> getOrCreateConversation(Long templateId, Long buyerId, Long sellerId) {
        // 기존 대화방 찾기
        Optional<ConversationDTO> existingOpt = conversationRepository.findByTemplateAndUsers(templateId, buyerId, sellerId);
        
        if (existingOpt.isPresent()) {
            ConversationDTO conversation = existingOpt.get();
            enrichConversation(conversation, buyerId);
            return Optional.of(conversation);
        }
        
        // 새 대화방 생성
        ConversationDTO conversation = new ConversationDTO();
        conversation.setTemplateId(templateId);
        conversation.setBuyerId(buyerId);
        conversation.setSellerId(sellerId);
        
        Long conversationId = conversationRepository.insert(conversation);
        conversation.setConversationId(conversationId);
        
        enrichConversation(conversation, buyerId);
        return Optional.of(conversation);
    }

    public Optional<ConversationDTO> getConversationById(Long conversationId, Long userId) {
        Optional<ConversationDTO> conversationOpt = conversationRepository.findById(conversationId);
        
        if (conversationOpt.isEmpty()) {
            return Optional.empty();
        }
        
        ConversationDTO conversation = conversationOpt.get();
        
        // 권한 확인 (구매자 또는 판매자만 접근 가능)
        if (!conversation.getBuyerId().equals(userId) && !conversation.getSellerId().equals(userId)) {
            return Optional.empty();
        }
        
        enrichConversation(conversation, userId);
        
        // 메시지 읽음 처리
        boolean isBuyer = conversation.getBuyerId().equals(userId);
        chatMessageRepository.markAsRead(conversationId, userId);
        conversationRepository.resetUnreadCount(conversationId, isBuyer);
        
        return Optional.of(conversation);
    }

    public List<ChatMessageDTO> getMessages(Long conversationId, Long userId) {
        // 권한 확인
        Optional<ConversationDTO> conversationOpt = conversationRepository.findById(conversationId);
        if (conversationOpt.isEmpty()) {
            return new ArrayList<>();
        }
        
        ConversationDTO conversation = conversationOpt.get();
        if (!conversation.getBuyerId().equals(userId) && !conversation.getSellerId().equals(userId)) {
            return new ArrayList<>();
        }
        
        List<ChatMessageDTO> messages = chatMessageRepository.findByConversationId(conversationId);
        
        for (ChatMessageDTO message : messages) {
            enrichMessage(message);
        }
        
        return messages;
    }

    @Transactional
    public ChatMessageDTO sendMessage(Long conversationId, Long senderId, String content) {
        // 권한 확인
        Optional<ConversationDTO> conversationOpt = conversationRepository.findById(conversationId);
        if (conversationOpt.isEmpty()) {
            throw new IllegalStateException("대화방을 찾을 수 없습니다.");
        }
        
        ConversationDTO conversation = conversationOpt.get();
        if (!conversation.getBuyerId().equals(senderId) && !conversation.getSellerId().equals(senderId)) {
            throw new IllegalStateException("메시지를 보낼 권한이 없습니다.");
        }
        
        // 메시지 저장
        ChatMessageDTO message = new ChatMessageDTO();
        message.setConversationId(conversationId);
        message.setSenderId(senderId);
        message.setContent(content);
        
        Long messageId = chatMessageRepository.insert(message);
        message.setMessageId(messageId);
        
        // 대화방 업데이트
        conversationRepository.updateLastMessageAt(conversationId);
        
        // 상대방의 미읽음 수 증가
        boolean isBuyer = conversation.getBuyerId().equals(senderId);
        conversationRepository.incrementUnreadCount(conversationId, !isBuyer);
        
        enrichMessage(message);
        return message;
    }

    public int getUnreadCount(Long userId) {
        List<ConversationDTO> conversations = conversationRepository.findByUserId(userId);
        int totalUnread = 0;
        
        for (ConversationDTO conversation : conversations) {
            if (conversation.getBuyerId().equals(userId)) {
                totalUnread += conversation.getBuyerUnreadCount() != null ? conversation.getBuyerUnreadCount() : 0;
            } else {
                totalUnread += conversation.getSellerUnreadCount() != null ? conversation.getSellerUnreadCount() : 0;
            }
        }
        
        return totalUnread;
    }

    private void enrichConversation(ConversationDTO conversation, Long currentUserId) {
        // 구매자 정보
        Optional<UserAccountDTO> buyerOpt = userAccountRepository.findById(conversation.getBuyerId());
        if (buyerOpt.isPresent()) {
            conversation.setBuyer(buyerOpt.get());
        }
        
        // 판매자 정보
        Optional<UserAccountDTO> sellerOpt = userAccountRepository.findById(conversation.getSellerId());
        if (sellerOpt.isPresent()) {
            conversation.setSeller(sellerOpt.get());
        }
        
        // 템플릿 정보는 필요시 MarketplaceService를 통해 가져올 수 있지만,
        // 현재는 대화방 목록에서 템플릿 정보가 필수는 아니므로 주석 처리
        // if (conversation.getTemplateId() != null) {
        //     // 템플릿 정보는 필요시 추가
        // }
        
        // 마지막 메시지
        List<ChatMessageDTO> messages = chatMessageRepository.findByConversationId(conversation.getConversationId());
        if (!messages.isEmpty()) {
            ChatMessageDTO lastMessage = messages.get(messages.size() - 1);
            enrichMessage(lastMessage);
            conversation.setLastMessage(lastMessage);
        }
    }

    private void enrichMessage(ChatMessageDTO message) {
        // 발신자 정보
        Optional<UserAccountDTO> senderOpt = userAccountRepository.findById(message.getSenderId());
        if (senderOpt.isPresent()) {
            message.setSender(senderOpt.get());
        }
        
        // 시간 표시
        if (message.getCreatedAt() != null) {
            message.setCreatedAtDisplay(formatTimeAgo(message.getCreatedAt()));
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

