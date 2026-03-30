# 템플릿 마켓플레이스 기능 및 DB 설계 (수정본)

## ✅ 기존 테이블 활용
- **app_user** 테이블 사용 (user_id, email, password_hash, display_name, role, plan, created_at, updated_at)
- role: 'USER', 'ADMIN' (권한 관리)
- plan: 'FREE', 'PRO' (플랜 관리)

---

## 1. 구현해야 할 기능 목록

### 1.1 템플릿 목록 조회 (feed.jsp)
- ✅ **기능**: 템플릿 목록 조회 (페이징, 정렬)
- ✅ **DB 사용**: `templates` + `app_user` 조인
- ✅ **필터링**: 카테고리, 검색어, 가격 범위, 상태(판매중/무료/프리미엄)
- ✅ **정렬**: 최신순, 인기순(다운로드수), 가격순
- ✅ **권한**: 모든 사용자 접근 가능

### 1.2 템플릿 상세 조회 (post-detail.jsp)
- ✅ **기능**: 템플릿 상세 정보 조회
- ✅ **DB 사용**: `templates`, `template_files`, `template_tags`, `template_reviews`, `app_user` 조인
- ✅ **추가 정보**: 조회수 증가, 제작자 정보, 관련 템플릿 추천
- ✅ **권한**: 모든 사용자 접근 가능 (구매/다운로드 버튼은 권한별 표시)

### 1.3 템플릿 등록 (new.jsp)
- ✅ **기능**: 새 템플릿 등록
- ✅ **DB 사용**: `templates` INSERT, `template_files` INSERT, `template_tags` INSERT
- ✅ **검증**: 로그인 확인 (USER, ADMIN), 필수 필드 검증, 파일 형식 검증
- ✅ **권한**: 로그인한 사용자만 (USER, ADMIN 모두 가능)
- ✅ **파일 저장**: 서버 디렉토리에 파일 저장, 경로는 DB에 저장

### 1.4 템플릿 수정
- ✅ **기능**: 본인이 등록한 템플릿 수정
- ✅ **DB 사용**: `templates`, `template_files`, `template_tags` UPDATE
- ✅ **권한**: 템플릿 소유자 또는 ADMIN만 수정 가능

### 1.5 템플릿 삭제
- ✅ **기능**: 본인이 등록한 템플릿 삭제 (Soft Delete)
- ✅ **DB 사용**: `templates.deleted_at` UPDATE
- ✅ **권한**: 템플릿 소유자 또는 ADMIN만 삭제 가능

### 1.6 좋아요 기능
- ✅ **기능**: 템플릿 좋아요/좋아요 취소
- ✅ **DB 사용**: `template_likes` INSERT/DELETE
- ✅ **중복 방지**: 사용자별 템플릿당 1개만 허용 (UNIQUE KEY)
- ✅ **권한**: 로그인한 사용자만 (USER, ADMIN)

### 1.7 북마크 기능
- ✅ **기능**: 템플릿 북마크/북마크 취소
- ✅ **DB 사용**: `template_bookmarks` INSERT/DELETE
- ✅ **중복 방지**: 사용자별 템플릿당 1개만 허용 (UNIQUE KEY)
- ✅ **권한**: 로그인한 사용자만 (USER, ADMIN)

### 1.8 댓글/리뷰 기능
- ✅ **기능**: 템플릿에 댓글 작성, 수정, 삭제
- ✅ **DB 사용**: `template_comments` CRUD
- ✅ **특징**: 대댓글 지원 (parent_comment_id)
- ✅ **권한**: 로그인한 사용자만 작성, 본인 댓글 또는 ADMIN만 수정/삭제

### 1.9 템플릿 구매/다운로드
- ✅ **기능**: 유료 템플릿 구매 후 다운로드
- ✅ **DB 사용**: `template_purchases` INSERT, 구매 기록 관리
- ✅ **검증**: 무료 템플릿은 바로 다운로드, 유료는 구매 필요
- ✅ **중복 구매 방지**: 이미 구매한 템플릿은 다시 구매 불가 (UNIQUE KEY)
- ✅ **다운로드 횟수**: `download_count` 증가
- ✅ **권한**: 로그인한 사용자만 (USER, ADMIN)

### 1.10 제작자 프로필 (user-profile.jsp)
- ✅ **기능**: 제작자 정보 및 등록한 템플릿 목록 조회
- ✅ **DB 사용**: `app_user`, `templates` 조인
- ✅ **통계**: 등록 템플릿 수, 총 다운로드 수, 총 판매액
- ✅ **권한**: 모든 사용자 접근 가능

### 1.11 내 템플릿 관리 (/marketplace/my)
- ✅ **기능**: 본인이 등록한 템플릿 목록 및 관리
- ✅ **DB 사용**: `templates` WHERE user_id 조회
- ✅ **기능**: 템플릿 수정, 삭제, 판매 통계
- ✅ **권한**: 로그인한 사용자만 접근

### 1.12 검색 기능
- ✅ **기능**: 제목, 설명, 태그로 템플릿 검색
- ✅ **DB 사용**: `templates`, `template_tags` 조인 후 LIKE 검색 또는 FULLTEXT 검색
- ✅ **최적화**: 인덱스 활용
- ✅ **권한**: 모든 사용자 접근 가능

### 1.13 카테고리 필터링
- ✅ **기능**: 카테고리별 템플릿 조회
- ✅ **DB 사용**: `templates` WHERE category_id
- ✅ **권한**: 모든 사용자 접근 가능

### 1.14 통계 기능
- ✅ **기능**: 조회수, 다운로드수, 좋아요수 집계
- ✅ **DB 사용**: 각 테이블에서 COUNT, SUM 집계
- ✅ **권한**: 
  - USER: 본인의 템플릿 통계만 조회
  - ADMIN: 전체 통계 조회

---

## 2. 권한 기반 기능 (USER vs ADMIN)

### 2.1 USER 권한
- ✅ 템플릿 등록, 수정(본인), 삭제(본인)
- ✅ 좋아요, 북마크, 댓글 작성
- ✅ 템플릿 구매/다운로드
- ✅ 본인 템플릿 통계 조회
- ❌ 다른 사용자 템플릿 수정/삭제 불가
- ❌ 관리자 기능 접근 불가

### 2.2 ADMIN 권한
- ✅ USER 권한 모두 포함
- ✅ **모든 템플릿 수정/삭제** (신고된 템플릿 처리 등)
- ✅ **사용자 관리** (계정 정지, 권한 변경 등)
- ✅ **신고 처리** (`reports` 테이블)
- ✅ **전체 통계 조회**
- ✅ **관리자 활동 로그** (`admin_activity_logs` 테이블)
- ✅ **카테고리 관리** (추가, 수정, 삭제)

### 2.3 권한 확인 방법
```java
// 세션에서 로그인 사용자 정보 가져오기
HttpSession session = ...;
UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");

// 권한 확인
if (loginUser != null) {
    String role = loginUser.getRole(); // "USER" or "ADMIN"
    Long userId = loginUser.getUserId();
    
    if ("ADMIN".equals(role)) {
        // 관리자 권한 처리
    } else {
        // 일반 사용자 권한 처리
    }
}
```

---

## 3. DB 테이블 설계

### 3.1 app_user 테이블 확장
```sql
-- 기존 테이블에 추가 컬럼
ALTER TABLE app_user 
ADD COLUMN IF NOT EXISTS bio TEXT COMMENT '자기소개',
ADD COLUMN IF NOT EXISTS avatar_url VARCHAR(255) COMMENT '프로필 이미지 URL',
ADD COLUMN IF NOT EXISTS website VARCHAR(255) COMMENT '웹사이트 URL',
ADD COLUMN IF NOT EXISTS location VARCHAR(100) COMMENT '위치',
ADD COLUMN IF NOT EXISTS username VARCHAR(50) UNIQUE COMMENT '사용자명 (URL용)',
ADD COLUMN IF NOT EXISTS total_sales DECIMAL(10,2) DEFAULT 0 COMMENT '총 판매액',
ADD COLUMN IF NOT EXISTS template_count INT DEFAULT 0 COMMENT '등록한 템플릿 수';
```

### 3.2 주요 테이블 (총 12개)

1. **app_user** - 사용자 (기존 테이블 확장)
2. **categories** - 카테고리
3. **templates** - 템플릿 (FK: app_user.user_id)
4. **template_files** - 템플릿 파일
5. **template_tags** - 템플릿 태그
6. **template_likes** - 좋아요 (FK: app_user.user_id)
7. **template_bookmarks** - 북마크 (FK: app_user.user_id)
8. **template_comments** - 댓글 (FK: app_user.user_id)
9. **template_comment_likes** - 댓글 좋아요 (FK: app_user.user_id)
10. **template_purchases** - 구매 기록 (FK: app_user.user_id - buyer_id, seller_id)
11. **template_reviews** - 리뷰/평점 (FK: app_user.user_id)
12. **admin_activity_logs** - 관리자 활동 로그 (FK: app_user.user_id)
13. **reports** - 신고 (FK: app_user.user_id - reporter_user_id, admin_user_id)

---

## 4. DB 사용 흐름

### 4.1 템플릿 목록 조회
```sql
SELECT t.*, 
       u.display_name, u.username, u.avatar_url, u.role,
       c.name as category_name,
       COUNT(DISTINCT tl.user_id) as like_count,
       COUNT(DISTINCT tb.user_id) as bookmark_count
FROM templates t
JOIN app_user u ON t.user_id = u.user_id
LEFT JOIN categories c ON t.category_id = c.category_id
LEFT JOIN template_likes tl ON t.template_id = tl.template_id
LEFT JOIN template_bookmarks tb ON t.template_id = tb.template_id
WHERE t.deleted_at IS NULL 
  AND t.is_active = TRUE
  AND (t.category_id = ? OR ? IS NULL)
  AND (t.title LIKE ? OR t.description LIKE ?)
GROUP BY t.template_id
ORDER BY t.created_at DESC
LIMIT ?, ?;
```

### 4.2 템플릿 상세 조회
```sql
-- 템플릿 기본 정보
SELECT t.*, 
       u.display_name, u.username, u.avatar_url, u.role, u.bio,
       c.name as category_name
FROM templates t
JOIN app_user u ON t.user_id = u.user_id
LEFT JOIN categories c ON t.category_id = c.category_id
WHERE t.template_id = ? AND t.deleted_at IS NULL;

-- 조회수 증가
UPDATE templates SET view_count = view_count + 1 WHERE template_id = ?;

-- 현재 사용자의 좋아요/북마크 여부
SELECT EXISTS(SELECT 1 FROM template_likes WHERE template_id = ? AND user_id = ?) as is_liked,
       EXISTS(SELECT 1 FROM template_bookmarks WHERE template_id = ? AND user_id = ?) as is_bookmarked;
```

### 4.3 템플릿 등록 (권한 확인)
```java
// Controller에서 권한 확인
@PostMapping("/post")
public String createTemplate(
    @RequestParam("title") String title,
    HttpSession session,
    ...
) {
    UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
    if (loginUser == null) {
        return "redirect:/login";
    }
    
    // USER 또는 ADMIN만 가능
    if (!"USER".equals(loginUser.getRole()) && !"ADMIN".equals(loginUser.getRole())) {
        return "redirect:/marketplace?error=권한이 없습니다";
    }
    
    // 템플릿 저장
    templateService.createTemplate(loginUser.getUserId(), title, ...);
}
```

### 4.4 템플릿 수정/삭제 (권한 확인)
```java
// 템플릿 소유자 또는 ADMIN만 가능
public boolean canModifyTemplate(Long templateId, Long userId, String role) {
    if ("ADMIN".equals(role)) {
        return true; // 관리자는 모든 템플릿 수정 가능
    }
    
    Template template = templateRepository.findById(templateId);
    return template.getUserId().equals(userId); // 본인 템플릿만
}
```

### 4.5 템플릿 구매
```sql
-- 중복 구매 확인
SELECT EXISTS(
    SELECT 1 FROM template_purchases 
    WHERE template_id = ? AND buyer_id = ?
) as already_purchased;

-- 구매 기록 저장
INSERT INTO template_purchases (template_id, buyer_id, seller_id, price, payment_method, payment_status)
SELECT t.template_id, ?, t.user_id, t.price, 'POINT', '완료'
FROM templates t
WHERE t.template_id = ? AND t.deleted_at IS NULL;

-- 판매자 수익 업데이트
UPDATE app_user 
SET total_sales = total_sales + (
    SELECT price FROM template_purchases 
    WHERE purchase_id = LAST_INSERT_ID()
)
WHERE user_id = (SELECT seller_id FROM template_purchases WHERE purchase_id = LAST_INSERT_ID());

-- 템플릿 다운로드수 증가
UPDATE templates SET download_count = download_count + 1 WHERE template_id = ?;
```

### 4.6 관리자 기능 - 템플릿 삭제
```sql
-- 관리자가 템플릿 삭제 (Soft Delete)
UPDATE templates 
SET deleted_at = NOW(), is_active = FALSE 
WHERE template_id = ?;

-- 관리자 활동 로그 기록
INSERT INTO admin_activity_logs (admin_user_id, action_type, target_type, target_id, description, ip_address)
VALUES (?, 'TEMPLATE_DELETE', 'template', ?, '관리자에 의한 템플릿 삭제', ?);
```

### 4.7 신고 처리 (관리자 전용)
```sql
-- 신고 목록 조회 (관리자만)
SELECT r.*, 
       u.display_name as reporter_name,
       a.display_name as admin_name
FROM reports r
JOIN app_user u ON r.reporter_user_id = u.user_id
LEFT JOIN app_user a ON r.admin_user_id = a.user_id
WHERE r.status = '대기'
ORDER BY r.created_at DESC;

-- 신고 처리
UPDATE reports 
SET status = '완료', 
    admin_user_id = ?,
    admin_comment = ?,
    processed_at = NOW()
WHERE report_id = ?;

-- 관리자 활동 로그
INSERT INTO admin_activity_logs (admin_user_id, action_type, target_type, target_id, description)
VALUES (?, 'REPORT_PROCESS', 'report', ?, ?);
```

---

## 5. 구현 우선순위

### Phase 1 (필수 기능)
1. ✅ 템플릿 목록 조회 (카테고리, 검색 필터)
2. ✅ 템플릿 상세 조회
3. ✅ 템플릿 등록 (파일 업로드 포함)
4. ✅ 좋아요/북마크
5. ✅ 댓글 작성/조회
6. ✅ 권한 확인 (USER/ADMIN)

### Phase 2 (핵심 기능)
7. ✅ 템플릿 구매/다운로드
8. ✅ 제작자 프로필
9. ✅ 내 템플릿 관리 (수정, 삭제)
10. ✅ 템플릿 수정/삭제 (권한 확인)

### Phase 3 (고급 기능)
11. ✅ 리뷰/평점
12. ✅ 관리자 기능 (템플릿 관리, 신고 처리)
13. ✅ 통계 대시보드
14. ✅ 신고 기능

---

## 6. 주의사항

1. **FK 제약조건**: 모든 `user_id`는 `app_user.user_id` 참조
2. **권한 확인**: 모든 수정/삭제 작업 전에 권한 확인 필수
3. **Soft Delete**: 템플릿 삭제는 `deleted_at` 사용
4. **UNIQUE 제약**: 좋아요, 북마크, 구매는 사용자별 템플릿당 1개만
5. **트랜잭션**: 구매 시 여러 테이블 업데이트는 트랜잭션 처리 필요
