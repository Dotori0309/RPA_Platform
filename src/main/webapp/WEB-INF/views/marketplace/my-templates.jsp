<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<c:set var="pageTitle" value="내 템플릿 관리" />
<jsp:include page="../layout/header.jsp" />

<div class="min-h-screen bg-background">
    <div class="container mx-auto px-4 py-6 max-w-7xl">
        <!-- 성공 메시지 표시 -->
        <c:if test="${not empty sessionScope.successMessage}">
            <div class="mb-4 p-4 bg-green-50 border border-green-200 rounded-md text-green-800" id="successMessage">
                ${sessionScope.successMessage}
                <button onclick="document.getElementById('successMessage').remove();" class="float-right text-green-600 hover:text-green-800">×</button>
            </div>
            <c:remove var="successMessage" scope="session" />
        </c:if>
        
        <!-- 에러 메시지 표시 -->
        <c:if test="${not empty param.error}">
            <div class="mb-4 p-4 bg-red-50 border border-red-200 rounded-md text-red-800">
                ${param.error}
            </div>
        </c:if>
        
        <div class="mb-6">
            <h1 class="text-2xl font-bold mb-2">내 템플릿 관리</h1>
            <p class="text-gray-600">등록한 템플릿을 관리하고 통계를 확인하세요.</p>
        </div>

        <!-- 통계 카드 -->
        <div class="grid grid-cols-1 md:grid-cols-4 gap-4 mb-6">
            <div class="bg-white rounded-lg border p-4 shadow-sm">
                <div class="text-sm text-gray-600 mb-1">등록한 템플릿</div>
                <div class="text-2xl font-bold">${loginUser.templateCount != null ? loginUser.templateCount : 0}</div>
            </div>
            <div class="bg-white rounded-lg border p-4 shadow-sm">
                <div class="text-sm text-gray-600 mb-1">총 판매액</div>
                <div class="text-2xl font-bold">
                    <fmt:formatNumber value="${loginUser.totalSales != null ? loginUser.totalSales : 0}" pattern="#,###" />원
                </div>
            </div>
            <div class="bg-white rounded-lg border p-4 shadow-sm">
                <div class="text-sm text-gray-600 mb-1">총 다운로드</div>
                <div class="text-2xl font-bold">${totalDownloads}</div>
            </div>
            <div class="bg-white rounded-lg border p-4 shadow-sm">
                <div class="text-sm text-gray-600 mb-1">총 좋아요</div>
                <div class="text-2xl font-bold">${totalLikes}</div>
            </div>
        </div>

        <!-- 탭 -->
        <div class="bg-white rounded-lg border p-4 shadow-sm mb-6">
            <div class="flex border-b">
                <button onclick="switchTab('my')" id="tab-my" class="px-4 py-2 font-medium ${param.tab == null || param.tab == 'my' ? 'text-blue-600 border-b-2 border-blue-600' : 'text-gray-600 hover:text-gray-900'}">
                    내 템플릿
                </button>
                <button onclick="switchTab('published')" id="tab-published" class="px-4 py-2 font-medium ${param.tab == 'published' ? 'text-blue-600 border-b-2 border-blue-600' : 'text-gray-600 hover:text-gray-900'}">
                    등록한 템플릿
                </button>
            </div>
        </div>

        <!-- 필터 및 정렬 -->
        <div class="bg-white rounded-lg border p-4 shadow-sm mb-6">
            <div class="flex flex-wrap items-center gap-4">
                <div class="flex items-center gap-2">
                    <label class="text-sm font-medium">상태:</label>
                    <select id="statusFilter" class="px-3 py-1 border rounded-md text-sm" onchange="filterTemplates()">
                        <option value="" ${param.status == null || param.status == '' ? 'selected' : ''}>전체</option>
                        <option value="임시저장" ${param.status == '임시저장' ? 'selected' : ''}>임시저장</option>
                        <option value="판매중" ${param.status == '판매중' ? 'selected' : ''}>판매중</option>
                        <option value="무료" ${param.status == '무료' ? 'selected' : ''}>무료</option>
                        <option value="프리미엄" ${param.status == '프리미엄' ? 'selected' : ''}>프리미엄</option>
                        <option value="판매중지" ${param.status == '판매중지' ? 'selected' : ''}>판매중지</option>
                    </select>
                </div>
                <div class="flex items-center gap-2">
                    <label class="text-sm font-medium">정렬:</label>
                    <select id="sortFilter" class="px-3 py-1 border rounded-md text-sm" onchange="filterTemplates()">
                        <option value="latest" ${param.sort == null || param.sort == '' || param.sort == 'latest' ? 'selected' : ''}>최신순</option>
                        <option value="popular" ${param.sort == 'popular' ? 'selected' : ''}>인기순</option>
                        <option value="downloads" ${param.sort == 'downloads' ? 'selected' : ''}>다운로드순</option>
                    </select>
                </div>
                <div class="flex-1"></div>
                <a href="/marketplace/new" class="px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 text-sm">
                    <i data-lucide="plus" class="h-4 w-4 inline mr-1"></i>
                    새 템플릿 등록
                </a>
            </div>
        </div>

        <!-- 템플릿 목록 -->
        <div id="template-list" class="space-y-4">
            <c:choose>
                <c:when test="${myTemplates != null && myTemplates.size() > 0}">
                    <c:forEach items="${myTemplates}" var="template">
                        <c:set var="showTemplate" value="false" />
                        <c:choose>
                            <c:when test="${param.tab == null || param.tab == 'my'}">
                                <%-- 내 템플릿: 해당 유저의 모든 템플릿 표시 (blocksData 유무, 상태 상관없이) --%>
                                <c:set var="showTemplate" value="true" />
                            </c:when>
                            <c:when test="${param.tab == 'published'}">
                                <%-- 등록한 템플릿: 게시글로 올린 템플릿만 (임시저장 제외, JSON 있어야 함) --%>
                                <c:if test="${template.status != '임시저장' && template.blocksData != null && !template.blocksData.isEmpty()}">
                                    <c:set var="showTemplate" value="true" />
                                </c:if>
                            </c:when>
                        </c:choose>
                        <c:if test="${showTemplate}">
                        <div class="template-item bg-white rounded-lg border p-4 shadow-sm hover:shadow-lg transition-shadow" 
                             data-status="${template.status}">
                            <div class="flex gap-4">
                                <a href="/marketplace/post/${template.templateId}" class="w-32 h-32 shrink-0 rounded-lg overflow-hidden border">
                                    <c:choose>
                                        <c:when test="${template.thumbnailUrl != null && !template.thumbnailUrl.isEmpty()}">
                                            <img src="${template.thumbnailUrl}" alt="${template.title}" class="w-full h-full object-cover" onerror="handleImageError(this)" />
                                        </c:when>
                                        <c:otherwise>
                                            <div class="w-full h-full bg-gradient-to-br from-blue-100 to-purple-100 flex items-center justify-center">
                                                <i data-lucide="file-code" class="h-8 w-8 text-gray-400"></i>
                                            </div>
                                        </c:otherwise>
                                    </c:choose>
                                </a>
                                <div class="flex-1 flex flex-col justify-between">
                                    <div>
                                        <div class="flex items-start justify-between gap-2">
                                            <div>
                                                <a href="/marketplace/post/${template.templateId}">
                                                    <h3 class="font-semibold text-lg hover:underline">${template.title}</h3>
                                                </a>
                                                <p class="mt-1 text-sm text-gray-600 line-clamp-2">${template.description}</p>
                                                <div class="mt-2 flex items-center gap-3 text-xs text-gray-500">
                                                    <span>조회 ${template.viewCount}</span>
                                                    <span>·</span>
                                                    <span>다운로드 ${template.downloadCount}</span>
                                                    <span>·</span>
                                                    <span>좋아요 ${template.likeCount}</span>
                                                    <span>·</span>
                                                    <span>${template.createdAtDisplay != null ? template.createdAtDisplay : ''}</span>
                                                </div>
                                            </div>
                                            <div class="flex flex-col items-end gap-2">
                                                <div class="flex flex-col items-end gap-1">
                                                    <%-- 게시 여부 표시 --%>
                                                    <c:choose>
                                                        <c:when test="${template.status == '임시저장'}">
                                                            <span class="inline-flex items-center px-2 py-1 rounded text-xs bg-gray-100 text-gray-600">
                                                                <i data-lucide="eye-off" class="h-3 w-3 mr-1"></i>
                                                                게시 안됨
                                                            </span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="inline-flex items-center px-2 py-1 rounded text-xs bg-green-100 text-green-700">
                                                                <i data-lucide="eye" class="h-3 w-3 mr-1"></i>
                                                                게시됨
                                                            </span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                    <%-- 상태 표시 --%>
                                                    <span class="inline-flex items-center px-2 py-1 rounded text-xs 
                                                        ${template.status == '판매중' ? 'bg-green-100 text-green-700' : ''}
                                                        ${template.status == '무료' ? 'bg-blue-100 text-blue-700' : ''}
                                                        ${template.status == '프리미엄' ? 'bg-purple-100 text-purple-700' : ''}
                                                        ${template.status == '판매중지' ? 'bg-gray-100 text-gray-700' : ''}
                                                        ${template.status == '임시저장' ? 'bg-yellow-100 text-yellow-700' : 'bg-gray-100 text-gray-700'}">
                                                        ${template.status}
                                                    </span>
                                                </div>
                                                <div class="flex gap-1">
                                                    <c:choose>
                                                        <c:when test="${template.status == '임시저장'}">
                                                            <%-- 게시 안됨: 수정하기, 게시하기 버튼 --%>
                                                            <a href="/?loadTemplate=${template.templateId}" 
                                                               class="p-2 hover:bg-gray-100 rounded text-blue-600" 
                                                               title="수정하기">
                                                                <i data-lucide="edit" class="h-4 w-4"></i>
                                                            </a>
                                                            <a href="/marketplace/new?templateId=${template.templateId}" 
                                                               class="p-2 hover:bg-gray-100 rounded text-green-600" 
                                                               title="게시하기">
                                                                <i data-lucide="upload" class="h-4 w-4"></i>
                                                            </a>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <%-- 게시됨: 수정하기 버튼 --%>
                                                            <a href="/marketplace/post/${template.templateId}/edit" 
                                                               class="p-2 hover:bg-gray-100 rounded text-blue-600" 
                                                               title="수정">
                                                                <i data-lucide="edit" class="h-4 w-4"></i>
                                                            </a>
                                                        </c:otherwise>
                                                    </c:choose>
                                                    <button onclick="deleteTemplate(${template.templateId})" 
                                                            class="p-2 hover:bg-gray-100 rounded text-red-600" 
                                                            title="삭제">
                                                        <i data-lucide="trash-2" class="h-4 w-4"></i>
                                                    </button>
                                                </div>
                                            </div>
                                        </div>
                                        <div class="mt-2 flex flex-wrap gap-1">
                                            <c:forEach items="${template.tags}" var="tag">
                                                <span class="inline-block px-2 py-1 text-xs border rounded cursor-pointer hover:bg-blue-50">#${tag}</span>
                                            </c:forEach>
                                        </div>
                                    </div>
                                    <div class="mt-3 flex items-center justify-between">
                                        <div class="text-lg font-bold">
                                            <c:choose>
                                                <c:when test="${template.price == null || template.price == 0}">
                                                    무료
                                                </c:when>
                                                <c:otherwise>
                                                    <fmt:formatNumber value="${template.price}" pattern="#,###" />원
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                        </c:if>
                    </c:forEach>
                    <c:set var="hasVisibleTemplates" value="false" />
                    <c:forEach items="${myTemplates}" var="template">
                        <c:choose>
                            <c:when test="${param.tab == null || param.tab == 'my'}">
                                <%-- 내 템플릿: 해당 유저의 모든 템플릿 표시 --%>
                                <c:set var="hasVisibleTemplates" value="true" />
                            </c:when>
                            <c:when test="${param.tab == 'published'}">
                                <%-- 등록한 템플릿: 게시글로 올린 템플릿만 (임시저장 제외, JSON 있어야 함) --%>
                                <c:if test="${template.status != '임시저장' && template.blocksData != null && !template.blocksData.isEmpty()}">
                                    <c:set var="hasVisibleTemplates" value="true" />
                                </c:if>
                            </c:when>
                        </c:choose>
                    </c:forEach>
                    <c:if test="${!hasVisibleTemplates}">
                        <div class="bg-white rounded-lg border p-12 text-center">
                            <i data-lucide="file-x" class="h-16 w-16 text-gray-400 mx-auto mb-4"></i>
                            <h3 class="text-lg font-semibold mb-2">템플릿이 없습니다</h3>
                            <p class="text-gray-600 mb-4">
                                <c:choose>
                                    <c:when test="${param.tab == 'published'}">
                                        등록한 템플릿이 없습니다.
                                    </c:when>
                                    <c:otherwise>
                                        내 템플릿이 없습니다.
                                    </c:otherwise>
                                </c:choose>
                            </p>
                            <a href="/marketplace/new" class="inline-block px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700">
                                템플릿 등록하기
                            </a>
                        </div>
                    </c:if>
                </c:when>
                <c:otherwise>
                    <div class="bg-white rounded-lg border p-12 text-center">
                        <i data-lucide="file-x" class="h-16 w-16 text-gray-400 mx-auto mb-4"></i>
                        <h3 class="text-lg font-semibold mb-2" id="empty-message">템플릿이 없습니다</h3>
                        <p class="text-gray-600 mb-4" id="empty-description">첫 템플릿을 등록해보세요!</p>
                        <a href="/marketplace/new" class="inline-block px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700">
                            템플릿 등록하기
                        </a>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>

<script>
    function switchTab(tab) {
        const status = document.getElementById('statusFilter').value;
        const sort = document.getElementById('sortFilter').value;
        const params = new URLSearchParams();
        params.append('tab', tab);
        if (status) params.append('status', status);
        if (sort) params.append('sort', sort);
        window.location.href = '/marketplace/my?' + params.toString();
    }

    function filterTemplates() {
        const status = document.getElementById('statusFilter').value;
        const sort = document.getElementById('sortFilter').value;
        const params = new URLSearchParams();
        const currentTab = new URLSearchParams(window.location.search).get('tab') || 'my';
        params.append('tab', currentTab);
        if (status) params.append('status', status);
        if (sort) params.append('sort', sort);
        window.location.href = '/marketplace/my?' + params.toString();
    }


    function deleteTemplate(templateId) {
        if (confirm('정말 이 템플릿을 삭제하시겠습니까?')) {
            fetch('/marketplace/post/' + templateId, {
                method: 'DELETE',
                headers: {
                    'Content-Type': 'application/json'
                },
                credentials: 'include'
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    location.reload();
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

    lucide.createIcons();
</script>

<jsp:include page="../layout/footer.jsp" />

