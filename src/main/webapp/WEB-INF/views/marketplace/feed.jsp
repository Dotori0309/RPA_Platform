<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<c:set var="pageTitle" value="템플릿 마켓" />
<jsp:include page="../layout/header.jsp" />

<div class="min-h-screen bg-background">
    <!-- Header -->
    <header class="sticky top-0 z-50 border-b bg-card/95 backdrop-blur supports-[backdrop-filter]:bg-card/60">
        <div class="container mx-auto flex h-16 items-center justify-between px-4">
            <div class="flex items-center gap-6">
                <a href="/" class="flex items-center gap-2">
                    <div class="flex h-9 w-9 items-center justify-center rounded-lg bg-blue-600 text-white font-bold">
                        BM
                    </div>
                    <span class="font-semibold text-xl">템플릿 마켓</span>
                </a>
                <nav class="hidden md:flex gap-6">
                    <a href="/marketplace" class="text-sm font-medium text-blue-600">템플릿</a>
                    <a href="/marketplace/community" class="text-sm font-medium text-gray-600 hover:text-gray-900 transition-colors">커뮤니티</a>
                    <a href="/" class="text-sm font-medium text-gray-600 hover:text-gray-900 transition-colors">블록 에디터</a>
                    <a href="/marketplace/json-to-code" class="text-sm font-medium text-gray-600 hover:text-gray-900 transition-colors">JSON 변환</a>
                </nav>
            </div>
            <div class="flex items-center gap-3">
                <div class="relative hidden sm:block">
                    <i data-lucide="search" class="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-gray-500"></i>
                    <input
                            type="text"
                            id="searchInput"
                            placeholder="어떤 자동화 템플릿을 찾으시나요?"
                            class="w-64 pl-9 pr-3 py-2 border rounded-md text-sm focus:outline-none focus:ring-2 focus:ring-blue-500"
                            value="${searchQuery != null ? searchQuery : ''}"
                    />
                </div>

                <a href="/marketplace/new">
                    <button class="inline-flex items-center px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 text-sm">
                        <i data-lucide="plus" class="h-4 w-4 mr-1"></i>
                        템플릿 등록
                    </button>
                </a>

                <!-- 로그인 / 프로필 영역 -->
                <c:choose>
                    <c:when test="${not empty loginUser}">
                        <div class="relative" id="userMenuContainer">
                            <button
                                    type="button"
                                    class="h-8 w-8 rounded-full bg-gradient-to-br from-blue-500 to-purple-500 cursor-pointer shadow-sm flex items-center justify-center text-xs font-semibold text-white overflow-hidden"
                                    onclick="toggleUserMenu()"
                            >
                                <c:choose>
                                    <c:when test="${loginUser.avatarUrl != null && !empty loginUser.avatarUrl}">
                                        <img src="${loginUser.avatarUrl}" alt="프로필" class="w-full h-full object-cover">
                                    </c:when>
                                    <c:otherwise>
                                        <span class="sr-only">사용자 메뉴</span>
                                    </c:otherwise>
                                </c:choose>
                            </button>

                            <div
                                    id="userMenu"
                                    class="absolute right-0 mt-2 w-40 bg-white border border-gray-200 rounded-md shadow-lg py-1 text-sm hidden"
                            >
                                <a href="/marketplace/profile" class="block px-4 py-2 hover:bg-gray-100">
                                    내 정보
                                </a>
                                <a href="/marketplace/my" class="block px-4 py-2 hover:bg-gray-100">
                                    내 템플릿
                                </a>
                                <a href="/" class="block px-4 py-2 hover:bg-gray-100">
                                    블록 에디터
                                </a>
                                <button
                                        type="button"
                                        class="w-full text-left px-4 py-2 hover:bg-gray-100"
                                        onclick="document.getElementById('logoutForm').submit()"
                                >
                                    로그아웃
                                </button>
                            </div>
                        </div>
                    </c:when>

                </c:choose>

            </div>
        </div>
    </header>

    <!-- 로그아웃용 숨김 폼 -->
    <form id="logoutForm" method="post" action="/logout" class="hidden"></form>

    <div class="container mx-auto px-4 py-6">
        <div class="grid grid-cols-1 lg:grid-cols-12 gap-6">
            <!-- Left Sidebar : 필터 / 인기검색어 / 안전거래 -->
            <aside class="hidden lg:block lg:col-span-3">
                <div class="bg-white rounded-lg border p-4 shadow-sm">
                    <h3 class="font-semibold mb-3 flex items-center gap-2">
                        <i data-lucide="tag" class="h-4 w-4 text-blue-600"></i>
                        카테고리
                    </h3>
                    <div class="flex flex-wrap gap-2">
                        <button
                                onclick="setCategory('')"
                                class="px-3 py-1 text-xs border rounded-md hover:bg-gray-50 ${currentCategory == null || currentCategory == '' ? 'bg-blue-600 text-white border-blue-600' : ''}"
                                id="cat-all"
                        >
                                전체
                        </button>
                        <c:forEach items="${categories}" var="cat">
                            <c:if test="${cat.slug != 'all'}">
                                <button
                                        onclick="setCategory('${cat.name}')"
                                        class="px-3 py-1 text-xs border rounded-md hover:bg-gray-50 ${currentCategory == cat.name ? 'bg-blue-600 text-white border-blue-600' : ''}"
                                        id="cat-${cat.name}"
                                >
                                        ${cat.name}
                                </button>
                            </c:if>
                        </c:forEach>
                    </div>
                </div>

                <div class="bg-white rounded-lg border p-4 shadow-sm mt-4">
                    <h3 class="font-semibold mb-4 flex items-center gap-2">
                        <i data-lucide="trending-up" class="h-4 w-4 text-blue-600"></i>
                        인기 검색어
                    </h3>
                    <div class="flex flex-wrap gap-2">
                        <c:set var="trendingSearches" value="${['데이터 수집', '파일 정리', '웹 자동화', '이메일 발송', 'API 호출', '데이터베이스', '이미지 변환', '스케줄 작업']}" />
                        <c:forEach items="${trendingSearches}" var="keyword">
                            <button
                                    onclick="setSearch('${keyword}')"
                                    class="px-3 py-1 text-xs border rounded-md hover:bg-gray-50"
                            >
                                #${keyword}
                            </button>
                        </c:forEach>
                    </div>
                </div>


            </aside>

            <!-- Main Market -->
            <main class="lg:col-span-6">
                <div class="w-full">
                    <div class="flex border-b">
                    </div>

                    <div id="tab-content-recent" class="mt-4">
                        <div class="space-y-4">
                            <c:choose>
                                <c:when test="${products != null && products.size() > 0}">
                                    <c:forEach items="${products}" var="product">
                                        <div class="bg-white rounded-lg border p-4 shadow-sm hover:shadow-lg transition-shadow">
                                            <div class="flex gap-4">
                                                <!-- 썸네일 -->
                                                <a href="/marketplace/post/${product.templateId}" class="w-32 h-32 shrink-0 rounded-lg overflow-hidden border">
                                                    <c:choose>
                                                        <c:when test="${product.thumbnailUrl != null && !product.thumbnailUrl.isEmpty()}">
                                                            <img
                                                                    src="${product.thumbnailUrl}"
                                                                    alt="${product.title}"
                                                                    class="w-full h-full object-cover"
                                                                    onerror="handleImageError(this)"
                                                            />
                                                        </c:when>
                                                        <c:otherwise>
                                                            <div class="w-full h-full bg-gradient-to-br from-blue-50 to-purple-50 flex items-center justify-center image-error-placeholder">
                                                                <i data-lucide="file-code" class="h-8 w-8 text-gray-400"></i>
                                                            </div>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </a>

                                                <!-- 내용 -->
                                                <div class="flex-1 flex flex-col justify-between">
                                                    <div>
                                                        <div class="flex items-start justify-between gap-2">
                                                            <div>
                                                                <a href="/marketplace/post/${product.templateId}">
                                                                    <h3 class="font-semibold text-[15px] line-clamp-2 hover:underline">
                                                                            <c:out value="${product.title}" />
                                                                    </h3>
                                                                </a>
                                                                <p class="mt-1 text-lg font-bold">
                                                                    <c:choose>
                                                                        <c:when test="${product.price == null || product.price == 0}">
                                                                            무료
                                                                        </c:when>
                                                                        <c:otherwise>
                                                                            <fmt:formatNumber value="${product.price}" pattern="#,###" />원
                                                                        </c:otherwise>
                                                                    </c:choose>
                                                                </p>
                                                                <div class="mt-1 flex items-center gap-2 text-xs text-gray-500">
                                                                    <span>${product.createdAtDisplay != null ? product.createdAtDisplay : ''}</span>
                                                                    <span>· 조회 ${product.viewCount != null ? product.viewCount : 0}</span>
                                                                    <span>· 다운로드 ${product.downloadCount != null ? product.downloadCount : 0}</span>
                                                                </div>
                                                            </div>
                                                            <div class="flex flex-col items-end gap-1">
                                                                <span class="inline-flex items-center px-2 py-1 rounded text-xs ${product.status == '판매중' ? 'bg-blue-100 text-blue-700' : product.status == '무료' ? 'bg-green-100 text-green-700' : product.status == '프리미엄' ? 'bg-purple-100 text-purple-700' : 'bg-gray-100 text-gray-700'}">
                                                                        ${product.status}
                                                                </span>
                                                                <div class="relative">
                                                                    <button onclick="toggleTemplateMenu(${product.templateId})" class="p-1 hover:bg-gray-100 rounded">
                                                                        <i data-lucide="more-vertical" class="h-4 w-4"></i>
                                                                    </button>
                                                                    <div id="template-menu-${product.templateId}" class="hidden absolute right-0 mt-1 w-32 bg-white border border-gray-200 rounded-md shadow-lg py-1 text-xs z-10">
                                                                        <a href="/marketplace/post/${product.templateId}" class="block px-3 py-2 hover:bg-gray-100">상세보기</a>
                                                                        <c:if test="${loginUser != null && loginUser.userId == product.userId}">
                                                                            <a href="/marketplace/post/${product.templateId}/edit" class="block px-3 py-2 hover:bg-gray-100">수정</a>
                                                                            <button onclick="deleteTemplate(${product.templateId})" class="w-full text-left px-3 py-2 hover:bg-gray-100 text-red-600">삭제</button>
                                                                        </c:if>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                        </div>

                                                        <!-- 태그 -->
                                                        <div class="mt-2 flex flex-wrap gap-1">
                                                            <c:forEach items="${product.tags}" var="tag">
                                                                <span class="inline-block px-2 py-1 text-xs border rounded cursor-pointer hover:bg-blue-50">
                                                                    #<c:out value="${tag}" />
                                                                </span>
                                                            </c:forEach>
                                                        </div>
                                                    </div>

                                                    <!-- 하단: 판매자 & 액션 -->
                                                    <div class="mt-3 flex items-center justify-between">
                                                        <c:choose>
                                                            <c:when test="${product.author != null && product.author.displayName != null && !product.author.displayName.isEmpty()}">
                                                                <c:choose>
                                                                    <c:when test="${product.author.username != null && !product.author.username.isEmpty()}">
                                                                        <a
                                                                                href="/marketplace/user/${product.author.username}"
                                                                                class="flex items-center gap-2"
                                                                        >
                                                                            <div class="h-7 w-7 rounded-full bg-gradient-to-br from-blue-500 to-purple-500 overflow-hidden">
                                                                                <c:if test="${product.author.avatarUrl != null && !empty product.author.avatarUrl}">
                                                                                    <img src="${product.author.avatarUrl}" alt="프로필" class="w-full h-full object-cover">
                                                                                </c:if>
                                                                            </div>
                                                                            <div class="text-xs">
                                                                                <p class="font-medium leading-none">
                                                                                        <c:choose>
                                                                                            <c:when test="${product.author.displayName != null && !empty product.author.displayName}">
                                                                                                <c:out value="${product.author.displayName}" />
                                                                                            </c:when>
                                                                                            <c:when test="${product.author.email != null && !empty product.author.email}">
                                                                                                <c:out value="${product.author.email}" />
                                                                                            </c:when>
                                                                                            <c:otherwise>
                                                                                                사용자
                                                                                            </c:otherwise>
                                                                                        </c:choose>
                                                                                </p>
                                                                                <p class="text-[11px] text-gray-500">
                                                                                        제작자
                                                                                </p>
                                                                            </div>
                                                                        </a>
                                                                    </c:when>
                                                                    <c:otherwise>
                                                                        <div class="flex items-center gap-2">
                                                                            <div class="h-7 w-7 rounded-full bg-gradient-to-br from-blue-500 to-purple-500 overflow-hidden">
                                                                                <c:if test="${product.author.avatarUrl != null && !empty product.author.avatarUrl}">
                                                                                    <img src="${product.author.avatarUrl}" alt="프로필" class="w-full h-full object-cover">
                                                                                </c:if>
                                                                            </div>
                                                                            <div class="text-xs">
                                                                                <p class="font-medium leading-none">
                                                                                        <c:choose>
                                                                                            <c:when test="${product.author.displayName != null && !empty product.author.displayName}">
                                                                                                <c:out value="${product.author.displayName}" />
                                                                                            </c:when>
                                                                                            <c:when test="${product.author.email != null && !empty product.author.email}">
                                                                                                <c:out value="${product.author.email}" />
                                                                                            </c:when>
                                                                                            <c:otherwise>
                                                                                                사용자
                                                                                            </c:otherwise>
                                                                                        </c:choose>
                                                                                </p>
                                                                                <p class="text-[11px] text-gray-500">
                                                                                        제작자
                                                                                </p>
                                                                            </div>
                                                                        </div>
                                                                    </c:otherwise>
                                                                </c:choose>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <div class="flex items-center gap-2">
                                                                    <div class="h-7 w-7 rounded-full bg-gradient-to-br from-blue-500 to-purple-500 overflow-hidden"></div>
                                                                    <div class="text-xs">
                                                                        <p class="font-medium leading-none">알 수 없음</p>
                                                                    </div>
                                                                </div>
                                                            </c:otherwise>
                                                        </c:choose>

                                                        <div class="flex items-center gap-2 text-xs text-gray-500">
                                                            <button class="flex items-center gap-1.5 px-2 py-1 hover:bg-gray-100 rounded ${product.isLiked != null && product.isLiked ? 'text-red-500' : ''}" onclick="toggleLike('${product.templateId}')">
                                                                <i data-lucide="heart" class="h-4 w-4 ${product.isLiked != null && product.isLiked ? 'fill-current' : ''}"></i>
                                                                    ${product.likeCount != null ? product.likeCount : 0}
                                                            </button>
                                                            <a href="/marketplace/post/${product.templateId}#comments" class="flex items-center gap-1.5 px-2 py-1 hover:bg-gray-100 rounded">
                                                                <i data-lucide="message-square" class="h-4 w-4"></i>
                                                                    ${product.commentCount != null ? product.commentCount : 0}
                                                            </a>
                                                            <button class="p-2 hover:bg-gray-100 rounded ${product.isBookmarked != null && product.isBookmarked ? 'text-blue-600' : ''}" onclick="toggleBookmark('${product.templateId}')">
                                                                <i data-lucide="bookmark" class="h-4 w-4 ${product.isBookmarked != null && product.isBookmarked ? 'fill-current' : ''}"></i>
                                                            </button>
                                                            <button class="p-2 hover:bg-gray-100 rounded">
                                                                <i data-lucide="share-2" class="h-4 w-4"></i>
                                                            </button>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </c:forEach>
                                    
                                    <!-- 페이징 UI -->
                                    <c:if test="${totalPages != null && totalPages > 1}">
                                        <div class="mt-6 flex justify-center items-center gap-2">
                                            <!-- 이전 페이지 -->
                                            <c:if test="${hasPrev != null && hasPrev}">
                                                <c:url var="prevUrl" value="">
                                                    <c:param name="page" value="${currentPage - 1}" />
                                                    <c:if test="${currentCategory != null && !currentCategory.isEmpty()}">
                                                        <c:param name="category" value="${currentCategory}" />
                                                    </c:if>
                                                    <c:if test="${currentSearch != null && !currentSearch.isEmpty()}">
                                                        <c:param name="search" value="${currentSearch}" />
                                                    </c:if>
                                                    <c:if test="${currentSort != null}">
                                                        <c:param name="sort" value="${currentSort}" />
                                                    </c:if>
                                                </c:url>
                                                <a href="${prevUrl}" class="px-3 py-2 border rounded-md hover:bg-gray-50">
                                                    <i data-lucide="chevron-left" class="h-4 w-4"></i>
                                                </a>
                                            </c:if>
                                            
                                            <!-- 페이지 번호 -->
                                            <c:set var="startPage" value="${currentPage > 2 ? currentPage - 2 : 0}" />
                                            <c:set var="endPage" value="${currentPage + 2 < totalPages ? currentPage + 2 : totalPages - 1}" />
                                            <c:forEach var="pageNum" begin="${startPage}" end="${endPage}">
                                                <c:url var="pageUrl" value="">
                                                    <c:param name="page" value="${pageNum}" />
                                                    <c:if test="${currentCategory != null && !currentCategory.isEmpty()}">
                                                        <c:param name="category" value="${currentCategory}" />
                                                    </c:if>
                                                    <c:if test="${currentSearch != null && !currentSearch.isEmpty()}">
                                                        <c:param name="search" value="${currentSearch}" />
                                                    </c:if>
                                                    <c:if test="${currentSort != null}">
                                                        <c:param name="sort" value="${currentSort}" />
                                                    </c:if>
                                                </c:url>
                                                <c:choose>
                                                    <c:when test="${pageNum == currentPage}">
                                                        <span class="px-3 py-2 bg-blue-600 text-white rounded-md">${pageNum + 1}</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <a href="${pageUrl}" class="px-3 py-2 border rounded-md hover:bg-gray-50">${pageNum + 1}</a>
                                                    </c:otherwise>
                                                </c:choose>
                                            </c:forEach>
                                            
                                            <!-- 다음 페이지 -->
                                            <c:if test="${hasNext != null && hasNext}">
                                                <c:url var="nextUrl" value="">
                                                    <c:param name="page" value="${currentPage + 1}" />
                                                    <c:if test="${currentCategory != null && !currentCategory.isEmpty()}">
                                                        <c:param name="category" value="${currentCategory}" />
                                                    </c:if>
                                                    <c:if test="${currentSearch != null && !currentSearch.isEmpty()}">
                                                        <c:param name="search" value="${currentSearch}" />
                                                    </c:if>
                                                    <c:if test="${currentSort != null}">
                                                        <c:param name="sort" value="${currentSort}" />
                                                    </c:if>
                                                </c:url>
                                                <a href="${nextUrl}" class="px-3 py-2 border rounded-md hover:bg-gray-50">
                                                    <i data-lucide="chevron-right" class="h-4 w-4"></i>
                                                </a>
                                            </c:if>
                                        </div>
                                        
                                        <!-- 페이지 정보 -->
                                        <div class="mt-2 text-center text-sm text-gray-500">
                                            총 <c:out value="${totalCount}" />개의 템플릿 (<c:out value="${currentPage + 1}" /> / <c:out value="${totalPages}" /> 페이지)
                                        </div>
                                    </c:if>
                                </c:when>
                                <c:otherwise>
                                    <!-- 템플릿이 없을 때 -->
                                    <div class="bg-white rounded-lg border p-12 text-center">
                                        <i data-lucide="file-x" class="h-16 w-16 text-gray-400 mx-auto mb-4"></i>
                                        <h3 class="text-lg font-semibold mb-2">템플릿이 없습니다</h3>
                                        <p class="text-gray-600 mb-4">
                                            <c:if test="${currentCategory != null && currentCategory != ''}">
                                                "${currentCategory}" 카테고리에 등록된 템플릿이 없습니다.
                                            </c:if>
                                            <c:if test="${currentCategory == null || currentCategory == ''}">
                                                등록된 템플릿이 없습니다.
                                            </c:if>
                                        </p>
                                        <c:if test="${loginUser != null}">
                                            <a href="/marketplace/new" class="inline-block px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700">
                                                템플릿 등록하기
                                            </a>
                                        </c:if>
                                    </div>
                                </c:otherwise>
                            </c:choose>

                            <!-- Load More -->
                            <button class="w-full py-3 border rounded-lg hover:bg-gray-50 flex items-center justify-center gap-2">
                                <i data-lucide="chevron-down" class="h-4 w-4"></i>
                                더 많은 템플릿 보기
                            </button>
                        </div>
                    </div>

                    <div id="tab-content-popular" class="mt-4 hidden">
                        <div class="bg-white rounded-lg border p-8 text-center shadow-sm">
                            <i data-lucide="trending-up" class="h-12 w-12 mx-auto text-gray-400 mb-4"></i>
                            <h3 class="font-semibold text-lg mb-2">인기 템플릿 준비 중</h3>
                            <p class="text-gray-500 text-sm">
                                곧 좋아요와 다운로드가 많은 인기 템플릿을 모아서 보여드릴 예정입니다.
                            </p>
                        </div>
                    </div>

                </div>
            </main>

            <!-- Right Sidebar : 간단 안내 / 숫자 / 마켓 소개 -->
            <aside class="hidden xl:block xl:col-span-3">
                <div class="bg-gradient-to-br from-blue-50 to-purple-50 rounded-lg border border-blue-200 p-5">
                    <h3 class="font-semibold text-lg mb-2">템플릿 마켓에 오신 것을 환영합니다</h3>
                    <p class="text-sm text-gray-600 mb-4">
                        블록코딩으로 만든 자동화 워크플로 템플릿을 공유하고 구매해보세요. 수많은 자동화 솔루션을 만나보실 수 있습니다.
                    </p>
                    <div class="space-y-2 text-sm">
                        <div class="flex items-center justify-between">
                            <span class="text-gray-600">등록된 템플릿</span>
                            <span class="font-semibold">
                                <fmt:formatNumber value="${statistics.totalTemplates != null ? statistics.totalTemplates : 0}" pattern="#,###" />개
                            </span>
                        </div>
                        <div class="flex items-center justify-between">
                            <span class="text-gray-600">오늘 등록된 템플릿</span>
                            <span class="font-semibold">
                                <fmt:formatNumber value="${statistics.todayTemplates != null ? statistics.todayTemplates : 0}" pattern="#,###" />개
                            </span>
                        </div>
                        <div class="flex items-center justify-between">
                            <span class="text-gray-600">총 다운로드</span>
                            <span class="font-semibold">
                                <fmt:formatNumber value="${statistics.totalDownloads != null ? statistics.totalDownloads : 0}" pattern="#,###" />회
                            </span>
                        </div>
                    </div>
                </div>

                <div class="bg-white rounded-lg border p-5 shadow-sm mt-4">
                    <h3 class="font-semibold mb-3 flex items-center gap-2">
                        <i data-lucide="lightbulb" class="h-4 w-4 text-blue-600"></i>
                        템플릿 사용 팁
                    </h3>
                    <ul class="space-y-2 text-xs text-gray-600">
                        <li>• 템플릿을 다운로드한 후 블록 에디터에서 열어 수정할 수 있습니다.</li>
                        <li>• 제작자의 프로필과 평점을 확인하여 신뢰할 수 있는 템플릿을 선택하세요.</li>
                        <li>• 무료 템플릿도 많으니 먼저 무료 템플릿으로 시작해보세요.</li>
                        <li>• 템플릿 구매 후 문의사항이 있으면 제작자에게 직접 문의하세요.</li>
                        <li>• 자신만의 템플릿을 만들어 판매하며 수익을 얻을 수도 있습니다.</li>
                    </ul>
                </div>
            </aside>
        </div>
    </div>
</div>

<script>
    let currentTab = 'recent';

    function setCategory(category) {
        const params = new URLSearchParams();
        if (category && category !== '전체') {
            params.append('category', category);
        }
        // 현재 검색어 유지
        const currentSearch = '${currentSearch != null ? currentSearch : ""}';
        if (currentSearch) {
            params.append('search', currentSearch);
        }
        window.location.href = '/marketplace' + (params.toString() ? '?' + params.toString() : '');
    }

    // 이미지 로드 에러 핸들러
    function handleImageError(img) {
        if (!img) return;
        
        // 무한 루프 방지
        if (img.dataset.errorHandled === 'true') return;
        img.dataset.errorHandled = 'true';
        img.onerror = null;
        
        // 즉시 이미지 숨기기 (타이밍 문제 해결)
        img.style.display = 'none';
        img.style.visibility = 'hidden';
        
        const parent = img.parentElement;
        if (!parent) return;
        
        // 이미 기본 이미지가 있으면 추가하지 않음
        if (parent.querySelector('.image-error-placeholder')) return;
        
        // 기본 이미지 div 생성
        const defaultDiv = document.createElement('div');
        defaultDiv.className = 'image-error-placeholder w-full h-full bg-gradient-to-br from-blue-50 to-purple-50 flex items-center justify-center';
        
        const icon = document.createElement('i');
        icon.setAttribute('data-lucide', 'file-code');
        icon.className = 'h-8 w-8 text-gray-400';
        
        defaultDiv.appendChild(icon);
        parent.appendChild(defaultDiv);
        
        // Lucide 아이콘 초기화
        if (typeof lucide !== 'undefined') {
            lucide.createIcons();
        }
    }
    
    // 이미지 로드 전에 에러 핸들러 미리 설정 (타이밍 문제 해결)
    function setupImageErrorHandlers() {
        document.querySelectorAll('img').forEach(function(img) {
            // 이미 에러 핸들러가 설정되어 있지 않은 경우에만 설정
            if (!img.dataset.errorHandlerSet) {
                img.dataset.errorHandlerSet = 'true';
                
                // 이미지가 로드되기 전에 에러 핸들러 설정
                if (!img.complete || img.naturalHeight === 0) {
                    // 이미지가 아직 로드되지 않은 경우
                    img.onerror = function() {
                        handleImageError(this);
                    };
                } else {
                    // 이미지가 이미 로드된 경우, 에러 상태 확인
                    if (img.naturalWidth === 0 || img.naturalHeight === 0) {
                        handleImageError(img);
                    }
                }
            }
        });
    }
    
    // 페이지 로드 시 이미지 에러 핸들러 설정
    document.addEventListener('DOMContentLoaded', function() {
        setupImageErrorHandlers();
    });
    
    // 동적으로 추가되는 이미지도 처리 (MutationObserver 사용)
    if (typeof MutationObserver !== 'undefined') {
        const observer = new MutationObserver(function(mutations) {
            mutations.forEach(function(mutation) {
                mutation.addedNodes.forEach(function(node) {
                    if (node.nodeType === 1) { // Element node
                        if (node.tagName === 'IMG') {
                            setupImageErrorHandlers();
                        } else if (node.querySelectorAll) {
                            const images = node.querySelectorAll('img');
                            if (images.length > 0) {
                                setupImageErrorHandlers();
                            }
                        }
                    }
                });
            });
        });
        
        observer.observe(document.body, {
            childList: true,
            subtree: true
        });
    }

    function toggleTemplateMenu(templateId) {
        const menu = document.getElementById('template-menu-' + templateId);
        if (!menu) {
            console.error('템플릿 메뉴를 찾을 수 없습니다:', 'template-menu-' + templateId);
            return;
        }
        // 다른 메뉴 닫기
        document.querySelectorAll('[id^="template-menu-"]').forEach(m => {
            if (m && m.id !== 'template-menu-' + templateId) {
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

    // 외부 클릭 시 메뉴 닫기
    document.addEventListener('click', function(e) {
        if (!e.target.closest('[id^="template-menu-"]') && !e.target.closest('button[onclick*="toggleTemplateMenu"]')) {
            document.querySelectorAll('[id^="template-menu-"]').forEach(m => {
                if (m) {
                    m.classList.add('hidden');
                }
            });
        }
    });

    function setSearch(keyword) {
        document.getElementById('searchInput').value = keyword;
        // 검색 실행
        const searchQuery = encodeURIComponent(keyword);
        window.location.href = '/marketplace?search=' + searchQuery;
    }

    // 검색 입력창에서 Enter 키 처리
    document.getElementById('searchInput').addEventListener('keypress', function(e) {
        if (e.key === 'Enter') {
            const searchQuery = encodeURIComponent(this.value);
            window.location.href = '/marketplace?search=' + searchQuery;
        }
    });

    function switchTab(tab) {
        currentTab = tab;
        const tabContentRecent = document.getElementById('tab-content-recent');
        const tabContentPopular = document.getElementById('tab-content-popular');
        const tabContentNearby = document.getElementById('tab-content-nearby');
        const tabRecent = document.getElementById('tab-recent');
        const tabPopular = document.getElementById('tab-popular');
        const tabNearby = document.getElementById('tab-nearby');
        const tabContent = document.getElementById('tab-content-' + tab);
        const activeTab = document.getElementById('tab-' + tab);
        
        if (tabContentRecent) tabContentRecent.classList.add('hidden');
        if (tabContentPopular) tabContentPopular.classList.add('hidden');
        if (tabContentNearby) tabContentNearby.classList.add('hidden');
        
        if (tabRecent) tabRecent.classList.remove('border-blue-600', 'text-blue-600');
        if (tabPopular) tabPopular.classList.remove('border-blue-600', 'text-blue-600');
        if (tabNearby) tabNearby.classList.remove('border-blue-600', 'text-blue-600');
        
        if (tabContent) tabContent.classList.remove('hidden');
        
        if (activeTab) {
            activeTab.classList.add('border-blue-600', 'text-blue-600');
        }

        lucide.createIcons();
    }

    function toggleLike(templateId) {
        fetch('/marketplace/post/' + templateId + '/like', {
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

    function toggleBookmark(templateId) {
        fetch('/marketplace/post/' + templateId + '/bookmark', {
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

    const tabRecentDefault = document.getElementById('tab-recent');
    if (tabRecentDefault) {
        tabRecentDefault.classList.add('border-blue-600', 'text-blue-600');
    }

    /* ====== 로그인 모달 관련 스크립트 추가 ====== */

    function openAuthModal() {
        window.location.href = '/login';
    }

    function closeAuthModal() {
        const modal = document.getElementById('authModal');
        if (!modal) return;
        if (modal) {
            modal.classList.add('hidden');
        }
    }

    function togglePasswordVisibility() {
        const input = document.getElementById('authPassword');
        if (!input) return;
        if (input.type === 'password') {
            input.type = 'text';
        } else {
            input.type = 'password';
        }
    }

    // 모달 바깥 영역 클릭 시 닫기
    (function () {
        const modal = document.getElementById('authModal');
        if (!modal) return;
        modal.addEventListener('click', function (e) {
            if (e.target === modal) {
                closeAuthModal();
            }
        });
    })();

    // 페이지 로드 시, 로그인 에러가 있으면 자동으로 모달 열기
    window.addEventListener('DOMContentLoaded', function () {
        <c:if test="${not empty loginError}">
        openAuthModal();
        </c:if>
    });

    // 사용자 메뉴 토글
    function toggleUserMenu() {
        const menu = document.getElementById('userMenu');
        if (!menu) return;
        menu.classList.toggle('hidden');
    }

    // 바깥 클릭 시 사용자 메뉴 닫기
    document.addEventListener('click', function (e) {
        const menu = document.getElementById('userMenu');
        const container = document.getElementById('userMenuContainer');
        if (!menu || !container) return;

        if (!container.contains(e.target)) {
            if (menu && !menu.classList.contains('hidden')) {
                menu.classList.add('hidden');
            }
        }
    });
</script>

<jsp:include page="../layout/footer.jsp" />
