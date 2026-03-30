<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<c:set var="pageTitle" value="${user.displayName != null ? user.displayName : '프로필'} 프로필" />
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
            <div>
                <h1 class="font-semibold">${user.displayName != null ? user.displayName : '알 수 없음'}</h1>
                <p class="text-xs text-gray-500">템플릿 ${user.templateCount != null ? user.templateCount : 0}개</p>
            </div>
        </div>
    </header>

    <div class="container mx-auto px-4 py-0 max-w-4xl">
        <!-- Profile Header -->
        <div class="bg-white rounded-lg border p-6 shadow-sm mb-6">
            <!-- Cover Image Placeholder -->
            <div class="h-32 -mx-6 -mt-6 mb-4 bg-gradient-to-r from-blue-400 to-purple-400 rounded-t-lg"></div>

            <div class="flex flex-col sm:flex-row gap-4 items-start sm:items-end">
                <div class="h-24 w-24 border-4 border-white rounded-full bg-gradient-to-br from-blue-500 to-purple-500 -mt-16 overflow-hidden">
                    <c:choose>
                        <c:when test="${user.avatarUrl != null && !empty user.avatarUrl}">
                            <img src="${user.avatarUrl}" alt="프로필" class="w-full h-full object-cover">
                        </c:when>
                        <c:otherwise>
                            <div class="w-full h-full bg-gradient-to-br from-blue-500 to-purple-500"></div>
                        </c:otherwise>
                    </c:choose>
                </div>

                <div class="flex-1">
                    <div class="flex items-center gap-2 mb-1">
                        <h2 class="text-2xl font-bold">${user.displayName != null ? user.displayName : '알 수 없음'}</h2>
                        <c:if test="${user.role == 'ADMIN'}">
                            <span class="inline-flex items-center px-2 py-1 rounded bg-purple-100 text-purple-700">
                                <i data-lucide="award" class="h-3 w-3 mr-1"></i>
                                관리자
                            </span>
                        </c:if>
                        <c:if test="${user.plan == 'PRO'}">
                            <span class="inline-flex items-center px-2 py-1 rounded bg-blue-100 text-blue-700">
                                <i data-lucide="star" class="h-3 w-3 mr-1"></i>
                                프로
                            </span>
                        </c:if>
                    </div>
                    <p class="text-gray-500">
                        <c:choose>
                            <c:when test="${user.displayName != null && !empty user.displayName}">
                                @${user.displayName}
                            </c:when>
                            <c:when test="${user.username != null && !empty user.username}">
                                @${user.username}
                            </c:when>
                            <c:otherwise>
                                @알 수 없음
                            </c:otherwise>
                        </c:choose>
                    </p>
                </div>

                <c:if test="${loginUser != null && loginUser.userId != user.userId}">
                <div class="flex gap-2 w-full sm:w-auto">
                        <button onclick="toggleFollow()" id="followBtn" class="flex-1 sm:flex-none inline-flex items-center px-4 py-2 rounded-md bg-blue-600 text-white hover:bg-blue-700">
                            <i data-lucide="users" class="h-4 w-4 mr-2"></i>
                            <span id="followText">팔로우</span>
                    </button>
                </div>
                </c:if>
                <c:if test="${loginUser != null && loginUser.userId == user.userId}">
                    <div class="flex gap-2 w-full sm:w-auto">
                        <a href="/marketplace/profile/edit" class="flex-1 sm:flex-none inline-flex items-center px-4 py-2 rounded-md border hover:bg-gray-50">
                            <i data-lucide="edit" class="h-4 w-4 mr-2"></i>
                            프로필 수정
                        </a>
                    </div>
                </c:if>
            </div>

            <!-- Bio -->
            <p class="mt-4 leading-relaxed">${user.bio != null ? user.bio : ''}</p>

            <!-- Meta Info -->
            <div class="flex flex-wrap gap-4 mt-4 text-sm text-gray-500">
                <c:if test="${user.location != null}">
                    <div class="flex items-center gap-1.5">
                        <i data-lucide="map-pin" class="h-4 w-4"></i>
                        ${user.location}
                    </div>
                </c:if>
                <c:if test="${user.website != null}">
                    <div class="flex items-center gap-1.5">
                        <i data-lucide="link" class="h-4 w-4"></i>
                        <a href="${user.website}" target="_blank" class="text-blue-600 hover:underline">
                            ${user.website}
                        </a>
                    </div>
                </c:if>
                <div class="flex items-center gap-1.5">
                    <i data-lucide="calendar" class="h-4 w-4"></i>
                    <c:if test="${user.createdAt != null}">
                        ${user.createdAt.year}년 ${user.createdAt.monthValue}월 가입
                    </c:if>
                </div>
            </div>

            <!-- Stats -->
            <div class="flex gap-6 mt-5 pt-5 border-t">
                <div>
                    <p class="text-2xl font-bold">${user.templateCount != null ? user.templateCount : 0}</p>
                    <p class="text-sm text-gray-500">템플릿</p>
                </div>
                <div>
                    <p class="text-2xl font-bold">
                        <fmt:formatNumber value="${user.totalSales != null ? user.totalSales : 0}" pattern="#,###" />
                    </p>
                    <p class="text-sm text-gray-500">총 판매액</p>
                </div>
            </div>
        </div>

        <!-- Content Tabs -->
        <div class="bg-white rounded-lg border shadow-sm">
            <div class="flex border-b" id="tabsNav">
                <button class="flex-1 px-4 py-3 text-sm font-medium border-b-2 border-blue-600 text-blue-600" onclick="switchTab('posts')">
                    게시글
                </button>
                <c:if test="${loginUser != null && loginUser.userId == user.userId}">
                    <button class="flex-1 px-4 py-3 text-sm font-medium text-gray-600 hover:text-gray-900" onclick="switchTab('bookmarks')">
                        북마크
                    </button>
                </c:if>
                <button class="flex-1 px-4 py-3 text-sm font-medium text-gray-600 hover:text-gray-900" onclick="switchTab('replies')">
                    답글
                </button>
                <button class="flex-1 px-4 py-3 text-sm font-medium text-gray-600 hover:text-gray-900" onclick="switchTab('media')">
                    미디어
                </button>
                <button class="flex-1 px-4 py-3 text-sm font-medium text-gray-600 hover:text-gray-900" onclick="switchTab('likes')">
                    좋아요
                </button>
            </div>

            <!-- Posts Tab -->
            <div id="postsTab" class="p-4">
                <div class="space-y-4">
                    <c:forEach items="${userPosts}" var="template">
                        <div class="p-5 border rounded-lg hover:shadow-lg transition-shadow">
                            <a href="/marketplace/post/${template.templateId}">
                                <h3 class="font-semibold text-lg mb-2">${template.title}</h3>
                                <p class="text-sm leading-relaxed mb-3">${template.description}</p>

                                <div class="flex flex-wrap gap-2 mb-4">
                                    <c:forEach items="${template.tags}" var="tag">
                                        <span class="inline-block px-2 py-1 text-xs border rounded">
                                            #${tag}
                                        </span>
                                    </c:forEach>
                                </div>
                            </a>

                            <div class="flex items-center justify-between pt-3 border-t">
                                <div class="flex items-center gap-4 text-sm text-gray-500">
                                    <span>조회 ${template.viewCount != null ? template.viewCount : 0}</span>
                                    <span>·</span>
                                    <span>다운로드 ${template.downloadCount != null ? template.downloadCount : 0}</span>
                                    <span>·</span>
                                    <span>좋아요 ${template.likeCount != null ? template.likeCount : 0}</span>
                                </div>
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
                    </c:forEach>
                </div>
            </div>

            <!-- Bookmarks Tab -->
            <c:if test="${loginUser != null && loginUser.userId == user.userId}">
                <div id="bookmarksTab" class="p-4 hidden">
                    <div class="space-y-4">
                        <c:choose>
                            <c:when test="${bookmarkedTemplates != null && bookmarkedTemplates.size() > 0}">
                                <c:forEach items="${bookmarkedTemplates}" var="template">
                                    <div class="p-5 border rounded-lg hover:shadow-lg transition-shadow">
                                        <a href="/marketplace/post/${template.templateId}">
                                            <h3 class="font-semibold text-lg mb-2">${template.title}</h3>
                                            <p class="text-sm leading-relaxed mb-3">${template.description}</p>

                                            <div class="flex flex-wrap gap-2 mb-4">
                                                <c:forEach items="${template.tags}" var="tag">
                                                    <span class="inline-block px-2 py-1 text-xs border rounded">
                                                        #${tag}
                                                    </span>
                                                </c:forEach>
                                            </div>
                                        </a>

                                        <div class="flex items-center justify-between pt-3 border-t">
                                            <div class="flex items-center gap-4 text-sm text-gray-500">
                                                <span>조회 ${template.viewCount != null ? template.viewCount : 0}</span>
                                                <span>·</span>
                                                <span>다운로드 ${template.downloadCount != null ? template.downloadCount : 0}</span>
                                                <span>·</span>
                                                <span>좋아요 ${template.likeCount != null ? template.likeCount : 0}</span>
                                            </div>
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
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <div class="p-8 text-center">
                                    <i data-lucide="bookmark" class="h-12 w-12 mx-auto text-gray-400 mb-4"></i>
                                    <h3 class="font-semibold text-lg mb-2">북마크한 템플릿이 없습니다</h3>
                                    <p class="text-gray-500 text-sm">관심 있는 템플릿을 북마크하면 여기에 표시됩니다.</p>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </c:if>

            <!-- Replies Tab -->
            <div id="repliesTab" class="p-8 text-center hidden">
                <i data-lucide="message-square" class="h-12 w-12 mx-auto text-gray-400 mb-4"></i>
                <h3 class="font-semibold text-lg mb-2">아직 답글이 없습니다</h3>
                <p class="text-gray-500 text-sm">작성한 답글이 이곳에 표시됩니다.</p>
            </div>

            <!-- Media Tab -->
            <div id="mediaTab" class="p-4 hidden">
                <c:choose>
                    <c:when test="${communityPosts != null && communityPosts.size() > 0}">
                        <div class="space-y-4">
                            <c:forEach items="${communityPosts}" var="post">
                                <div class="border rounded-lg p-4 hover:shadow-md transition-shadow">
                                    <div class="flex items-start gap-3 mb-3">
                                        <c:choose>
                                            <c:when test="${post.author.username != null && !empty post.author.username}">
                                                <c:set var="postAuthorUsername" value="${post.author.username}" />
                                            </c:when>
                                            <c:otherwise>
                                                <c:set var="postAuthorUsername" value="user${post.author.userId}" />
                                            </c:otherwise>
                                        </c:choose>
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
                                            <div class="flex items-center gap-2 mb-1">
                                                <a href="/marketplace/user/${postAuthorUsername}" class="font-semibold hover:underline text-sm">
                                                    ${post.author.displayName != null ? post.author.displayName : '알 수 없음'}
                                                </a>
                                                <span class="text-xs text-gray-500">${post.createdAtDisplay != null ? post.createdAtDisplay : ''}</span>
                                            </div>
                                            <a href="/marketplace/community/post/${post.postId}" class="block">
                                                <h3 class="font-semibold text-base hover:text-blue-600 mb-2">${post.title}</h3>
                                            </a>
                                        </div>
                                    </div>
                                    <c:if test="${post.imageUrl != null}">
                                        <a href="/marketplace/community/post/${post.postId}" class="block mb-2">
                                            <img src="${post.imageUrl}" alt="게시글 이미지" class="w-full max-w-md rounded-lg">
                                        </a>
                                    </c:if>
                                    <p class="text-sm text-gray-700 line-clamp-2 mb-2">${post.content}</p>
                                    <div class="flex items-center gap-4 text-xs text-gray-500">
                                        <span><i data-lucide="heart" class="h-3 w-3 inline"></i> ${post.likeCount != null ? post.likeCount : 0}</span>
                                        <span><i data-lucide="message-circle" class="h-3 w-3 inline"></i> ${post.commentCount != null ? post.commentCount : 0}</span>
                                        <span><i data-lucide="eye" class="h-3 w-3 inline"></i> ${post.viewCount != null ? post.viewCount : 0}</span>
                                    </div>
                        </div>
                    </c:forEach>
                </div>
                    </c:when>
                    <c:otherwise>
                        <div class="text-center py-12">
                            <i data-lucide="image" class="h-12 w-12 mx-auto text-gray-400 mb-4"></i>
                            <h3 class="font-semibold text-lg mb-2">게시글이 없습니다</h3>
                            <p class="text-gray-500">커뮤니티에 첫 게시글을 작성해보세요!</p>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>

            <!-- Likes Tab -->
            <div id="likesTab" class="p-4 hidden">
                <c:choose>
                    <c:when test="${loginUser != null && loginUser.userId == user.userId && likedTemplates != null && likedTemplates.size() > 0}">
                        <div class="space-y-4">
                            <c:forEach items="${likedTemplates}" var="template">
                                <div class="p-5 border rounded-lg hover:shadow-lg transition-shadow">
                                    <a href="/marketplace/post/${template.templateId}">
                                        <h3 class="font-semibold text-lg mb-2">${template.title}</h3>
                                        <p class="text-sm leading-relaxed mb-3">${template.description}</p>

                                        <div class="flex flex-wrap gap-2 mb-4">
                                            <c:forEach items="${template.tags}" var="tag">
                                                <span class="inline-block px-2 py-1 text-xs border rounded">
                                                    #${tag}
                                                </span>
                                            </c:forEach>
                                        </div>
                                    </a>

                                    <div class="flex items-center justify-between pt-3 border-t">
                                        <div class="flex items-center gap-4 text-sm text-gray-500">
                                            <span>조회 ${template.viewCount != null ? template.viewCount : 0}</span>
                                            <span>·</span>
                                            <span>다운로드 ${template.downloadCount != null ? template.downloadCount : 0}</span>
                                            <span>·</span>
                                            <span>좋아요 ${template.likeCount != null ? template.likeCount : 0}</span>
                                        </div>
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
                            </c:forEach>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="p-8 text-center">
                <i data-lucide="heart" class="h-12 w-12 mx-auto text-gray-400 mb-4"></i>
                            <h3 class="font-semibold text-lg mb-2">좋아요한 게시글이 없습니다</h3>
                <p class="text-gray-500 text-sm">
                                <c:if test="${loginUser != null && loginUser.userId == user.userId}">
                                    좋아요한 템플릿이 이곳에 표시됩니다.
                                </c:if>
                                <c:if test="${loginUser == null || loginUser.userId != user.userId}">
                    <c:choose>
                        <c:when test="${user.displayName != null && !empty user.displayName}">
                            @${user.displayName}
                        </c:when>
                        <c:when test="${user.username != null && !empty user.username}">
                            @${user.username}
                        </c:when>
                        <c:otherwise>
                            사용자
                        </c:otherwise>
                    </c:choose> 계정이 좋아요한 게시글이 이곳에 표시됩니다.
                                </c:if>
                </p>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</div>

<script>
    let isFollowing = false;
    
    function toggleFollow() {
        // TODO: 팔로우 기능 구현
        isFollowing = !isFollowing;
        const followBtn = document.getElementById('followBtn');
        const followText = document.getElementById('followText');
        
        if (isFollowing) {
            followBtn.className = 'flex-1 sm:flex-none inline-flex items-center px-4 py-2 rounded-md border hover:bg-gray-50';
            followText.textContent = '팔로잉';
        } else {
            followBtn.className = 'flex-1 sm:flex-none inline-flex items-center px-4 py-2 rounded-md bg-blue-600 text-white hover:bg-blue-700';
            followText.textContent = '팔로우';
        }
        lucide.createIcons();
    }
    
    function switchTab(tab) {
        document.getElementById('postsTab').classList.add('hidden');
        <c:if test="${loginUser != null && loginUser.userId == user.userId}">
            const bookmarksTab = document.getElementById('bookmarksTab');
            if (bookmarksTab) {
                bookmarksTab.classList.add('hidden');
            }
        </c:if>
        document.getElementById('repliesTab').classList.add('hidden');
        document.getElementById('mediaTab').classList.add('hidden');
        document.getElementById('likesTab').classList.add('hidden');
        
        document.getElementById(tab + 'Tab').classList.remove('hidden');
        
        const buttons = document.querySelectorAll('#tabsNav button');
        buttons.forEach(btn => {
            btn.className = 'flex-1 px-4 py-3 text-sm font-medium text-gray-600 hover:text-gray-900';
        });
        event.target.className = 'flex-1 px-4 py-3 text-sm font-medium border-b-2 border-blue-600 text-blue-600';
        
        lucide.createIcons();
    }
</script>

<jsp:include page="../layout/footer.jsp" />

