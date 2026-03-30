-- 채팅 대화방 테이블
CREATE TABLE IF NOT EXISTS conversations (
    conversation_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    template_id BIGINT NULL COMMENT '템플릿 ID (템플릿 관련 문의인 경우)',
    buyer_id BIGINT NOT NULL COMMENT '구매자/문의자 ID (app_user.user_id 참조)',
    seller_id BIGINT NOT NULL COMMENT '판매자 ID (app_user.user_id 참조)',
    last_message_at DATETIME NULL COMMENT '마지막 메시지 시간',
    buyer_unread_count INT DEFAULT 0 COMMENT '구매자 미읽음 메시지 수',
    seller_unread_count INT DEFAULT 0 COMMENT '판매자 미읽음 메시지 수',
    is_active BOOLEAN DEFAULT TRUE COMMENT '활성화 여부',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_buyer_id (buyer_id),
    INDEX idx_seller_id (seller_id),
    INDEX idx_template_id (template_id),
    INDEX idx_last_message_at (last_message_at),
    -- template_id가 NULL인 경우를 고려한 UNIQUE 제약 조건
    -- MySQL에서는 NULL 값이 여러 개 있어도 UNIQUE 제약을 위반하지 않으므로,
    -- template_id가 NULL인 경우 buyer_id와 seller_id 조합만으로 중복 체크
    UNIQUE KEY uk_conversation_template_buyer_seller (template_id, buyer_id, seller_id),
    FOREIGN KEY (buyer_id) REFERENCES app_user(user_id) ON DELETE RESTRICT,
    FOREIGN KEY (seller_id) REFERENCES app_user(user_id) ON DELETE RESTRICT,
    FOREIGN KEY (template_id) REFERENCES templates(template_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='채팅 대화방';

-- 채팅 메시지 테이블
CREATE TABLE IF NOT EXISTS chat_messages (
    message_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    conversation_id BIGINT NOT NULL COMMENT '대화방 ID',
    sender_id BIGINT NOT NULL COMMENT '발신자 ID (app_user.user_id 참조)',
    content TEXT NOT NULL COMMENT '메시지 내용',
    is_read BOOLEAN DEFAULT FALSE COMMENT '읽음 여부',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_conversation_id (conversation_id),
    INDEX idx_sender_id (sender_id),
    INDEX idx_created_at (created_at),
    INDEX idx_is_read (is_read),
    FOREIGN KEY (conversation_id) REFERENCES conversations(conversation_id) ON DELETE CASCADE,
    FOREIGN KEY (sender_id) REFERENCES app_user(user_id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='채팅 메시지';

