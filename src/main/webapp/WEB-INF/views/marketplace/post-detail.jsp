<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="pageTitle" value="게시글 상세" />
<jsp:include page="../layout/header.jsp" />

<div class="min-h-screen bg-background">
    <!-- Header -->
    <header class="sticky top-0 z-50 border-b bg-card/95 backdrop-blur supports-[backdrop-filter]:bg-card/60">
        <div class="container mx-auto flex h-16 items-center gap-4 px-4">
            <a href="/marketplace">
                <button class="p-2 hover:bg-gray-100 rounded">
                    <i data-lucide="arrow-left" class="h-5 w-5"></i>
                </button>
            </a>
            <h1 class="font-semibold">게시글</h1>
        </div>
    </header>

    <div class="container mx-auto px-4 py-6">
        <!-- 에러/성공 메시지 -->
        <c:if test="${errorMessage != null}">
            <div class="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded mb-4">
                ${errorMessage}
            </div>
        </c:if>
        <c:if test="${successMessage != null}">
            <div class="bg-green-50 border border-green-200 text-green-700 px-4 py-3 rounded mb-4">
                ${successMessage}
            </div>
        </c:if>

        <!-- Main Post -->
        <div class="bg-white rounded-lg border p-6 shadow-sm mb-6 max-w-4xl mx-auto">
            <!-- Post Header -->
            <div class="flex items-start justify-between mb-4">
                <div class="flex items-start gap-3">
                    <c:choose>
                        <c:when test="${template.author != null && template.author.username != null}">
                            <a href="/marketplace/user/${template.author.username}">
                                <div class="h-12 w-12 rounded-full bg-gradient-to-br from-blue-500 to-purple-500 cursor-pointer overflow-hidden">
                                    <c:choose>
                                        <c:when test="${template.author.avatarUrl != null && !empty template.author.avatarUrl}">
                                            <img src="${template.author.avatarUrl}" alt="프로필" class="w-full h-full object-cover">
                                        </c:when>
                                        <c:otherwise>
                                            <div class="w-full h-full bg-gradient-to-br from-blue-500 to-purple-500"></div>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </a>
                        </c:when>
                        <c:otherwise>
                            <div class="h-12 w-12 rounded-full bg-gradient-to-br from-blue-500 to-purple-500 overflow-hidden">
                                <c:if test="${template.author != null && template.author.avatarUrl != null && !empty template.author.avatarUrl}">
                                    <img src="${template.author.avatarUrl}" alt="프로필" class="w-full h-full object-cover">
                                </c:if>
                            </div>
                        </c:otherwise>
                    </c:choose>
                    <div>
                        <div class="flex items-center gap-2">
                            <c:choose>
                                <c:when test="${template.author != null && template.author.username != null}">
                                    <a href="/marketplace/user/${template.author.username}">
                                        <h4 class="font-semibold text-lg hover:underline cursor-pointer">
                                            <c:choose>
                                                <c:when test="${template.author.displayName != null && !empty template.author.displayName}">
                                                    <c:out value="${template.author.displayName}" />
                                                </c:when>
                                                <c:when test="${template.author.email != null && !empty template.author.email}">
                                                    <c:out value="${template.author.email}" />
                                                </c:when>
                                                <c:otherwise>
                                                    사용자
                                                </c:otherwise>
                                            </c:choose>
                                        </h4>
                                    </a>
                                </c:when>
                                <c:otherwise>
                                    <h4 class="font-semibold text-lg">알 수 없음</h4>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <p class="text-sm text-gray-500">
                            <c:choose>
                                <c:when test="${template.author != null && template.author.displayName != null && !empty template.author.displayName}">
                                    @${template.author.displayName} · 
                                </c:when>
                                <c:when test="${template.author != null && template.author.username != null && !empty template.author.username}">
                                    @${template.author.username} · 
                                </c:when>
                            </c:choose>
                            ${template.createdAtDisplay != null ? template.createdAtDisplay : ''}
                        </p>
                    </div>
                </div>
                <div class="relative">
                    <button onclick="toggleTemplateMenu(${template.templateId})" class="p-2 hover:bg-gray-100 rounded">
                        <i data-lucide="more-vertical" class="h-4 w-4"></i>
                    </button>
                    <div id="template-menu-${template.templateId}" class="hidden absolute right-0 mt-1 w-32 bg-white border border-gray-200 rounded-md shadow-lg py-1 text-xs z-10">
                        <c:if test="${loginUser != null && loginUser.userId == template.userId}">
                            <a href="/marketplace/post/${template.templateId}/edit" class="block px-3 py-2 hover:bg-gray-100">수정</a>
                            <button onclick="deleteTemplate(${template.templateId})" class="w-full text-left px-3 py-2 hover:bg-gray-100 text-red-600">삭제</button>
                        </c:if>
                        <c:if test="${loginUser != null && loginUser.role == 'ADMIN'}">
                            <button onclick="deleteTemplate(${template.templateId})" class="w-full text-left px-3 py-2 hover:bg-gray-100 text-red-600">관리자 삭제</button>
                        </c:if>
                    </div>
                </div>
            </div>

            <!-- Post Content -->
            <div class="space-y-4">
                <h2 class="text-2xl font-bold"><c:out value="${template.title}" /></h2>
                <p class="text-base leading-relaxed"><c:out value="${template.description}" /></p>

                <c:if test="${template.thumbnailUrl != null && !template.thumbnailUrl.isEmpty()}">
                    <div class="rounded-lg overflow-hidden border">
                        <img src="${template.thumbnailUrl}" alt="템플릿 썸네일" class="w-full h-auto object-cover" onerror="handleImageError(this)" />
                    </div>
                </c:if>

                <!-- Tags -->
                <div class="flex flex-wrap gap-2">
                    <c:forEach items="${template.tags}" var="tag">
                        <span class="inline-block px-2 py-1 text-xs border rounded cursor-pointer hover:bg-blue-50">
                            #<c:out value="${tag}" />
                        </span>
                    </c:forEach>
                </div>
            </div>

            <!-- Post Actions -->
            <div class="flex items-center justify-between mt-6 pt-5 border-t">
                <button onclick="toggleLike()" class="flex items-center gap-2 px-3 py-2 hover:bg-gray-100 rounded ${template.isLiked != null && template.isLiked ? 'text-red-500' : ''}" id="likeBtn">
                    <i data-lucide="heart" class="h-5 w-5 ${template.isLiked != null && template.isLiked ? 'fill-current' : ''}"></i>
                    <span id="likeCount">${template.likeCount != null ? template.likeCount : 0}</span>
                </button>
                <button class="flex items-center gap-2 px-3 py-2 hover:bg-gray-100 rounded">
                    <i data-lucide="message-square" class="h-5 w-5"></i>
                    ${template.commentCount != null ? template.commentCount : 0}
                </button>
                <button class="flex items-center gap-2 px-3 py-2 hover:bg-gray-100 rounded">
                    <i data-lucide="share-2" class="h-5 w-5"></i>
                </button>
                <button onclick="toggleBookmark()" class="p-2 hover:bg-gray-100 rounded ${template.isBookmarked != null && template.isBookmarked ? 'text-blue-600' : ''}" id="bookmarkBtn">
                    <i data-lucide="bookmark" class="h-5 w-5 ${template.isBookmarked != null && template.isBookmarked ? 'fill-current' : ''}"></i>
                </button>
            </div>
            
            <!-- Action Buttons Section -->
            <div class="mt-6 pt-5 border-t">
                <c:if test="${loginUser != null && !loginUser.userId.equals(template.userId)}">
                    <div class="flex items-center justify-between gap-4">
                        <div class="flex gap-2">
                            <c:choose>
                                <c:when test="${template.author != null && template.author.userId != null && template.author.userId > 0}">
                                    <button 
                                            class="flex items-center gap-2 px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700"
                                            data-template-id="${template.templateId != null ? template.templateId : ''}"
                                            data-seller-id="${template.author.userId}"
                                            onclick="handleContactSeller(this)">
                                        <i data-lucide="message-circle" class="h-5 w-5"></i>
                                        <span>판매자에게 문의하기</span>
                                    </button>
                                </c:when>
                                <c:when test="${template.userId != null && template.userId > 0}">
                                    <button 
                                            class="flex items-center gap-2 px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700"
                                            data-template-id="${template.templateId != null ? template.templateId : ''}"
                                            data-seller-id="${template.userId}"
                                            onclick="handleContactSeller(this)">
                                        <i data-lucide="message-circle" class="h-5 w-5"></i>
                                        <span>판매자에게 문의하기</span>
                                    </button>
                                </c:when>
                                <c:otherwise>
                                    <button onclick="alert('판매자 정보를 찾을 수 없습니다.')" 
                                            class="flex items-center gap-2 px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700">
                                        <i data-lucide="message-circle" class="h-5 w-5"></i>
                                        <span>판매자에게 문의하기</span>
                                    </button>
                                </c:otherwise>
                            </c:choose>
                            <button onclick="openReportModal(${template.templateId}, 'template')" 
                                    class="flex items-center gap-2 px-4 py-2 text-red-600 border border-red-300 rounded-md hover:bg-red-50">
                                <i data-lucide="flag" class="h-4 w-4"></i>
                                신고하기
                            </button>
                        </div>
                        <!-- 구매하기 버튼 -->
                        <c:choose>
                            <c:when test="${template.isPurchased != null && template.isPurchased == true}">
                                <button disabled class="flex items-center gap-2 px-6 py-2 bg-gray-300 text-gray-600 rounded-md cursor-not-allowed">
                                    <i data-lucide="check-circle" class="h-5 w-5"></i>
                                    <span>구매 완료</span>
                                </button>
                            </c:when>
                            <c:when test="${template.price != null}">
                                <c:choose>
                                    <c:when test="${template.price > 0 && (template.status == '판매중' || template.status == '프리미엄')}">
                                        <a href="/marketplace/post/${template.templateId}/purchase?paymentMethod=CARD" 
                                           class="flex items-center gap-2 px-6 py-2 bg-green-600 text-white rounded-md hover:bg-green-700">
                                            <i data-lucide="shopping-cart" class="h-5 w-5"></i>
                                            <span>구매하기</span>
                                            <span class="font-bold">
                                                <fmt:formatNumber value="${template.price}" pattern="#,###" />원
                                            </span>
                                        </a>
                                    </c:when>
                                    <c:otherwise>
                                        <a href="/marketplace/post/${template.templateId}/download" 
                                           class="flex items-center gap-2 px-6 py-2 bg-green-600 text-white rounded-md hover:bg-green-700">
                                            <i data-lucide="download" class="h-5 w-5"></i>
                                            <span>다운로드</span>
                                        </a>
                                    </c:otherwise>
                                </c:choose>
                            </c:when>
                            <c:otherwise>
                                <a href="/marketplace/post/${template.templateId}/download" 
                                   class="flex items-center gap-2 px-6 py-2 bg-green-600 text-white rounded-md hover:bg-green-700">
                                    <i data-lucide="download" class="h-5 w-5"></i>
                                    <span>다운로드</span>
                                </a>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </c:if>
            </div>
        </div>

        <!-- Reviews Section -->
        <div class="bg-white rounded-lg border p-6 shadow-sm mb-6 max-w-4xl mx-auto">
            <h2 class="text-xl font-semibold mb-4">리뷰 및 평점</h2>
            
            <!-- Review Form -->
            <c:if test="${loginUser != null}">
                <form method="post" action="/marketplace/post/${template.templateId}/review" class="mb-6 pb-6 border-b">
                    <div class="space-y-4">
                        <div>
                            <label class="block text-sm font-medium mb-2">평점</label>
                            <div class="flex gap-1" id="ratingStars">
                                <button type="button" onclick="setRating(1)" class="text-2xl hover:text-yellow-400" data-rating="1">☆</button>
                                <button type="button" onclick="setRating(2)" class="text-2xl hover:text-yellow-400" data-rating="2">☆</button>
                                <button type="button" onclick="setRating(3)" class="text-2xl hover:text-yellow-400" data-rating="3">☆</button>
                                <button type="button" onclick="setRating(4)" class="text-2xl hover:text-yellow-400" data-rating="4">☆</button>
                                <button type="button" onclick="setRating(5)" class="text-2xl hover:text-yellow-400" data-rating="5">☆</button>
                            </div>
                            <input type="hidden" name="rating" id="ratingInput" value="5" required />
                        </div>
                        <div>
                            <textarea 
                                name="content"
                                placeholder="리뷰를 작성해주세요..."
                                class="w-full min-h-[100px] px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 resize-none"
                                required
                            ></textarea>
                        </div>
                        <button type="submit" class="px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700">
                            리뷰 작성
                        </button>
                    </div>
                </form>
            </c:if>

            <!-- Reviews List -->
            <div class="space-y-4">
                <c:choose>
                    <c:when test="${reviews != null && reviews.size() > 0}">
                        <c:forEach items="${reviews}" var="review">
                            <div class="border-b pb-4 last:border-0">
                                <div class="flex items-start justify-between mb-2">
                                    <div class="flex items-center gap-3">
                                        <div class="h-10 w-10 rounded-full bg-gradient-to-br from-blue-500 to-purple-500"></div>
                                        <div>
                                            <div class="flex items-center gap-2">
                                                <h4 class="font-semibold">${review.author != null ? review.author.displayName : '알 수 없음'}</h4>
                                                <c:if test="${review.isVerifiedPurchase}">
                                                    <span class="inline-flex items-center px-2 py-1 rounded text-xs bg-green-100 text-green-700">
                                                        <i data-lucide="check" class="h-3 w-3 mr-1"></i>
                                                        구매 확인
                                                    </span>
                                                </c:if>
                                            </div>
                                            <div class="flex items-center gap-2 mt-1">
                                                <div class="flex text-yellow-400">
                                                    <c:forEach begin="1" end="5" var="i">
                                                        <span>${i <= review.rating ? '★' : '☆'}</span>
                                                    </c:forEach>
                                                </div>
                                                <span class="text-xs text-gray-500">${review.timestamp}</span>
                                            </div>
                                        </div>
                                    </div>
                                    <c:if test="${loginUser != null && loginUser.userId == review.userId}">
                                        <form method="post" action="/marketplace/post/${template.templateId}/review/${review.reviewId}/delete" class="inline">
                                            <button type="submit" onclick="return confirm('리뷰를 삭제하시겠습니까?')" 
                                                    class="text-xs text-red-600 hover:text-red-700">
                                                삭제
                                            </button>
                                        </form>
                                    </c:if>
                                </div>
                                <p class="text-sm leading-relaxed mt-2">${review.content}</p>
                            </div>
                        </c:forEach>
                    </c:when>
                    <c:otherwise>
                        <div class="text-center py-8 text-gray-500">
                            <p>아직 리뷰가 없습니다.</p>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</div>

<!-- Report Modal -->
<div id="reportModal" class="hidden fixed inset-0 bg-black bg-opacity-50 z-50 flex items-center justify-center">
    <div class="bg-white rounded-lg p-6 max-w-md w-full mx-4">
        <h3 class="text-lg font-semibold mb-4">신고하기</h3>
        <form method="post" action="/marketplace/report" id="reportForm">
            <input type="hidden" name="reportType" id="reportTypeInput" />
            <input type="hidden" name="targetId" id="targetIdInput" />
            <div class="space-y-4">
                <div>
                    <label class="block text-sm font-medium mb-2">신고 사유</label>
                    <select name="reason" class="w-full px-3 py-2 border rounded-md" required>
                        <option value="">선택하세요</option>
                        <option value="부적절한 내용">부적절한 내용</option>
                        <option value="스팸">스팸</option>
                        <option value="저작권 침해">저작권 침해</option>
                        <option value="기타">기타</option>
                    </select>
                </div>
                <div>
                    <label class="block text-sm font-medium mb-2">상세 설명</label>
                    <textarea 
                        name="description"
                        placeholder="신고 사유를 자세히 설명해주세요..."
                        class="w-full min-h-[100px] px-3 py-2 border rounded-md resize-none"
                    ></textarea>
                </div>
                <div class="flex gap-2">
                    <button type="submit" class="flex-1 px-4 py-2 bg-red-600 text-white rounded-md hover:bg-red-700">
                        신고하기
                    </button>
                    <button type="button" onclick="closeReportModal()" class="px-4 py-2 border rounded-md hover:bg-gray-50">
                        취소
                    </button>
                </div>
            </div>
        </form>
    </div>
</div>

<script>
    function setRating(rating) {
        document.getElementById('ratingInput').value = rating;
        const stars = document.querySelectorAll('#ratingStars button');
        stars.forEach((star, index) => {
            if (index < rating) {
                star.textContent = '★';
                star.classList.add('text-yellow-400');
            } else {
                star.textContent = '☆';
                star.classList.remove('text-yellow-400');
            }
        });
    }

    function openReportModal(targetId, reportType) {
        document.getElementById('targetIdInput').value = targetId;
        document.getElementById('reportTypeInput').value = reportType;
        document.getElementById('reportModal').classList.remove('hidden');
    }

    function closeReportModal() {
        document.getElementById('reportModal').classList.add('hidden');
        document.getElementById('reportForm').reset();
    }

    function toggleTemplateMenu(templateId) {
        const menu = document.getElementById('template-menu-' + templateId);
        // 다른 메뉴 닫기
        document.querySelectorAll('[id^="template-menu-"]').forEach(m => {
            if (m.id !== 'template-menu-' + templateId) {
                m.classList.add('hidden');
            }
        });
        menu.classList.toggle('hidden');
    }

    function deleteTemplate(templateId) {
        if (confirm('정말 이 템플릿을 삭제하시겠습니까?')) {
            fetch('/marketplace/post/' + templateId, {
                method: 'DELETE',
                headers: {
                    'Content-Type': 'application/json'
                }
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    window.location.href = '/marketplace';
                } else {
                    alert('삭제에 실패했습니다: ' + (data.message || '알 수 없는 오류'));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('삭제 중 오류가 발생했습니다.');
            });
        }
    }

    // 외부 클릭 시 메뉴 닫기
    document.addEventListener('click', function(e) {
        if (!e.target.closest('[id^="template-menu-"]') && !e.target.closest('button[onclick*="toggleTemplateMenu"]')) {
            document.querySelectorAll('[id^="template-menu-"]').forEach(m => {
                m.classList.add('hidden');
            });
        }
    });

</script>

<script>
    let isLiked = ${template.isLiked != null ? template.isLiked : false};
    let likeCount = ${template.likeCount != null ? template.likeCount : 0};
    let isBookmarked = ${template.isBookmarked != null ? template.isBookmarked : false};
    
    function toggleLike() {
        fetch('/marketplace/post/${template.templateId}/like', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            }
        })
        .then(response => response.json())
        .then(data => {
            if (data.success) {
                location.reload();
            } else {
                alert(data.message || '좋아요 처리 중 오류가 발생했습니다.');
            }
        })
        .catch(error => {
            console.error('Error:', error);
            alert('좋아요 처리 중 오류가 발생했습니다.');
        });
    }
    
    function toggleBookmark() {
        fetch('/marketplace/post/${template.templateId}/bookmark', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            }
        })
        .then(response => response.json())
        .then(data => {
            if (data.success) {
                location.reload();
            } else {
                alert(data.message || '북마크 처리 중 오류가 발생했습니다.');
            }
        })
        .catch(error => {
            console.error('Error:', error);
            alert('북마크 처리 중 오류가 발생했습니다.');
        });
    }
    
    function handleContactSeller(button) {
        const templateId = button.getAttribute('data-template-id');
        const sellerId = button.getAttribute('data-seller-id');
        
        console.log('handleContactSeller 호출:', 'templateId:', templateId, 'sellerId:', sellerId);
        
        // sellerId 유효성 검사
        if (!sellerId || sellerId.trim() === '') {
            alert('판매자 정보가 필요합니다.');
            console.error('Invalid sellerId (empty):', sellerId);
            return;
        }
        
        // 숫자로 변환
        const sellerIdNum = Number(sellerId);
        if (isNaN(sellerIdNum) || sellerIdNum <= 0) {
            alert('유효하지 않은 판매자 정보입니다.');
            console.error('Invalid sellerId (not a number or <= 0):', sellerId, '->', sellerIdNum);
            return;
        }
        
        // templateId 처리 (null 가능)
        let templateIdValue = null;
        if (templateId && templateId.trim() !== '') {
            const templateIdNum = Number(templateId);
            if (!isNaN(templateIdNum) && templateIdNum > 0) {
                templateIdValue = templateIdNum;
            }
        }
        
        // openChatWithSeller 호출
        if (typeof openChatWithSeller === 'function') {
            openChatWithSeller(templateIdValue, sellerIdNum);
        } else {
            alert('채팅 기능을 사용할 수 없습니다. 페이지를 새로고침해주세요.');
            console.error('openChatWithSeller function not found');
        }
    }
    
    // 이미지 에러 핸들러
    function handleImageError(img) {
        if (!img) return;
        if (img.dataset.errorHandled === 'true') return;
        img.dataset.errorHandled = 'true';
        img.onerror = null;
        img.style.display = 'none';
        
        const parent = img.parentElement;
        if (!parent) return;
        if (parent.querySelector('.image-error-placeholder')) return;
        
        const defaultDiv = document.createElement('div');
        defaultDiv.className = 'image-error-placeholder w-full h-full bg-gradient-to-br from-blue-50 to-purple-50 flex items-center justify-center';
        
        const icon = document.createElement('i');
        icon.setAttribute('data-lucide', 'file-code');
        icon.className = 'h-8 w-8 text-gray-400';
        
        defaultDiv.appendChild(icon);
        parent.appendChild(defaultDiv);
        
        if (typeof lucide !== 'undefined') {
            lucide.createIcons();
        }
    }
    
    // 페이지 로드 시 모든 이미지에 에러 핸들러 추가
    document.addEventListener('DOMContentLoaded', function() {
        document.querySelectorAll('img').forEach(function(img) {
            if (!img.onerror) {
                img.onerror = function() {
                    handleImageError(this);
                };
            }
        });
    });
    
</script>

<jsp:include page="../layout/footer.jsp" />

