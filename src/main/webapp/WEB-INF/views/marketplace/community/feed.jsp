<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<c:set var="pageTitle" value="커뮤니티" />
<jsp:include page="../../layout/header.jsp" />

<div class="min-h-screen bg-background">
    <!-- Header -->
    <header class="sticky top-0 z-50 border-b bg-card/95 backdrop-blur supports-[backdrop-filter]:bg-card/60">
        <div class="container mx-auto flex h-16 items-center justify-between px-4">
            <div class="flex items-center gap-6">
                <a href="/marketplace" class="flex items-center gap-2">
                    <div class="flex h-9 w-9 items-center justify-center rounded-lg bg-blue-600 text-white font-bold">
                        BM
                    </div>
                    <span class="font-semibold text-xl">템플릿 마켓</span>
                </a>
                <nav class="hidden md:flex gap-6">
                    <a href="/marketplace" class="text-sm font-medium text-gray-600 hover:text-gray-900 transition-colors">템플릿</a>
                    <a href="/marketplace/community" class="text-sm font-medium text-blue-600">커뮤니티</a>
                    <a href="/" class="text-sm font-medium text-gray-600 hover:text-gray-900 transition-colors">블록 에디터</a>
                </nav>
            </div>
            <div class="flex items-center gap-3">
                <div class="relative hidden sm:block">
                    <i data-lucide="search" class="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-gray-500"></i>
                    <input
                            type="text"
                            id="searchInput"
                            placeholder="게시글 검색..."
                            class="w-64 pl-9 pr-3 py-2 border rounded-md text-sm focus:outline-none focus:ring-2 focus:ring-blue-500"
                            value="${currentSearch != null ? currentSearch : ''}"
                            onkeypress="if(event.key === 'Enter') setSearch()"
                    />
                </div>

                <c:if test="${not empty loginUser}">
                    <a href="/marketplace/community/new">
                        <button class="inline-flex items-center px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 text-sm">
                            <i data-lucide="plus" class="h-4 w-4 mr-1"></i>
                            글쓰기
                        </button>
                    </a>
                </c:if>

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
                                <a href="/marketplace/profile" class="block px-4 py-2 hover:bg-gray-100">내 정보</a>
                                <a href="/marketplace/my" class="block px-4 py-2 hover:bg-gray-100">내 템플릿</a>
                                <a href="/" class="block px-4 py-2 hover:bg-gray-100">블록 에디터</a>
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
                    <c:otherwise>
                        <a href="/login">
                            <button class="inline-flex items-center px-4 py-2 border rounded-md hover:bg-gray-50 text-sm">
                                로그인
                            </button>
                        </a>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </header>

    <form id="logoutForm" method="post" action="/logout" class="hidden"></form>

    <div class="container mx-auto px-4 py-6">
        <div class="flex gap-4 mb-6">
            <button
                onclick="setSort('latest')"
                class="px-4 py-2 text-sm border rounded-md hover:bg-gray-50 ${currentSort == 'latest' ? 'bg-blue-600 text-white border-blue-600' : ''}"
            >
                최신순
            </button>
            <button
                onclick="setSort('popular')"
                class="px-4 py-2 text-sm border rounded-md hover:bg-gray-50 ${currentSort == 'popular' ? 'bg-blue-600 text-white border-blue-600' : ''}"
            >
                인기순
            </button>
        </div>

        <!-- 게시글 목록 -->
        <div class="space-y-4">
            <c:forEach items="${posts}" var="post">
                <c:choose>
                    <c:when test="${post.author.username != null && !empty post.author.username}">
                        <c:set var="postAuthorUsername" value="${post.author.username}" />
                    </c:when>
                    <c:otherwise>
                        <c:set var="postAuthorUsername" value="user${post.author.userId}" />
                    </c:otherwise>
                </c:choose>
                <div class="bg-white rounded-lg border p-6 shadow-sm hover:shadow-md transition-shadow">
                    <div class="flex items-start gap-4">
                        <a href="/marketplace/user/${postAuthorUsername}" class="flex-shrink-0">
                            <div class="h-10 w-10 rounded-full bg-gradient-to-br from-blue-500 to-purple-500 overflow-hidden">
                                <c:choose>
                                    <c:when test="${post.author.avatarUrl != null && !empty post.author.avatarUrl}">
                                        <img src="${post.author.avatarUrl}" alt="프로필" class="w-full h-full object-cover">
                                    </c:when>
                                    <c:otherwise>
                                        <div class="w-full h-full bg-gradient-to-br from-blue-500 to-purple-500"></div>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </a>
                        <div class="flex-1">
                            <div class="flex items-center gap-2 mb-2">
                                <a href="/marketplace/user/${postAuthorUsername}" class="font-semibold hover:underline">
                                    ${post.author.displayName != null ? post.author.displayName : '알 수 없음'}
                                </a>
                                <span class="text-xs text-gray-500">${post.createdAtDisplay != null ? post.createdAtDisplay : ''}</span>
                            </div>
                            <a href="/marketplace/community/post/${post.postId}">
                                <h3 class="font-semibold text-lg mb-2 hover:text-blue-600">${post.title}</h3>
                                <p class="text-sm text-gray-700 mb-3 line-clamp-3">${post.content}</p>
                            </a>
                            <c:if test="${post.imageUrl != null}">
                                <a href="/marketplace/community/post/${post.postId}">
                                    <img src="${post.imageUrl}" alt="게시글 이미지" class="w-full max-w-md rounded-lg mb-3">
                                </a>
                            </c:if>
                            <div class="flex items-center gap-4 text-sm text-gray-500">
                                <button onclick="toggleLike(${post.postId})" class="flex items-center gap-1 hover:text-blue-600">
                                    <i data-lucide="${post.isLiked ? 'heart' : 'heart'}" class="h-4 w-4 ${post.isLiked ? 'fill-red-500 text-red-500' : ''}"></i>
                                    <span>${post.likeCount != null ? post.likeCount : 0}</span>
                                </button>
                                <a href="/marketplace/community/post/${post.postId}#comments" class="flex items-center gap-1 hover:text-blue-600">
                                    <i data-lucide="message-circle" class="h-4 w-4"></i>
                                    <span>${post.commentCount != null ? post.commentCount : 0}</span>
                                </a>
                                <span class="flex items-center gap-1">
                                    <i data-lucide="eye" class="h-4 w-4"></i>
                                    <span>${post.viewCount != null ? post.viewCount : 0}</span>
                                </span>
                            </div>
                        </div>
                    </div>
                </div>
            </c:forEach>
            
            <c:if test="${empty posts}">
                <div class="text-center py-12">
                    <i data-lucide="file-text" class="h-12 w-12 mx-auto text-gray-400 mb-4"></i>
                    <h3 class="font-semibold text-lg mb-2">게시글이 없습니다</h3>
                    <p class="text-gray-500">첫 번째 게시글을 작성해보세요!</p>
                </div>
            </c:if>
        </div>
    </div>
</div>

<script>
    function toggleUserMenu() {
        const menu = document.getElementById('userMenu');
        menu.classList.toggle('hidden');
    }

    function setSort(sort) {
        const url = new URL(window.location.href);
        url.searchParams.set('sort', sort);
        window.location.href = url.toString();
    }

    function setSearch() {
        const searchInput = document.getElementById('searchInput');
        const query = searchInput.value.trim();
        const url = new URL(window.location.href);
        if (query) {
            url.searchParams.set('search', query);
        } else {
            url.searchParams.delete('search');
        }
        window.location.href = url.toString();
    }

    function toggleLike(postId) {
        fetch('/marketplace/community/post/' + postId + '/like', {
            method: 'POST',
            credentials: 'include'
        })
        .then(response => response.json())
        .then(data => {
            if (data.success) {
                location.reload();
            }
        });
    }

    // 외부 클릭 시 메뉴 닫기
    document.addEventListener('click', function(event) {
        const container = document.getElementById('userMenuContainer');
        const menu = document.getElementById('userMenu');
        if (container && menu && !container.contains(event.target)) {
            menu.classList.add('hidden');
        }
    });
</script>

<jsp:include page="../../layout/footer.jsp" />

