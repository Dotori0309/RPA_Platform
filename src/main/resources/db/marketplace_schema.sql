-- 템플릿 마켓플레이스 DB 스키마
-- 데이터베이스: rpa_platform
-- 기존 app_user 테이블 사용 (user_id, email, password_hash, display_name, role, plan, created_at, updated_at)

-- ============================================================================
-- 1. app_user 테이블 확장 (프로필 정보 추가)
-- ============================================================================
ALTER TABLE app_user 
ADD COLUMN IF NOT EXISTS bio TEXT COMMENT '자기소개',
ADD COLUMN IF NOT EXISTS avatar_url VARCHAR(255) COMMENT '프로필 이미지 URL',
ADD COLUMN IF NOT EXISTS website VARCHAR(255) COMMENT '웹사이트 URL',
ADD COLUMN IF NOT EXISTS location VARCHAR(100) COMMENT '위치',
ADD COLUMN IF NOT EXISTS username VARCHAR(50) UNIQUE COMMENT '사용자명 (URL용)',
ADD COLUMN IF NOT EXISTS total_sales DECIMAL(10,2) DEFAULT 0 COMMENT '총 판매액',
ADD COLUMN IF NOT EXISTS template_count INT DEFAULT 0 COMMENT '등록한 템플릿 수';

-- username 인덱스 추가
ALTER TABLE app_user ADD INDEX IF NOT EXISTS idx_username (username);

-- role 컬럼 확인 및 수정 (USER, ADMIN)
-- ALTER TABLE app_user MODIFY COLUMN role VARCHAR(50) NOT NULL DEFAULT 'USER';

-- ============================================================================
-- 2. 카테고리 테이블
-- ============================================================================
CREATE TABLE IF NOT EXISTS categories (
    category_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL UNIQUE COMMENT '카테고리명',
    slug VARCHAR(50) NOT NULL UNIQUE COMMENT 'URL용 슬러그',
    description TEXT COMMENT '카테고리 설명',
    icon VARCHAR(50) COMMENT '아이콘명',
    display_order INT DEFAULT 0 COMMENT '표시 순서',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_slug (slug)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='템플릿 카테고리';

-- 3. 템플릿 테이블
CREATE TABLE IF NOT EXISTS templates (
    template_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL COMMENT '제작자 ID (app_user.user_id 참조)',
    category_id BIGINT COMMENT '카테고리 ID',
    title VARCHAR(200) NOT NULL COMMENT '템플릿 제목',
    description TEXT COMMENT '템플릿 설명',
    price DECIMAL(10,2) DEFAULT 0 COMMENT '가격 (0이면 무료)',
    status VARCHAR(20) DEFAULT '판매중' COMMENT '상태: 판매중, 무료, 프리미엄, 판매중지',
    thumbnail_url VARCHAR(255) COMMENT '썸네일 이미지 URL',
    preview_image_url VARCHAR(255) COMMENT '미리보기 이미지 URL',
    view_count INT DEFAULT 0 COMMENT '조회수',
    download_count INT DEFAULT 0 COMMENT '다운로드수',
    like_count INT DEFAULT 0 COMMENT '좋아요수',
    bookmark_count INT DEFAULT 0 COMMENT '북마크수',
    comment_count INT DEFAULT 0 COMMENT '댓글수',
    rating_average DECIMAL(3,2) DEFAULT 0 COMMENT '평균 평점 (0-5)',
    rating_count INT DEFAULT 0 COMMENT '평점 개수',
    is_active BOOLEAN DEFAULT TRUE COMMENT '활성화 여부',
    blocks_data LONGTEXT COMMENT '블록 에디터 블록 데이터 (JSON)',
    deleted_at DATETIME NULL COMMENT '삭제일 (Soft Delete)',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_user_id (user_id),
    INDEX idx_category_id (category_id),
    INDEX idx_status (status),
    INDEX idx_price (price),
    INDEX idx_created_at (created_at),
    INDEX idx_view_count (view_count),
    INDEX idx_download_count (download_count),
    FULLTEXT INDEX idx_title_description (title, description),
    FOREIGN KEY (user_id) REFERENCES app_user(user_id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='템플릿';

-- 4. 템플릿 파일 테이블
CREATE TABLE IF NOT EXISTS template_files (
    file_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    template_id BIGINT NOT NULL COMMENT '템플릿 ID',
    file_name VARCHAR(255) NOT NULL COMMENT '파일명',
    file_path VARCHAR(500) NOT NULL COMMENT '파일 저장 경로',
    file_size BIGINT COMMENT '파일 크기 (bytes)',
    file_type VARCHAR(50) COMMENT '파일 타입: python, json, zip 등',
    file_order INT DEFAULT 0 COMMENT '파일 순서',
    is_main BOOLEAN DEFAULT FALSE COMMENT '메인 파일 여부',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_template_id (template_id),
    FOREIGN KEY (template_id) REFERENCES templates(template_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='템플릿 파일';

-- 5. 템플릿 태그 테이블
CREATE TABLE IF NOT EXISTS template_tags (
    tag_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    template_id BIGINT NOT NULL COMMENT '템플릿 ID',
    tag_name VARCHAR(50) NOT NULL COMMENT '태그명',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_template_tag (template_id, tag_name),
    INDEX idx_tag_name (tag_name),
    FOREIGN KEY (template_id) REFERENCES templates(template_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='템플릿 태그';

-- 6. 템플릿 좋아요 테이블
CREATE TABLE IF NOT EXISTS template_likes (
    like_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    template_id BIGINT NOT NULL COMMENT '템플릿 ID',
    user_id BIGINT NOT NULL COMMENT '좋아요한 사용자 ID (app_user.user_id 참조)',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_template_user (template_id, user_id),
    INDEX idx_user_id (user_id),
    FOREIGN KEY (template_id) REFERENCES templates(template_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES app_user(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='템플릿 좋아요';

-- 7. 템플릿 북마크 테이블
CREATE TABLE IF NOT EXISTS template_bookmarks (
    bookmark_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    template_id BIGINT NOT NULL COMMENT '템플릿 ID',
    user_id BIGINT NOT NULL COMMENT '북마크한 사용자 ID (app_user.user_id 참조)',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_template_user (template_id, user_id),
    INDEX idx_user_id (user_id),
    FOREIGN KEY (template_id) REFERENCES templates(template_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES app_user(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='템플릿 북마크';

-- 8. 템플릿 댓글 테이블
CREATE TABLE IF NOT EXISTS template_comments (
    comment_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    template_id BIGINT NOT NULL COMMENT '템플릿 ID',
    user_id BIGINT NOT NULL COMMENT '댓글 작성자 ID (app_user.user_id 참조)',
    parent_comment_id BIGINT NULL COMMENT '부모 댓글 ID (대댓글)',
    content TEXT NOT NULL COMMENT '댓글 내용',
    like_count INT DEFAULT 0 COMMENT '좋아요수',
    is_deleted BOOLEAN DEFAULT FALSE COMMENT '삭제 여부',
    deleted_at DATETIME NULL COMMENT '삭제일',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_template_id (template_id),
    INDEX idx_user_id (user_id),
    INDEX idx_parent_comment_id (parent_comment_id),
    FOREIGN KEY (template_id) REFERENCES templates(template_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES app_user(user_id) ON DELETE RESTRICT,
    FOREIGN KEY (parent_comment_id) REFERENCES template_comments(comment_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='템플릿 댓글';

-- 9. 댓글 좋아요 테이블
CREATE TABLE IF NOT EXISTS template_comment_likes (
    like_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    comment_id BIGINT NOT NULL COMMENT '댓글 ID',
    user_id BIGINT NOT NULL COMMENT '좋아요한 사용자 ID (app_user.user_id 참조)',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_comment_user (comment_id, user_id),
    INDEX idx_user_id (user_id),
    FOREIGN KEY (comment_id) REFERENCES template_comments(comment_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES app_user(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='댓글 좋아요';

-- 10. 템플릿 구매 테이블
CREATE TABLE IF NOT EXISTS template_purchases (
    purchase_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    template_id BIGINT NOT NULL COMMENT '템플릿 ID',
    buyer_id BIGINT NOT NULL COMMENT '구매자 ID (app_user.user_id 참조)',
    seller_id BIGINT NOT NULL COMMENT '판매자 ID (app_user.user_id 참조)',
    price DECIMAL(10,2) NOT NULL COMMENT '구매 당시 가격',
    payment_method VARCHAR(50) COMMENT '결제 수단',
    payment_status VARCHAR(20) DEFAULT '완료' COMMENT '결제 상태: 완료, 취소, 환불',
    purchased_at DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '구매일시',
    downloaded_at DATETIME NULL COMMENT '다운로드일시',
    download_count INT DEFAULT 0 COMMENT '다운로드 횟수',
    UNIQUE KEY uk_template_buyer (template_id, buyer_id),
    INDEX idx_buyer_id (buyer_id),
    INDEX idx_seller_id (seller_id),
    INDEX idx_purchased_at (purchased_at),
    FOREIGN KEY (template_id) REFERENCES templates(template_id) ON DELETE RESTRICT,
    FOREIGN KEY (buyer_id) REFERENCES app_user(user_id) ON DELETE RESTRICT,
    FOREIGN KEY (seller_id) REFERENCES app_user(user_id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='템플릿 구매';

-- 11. 템플릿 리뷰/평점 테이블
CREATE TABLE IF NOT EXISTS template_reviews (
    review_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    template_id BIGINT NOT NULL COMMENT '템플릿 ID',
    user_id BIGINT NOT NULL COMMENT '리뷰 작성자 ID (app_user.user_id 참조)',
    purchase_id BIGINT NULL COMMENT '구매 ID (구매 후 리뷰만 가능)',
    rating INT NOT NULL COMMENT '평점 (1-5)',
    content TEXT COMMENT '리뷰 내용',
    is_verified_purchase BOOLEAN DEFAULT FALSE COMMENT '구매 확인 여부',
    helpful_count INT DEFAULT 0 COMMENT '도움됨 수',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_template_user (template_id, user_id),
    INDEX idx_template_id (template_id),
    INDEX idx_rating (rating),
    FOREIGN KEY (template_id) REFERENCES templates(template_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES app_user(user_id) ON DELETE RESTRICT,
    FOREIGN KEY (purchase_id) REFERENCES template_purchases(purchase_id) ON DELETE SET NULL,
    CHECK (rating >= 1 AND rating <= 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='템플릿 리뷰';

-- ============================================================================
-- 12. 관리자 관련 테이블 (권한 관리)
-- ============================================================================
-- 관리자 활동 로그 테이블
CREATE TABLE IF NOT EXISTS admin_activity_logs (
    log_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    admin_user_id BIGINT NOT NULL COMMENT '관리자 ID (app_user.user_id 참조)',
    action_type VARCHAR(50) NOT NULL COMMENT '액션 타입: TEMPLATE_DELETE, USER_BAN, TEMPLATE_APPROVE 등',
    target_type VARCHAR(50) COMMENT '대상 타입: template, user, comment 등',
    target_id BIGINT COMMENT '대상 ID',
    description TEXT COMMENT '액션 설명',
    ip_address VARCHAR(45) COMMENT 'IP 주소',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_admin_user_id (admin_user_id),
    INDEX idx_action_type (action_type),
    INDEX idx_created_at (created_at),
    FOREIGN KEY (admin_user_id) REFERENCES app_user(user_id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='관리자 활동 로그';

-- 신고 테이블
CREATE TABLE IF NOT EXISTS reports (
    report_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    reporter_user_id BIGINT NOT NULL COMMENT '신고자 ID (app_user.user_id 참조)',
    report_type VARCHAR(50) NOT NULL COMMENT '신고 타입: template, comment, user',
    target_id BIGINT NOT NULL COMMENT '신고 대상 ID',
    reason VARCHAR(100) NOT NULL COMMENT '신고 사유',
    description TEXT COMMENT '신고 상세 내용',
    status VARCHAR(20) DEFAULT '대기' COMMENT '처리 상태: 대기, 처리중, 완료, 기각',
    admin_user_id BIGINT NULL COMMENT '처리한 관리자 ID',
    admin_comment TEXT COMMENT '관리자 처리 코멘트',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    processed_at DATETIME NULL COMMENT '처리일시',
    INDEX idx_reporter_user_id (reporter_user_id),
    INDEX idx_report_type (report_type, target_id),
    INDEX idx_status (status),
    INDEX idx_created_at (created_at),
    FOREIGN KEY (reporter_user_id) REFERENCES app_user(user_id) ON DELETE RESTRICT,
    FOREIGN KEY (admin_user_id) REFERENCES app_user(user_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='신고';

-- ============================================================================
-- 13. 카테고리 초기 데이터 삽입
-- ============================================================================
INSERT INTO categories (name, slug, description, icon, display_order) VALUES
('전체', 'all', '모든 카테고리', 'grid', 0),
('데이터 처리', 'data-processing', '데이터 수집, 변환, 분석 자동화', 'database', 1),
('파일 관리', 'file-management', '파일 정리, 백업, 동기화 자동화', 'folder', 2),
('웹 스크래핑', 'web-scraping', '웹사이트 데이터 수집 자동화', 'globe', 3),
('API 연동', 'api-integration', '외부 API 호출 및 연동 자동화', 'plug', 4),
('이메일 자동화', 'email-automation', '이메일 발송 및 관리 자동화', 'mail', 5),
('스케줄링', 'scheduling', '정기 작업 및 스케줄 관리', 'calendar', 6),
('데이터베이스', 'database', '데이터베이스 조작 및 동기화', 'server', 7),
('이미지 처리', 'image-processing', '이미지 변환 및 처리 자동화', 'image', 8)
ON DUPLICATE KEY UPDATE name=name;

