<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="pageTitle" value="게시글 상세" />
<jsp:include page="../../layout/header.jsp" />

<div class="min-h-screen bg-background">
    <header class="sticky top-0 z-50 border-b bg-card/95 backdrop-blur supports-[backdrop-filter]:bg-card/60">
        <div class="container mx-auto flex h-16 items-center gap-4 px-4">
            <a href="/marketplace/community">
                <button class="p-2 hover:bg-gray-100 rounded">
                    <i data-lucide="arrow-left" class="h-5 w-5"></i>
                </button>
            </a>
            <h1 class="font-semibold">게시글</h1>
        </div>
    </header>

    <div class="container mx-auto px-4 py-6 max-w-4xl">
        <!-- Main Post -->
        <div class="bg-white rounded-lg border p-6 shadow-sm mb-6">
            <div class="flex items-start justify-between mb-4">
                <div class="flex items-start gap-3">
                    <c:choose>
                        <c:when test="${post.author.username != null && !empty post.author.username}">
                            <c:set var="authorUsername" value="${post.author.username}" />
                        </c:when>
                        <c:otherwise>
                            <c:set var="authorUsername" value="user${post.author.userId}" />
                        </c:otherwise>
                    </c:choose>
                    <a href="/marketplace/user/${authorUsername}">
                        <div class="h-12 w-12 rounded-full bg-gradient-to-br from-blue-500 to-purple-500 cursor-pointer overflow-hidden">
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
                    <div>
                        <a href="/marketplace/user/${authorUsername}">
                            <h4 class="font-semibold text-lg hover:underline cursor-pointer">${post.author.displayName != null ? post.author.displayName : '알 수 없음'}</h4>
                        </a>
                        <p class="text-sm text-gray-500">
                            ${post.createdAtDisplay != null ? post.createdAtDisplay : ''}
                        </p>
                    </div>
                </div>
            </div>

            <div class="space-y-4">
                <h2 class="text-2xl font-bold">${post.title}</h2>
                <p class="text-base leading-relaxed whitespace-pre-wrap">${post.content}</p>

                <c:if test="${post.imageUrl != null && !post.imageUrl.isEmpty()}">
                    <div class="rounded-lg overflow-hidden border">
                        <img src="${post.imageUrl}" alt="게시글 이미지" class="w-full h-auto object-cover" />
                    </div>
                </c:if>
            </div>

            <div class="flex items-center justify-between mt-6 pt-5 border-t">
                <button onclick="toggleLike()" class="flex items-center gap-2 px-3 py-2 hover:bg-gray-100 rounded ${post.isLiked != null && post.isLiked ? 'text-red-500' : ''}" id="likeBtn">
                    <i data-lucide="heart" class="h-5 w-5 ${post.isLiked != null && post.isLiked ? 'fill-current' : ''}"></i>
                    <span id="likeCount">${post.likeCount != null ? post.likeCount : 0}</span>
                </button>
                <button class="flex items-center gap-2 px-3 py-2 hover:bg-gray-100 rounded">
                    <i data-lucide="message-square" class="h-5 w-5"></i>
                    ${post.commentCount != null ? post.commentCount : 0}
                </button>
                <span class="flex items-center gap-2 px-3 py-2 text-gray-500">
                    <i data-lucide="eye" class="h-5 w-5"></i>
                    ${post.viewCount != null ? post.viewCount : 0}
                </span>
            </div>
        </div>

        <!-- Add Comment -->
        <c:if test="${not empty loginUser}">
            <div class="bg-white rounded-lg border p-4 shadow-sm mb-6">
                <form method="post" action="/marketplace/community/post/${post.postId}/comment">
                    <div class="flex gap-3">
                        <div class="h-10 w-10 rounded-full bg-gradient-to-br from-blue-500 to-purple-500 overflow-hidden">
                            <c:if test="${loginUser != null && loginUser.avatarUrl != null && !empty loginUser.avatarUrl}">
                                <img src="${loginUser.avatarUrl}" alt="프로필" class="w-full h-full object-cover">
                            </c:if>
                        </div>
                        <div class="flex-1 space-y-3">
                            <textarea 
                                name="content"
                                placeholder="댓글을 입력하세요..."
                                class="w-full min-h-[100px] resize-none px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                                required
                            ></textarea>
                            <div class="flex justify-end">
                                <button type="submit" class="inline-flex items-center px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700">
                                    <i data-lucide="message-square" class="h-4 w-4 mr-2"></i>
                                    댓글 달기
                                </button>
                            </div>
                        </div>
                    </div>
                </form>
            </div>
        </c:if>

        <!-- Comments -->
        <div id="comments" class="space-y-4">
            <c:forEach items="${comments}" var="comment">
                <div class="bg-white rounded-lg border p-4 shadow-sm">
                    <div class="flex gap-3">
                        <c:choose>
                            <c:when test="${comment.author.username != null && !empty comment.author.username}">
                                <c:set var="commentAuthorUsername" value="${comment.author.username}" />
                            </c:when>
                            <c:otherwise>
                                <c:set var="commentAuthorUsername" value="user${comment.author.userId}" />
                            </c:otherwise>
                        </c:choose>
                        <a href="/marketplace/user/${commentAuthorUsername}">
                            <div class="h-10 w-10 rounded-full bg-gradient-to-br from-blue-500 to-purple-500 cursor-pointer overflow-hidden">
                                <c:choose>
                                    <c:when test="${comment.author.avatarUrl != null && !empty comment.author.avatarUrl}">
                                        <img src="${comment.author.avatarUrl}" alt="프로필" class="w-full h-full object-cover">
                                    </c:when>
                                    <c:otherwise>
                                        <div class="w-full h-full bg-gradient-to-br from-blue-500 to-purple-500"></div>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </a>
                        <div class="flex-1">
                            <div class="flex items-center gap-2 mb-1">
                                <a href="/marketplace/user/${commentAuthorUsername}">
                                    <span class="font-semibold hover:underline">${comment.author.displayName != null ? comment.author.displayName : '알 수 없음'}</span>
                                </a>
                                <span class="text-xs text-gray-500">${comment.createdAtDisplay != null ? comment.createdAtDisplay : ''}</span>
                            </div>
                            <p class="text-sm mb-2 whitespace-pre-wrap">${comment.content}</p>
                            <div class="flex items-center gap-4 text-sm text-gray-500">
                                <button onclick="toggleCommentLike(${comment.commentId})" class="flex items-center gap-1 hover:text-red-500 ${comment.isLiked != null && comment.isLiked ? 'text-red-500' : ''}">
                                    <i data-lucide="heart" class="h-4 w-4 ${comment.isLiked != null && comment.isLiked ? 'fill-current' : ''}"></i>
                                    <span>${comment.likeCount != null ? comment.likeCount : 0}</span>
                                </button>
                            </div>
                            
                            <!-- 대댓글 -->
                            <c:if test="${not empty comment.replies}">
                                <div class="mt-4 ml-4 space-y-3 border-l-2 pl-4">
                                    <c:forEach items="${comment.replies}" var="reply">
                                        <c:choose>
                                            <c:when test="${reply.author.username != null && !empty reply.author.username}">
                                                <c:set var="replyAuthorUsername" value="${reply.author.username}" />
                                            </c:when>
                                            <c:otherwise>
                                                <c:set var="replyAuthorUsername" value="user${reply.author.userId}" />
                                            </c:otherwise>
                                        </c:choose>
                                        <div class="flex gap-3">
                                            <a href="/marketplace/user/${replyAuthorUsername}">
                                                <div class="h-8 w-8 rounded-full bg-gradient-to-br from-blue-500 to-purple-500 cursor-pointer overflow-hidden">
                                                    <c:choose>
                                                        <c:when test="${reply.author.avatarUrl != null && !empty reply.author.avatarUrl}">
                                                            <img src="${reply.author.avatarUrl}" alt="프로필" class="w-full h-full object-cover">
                                                        </c:when>
                                                        <c:otherwise>
                                                            <div class="w-full h-full bg-gradient-to-br from-blue-500 to-purple-500"></div>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </div>
                                            </a>
                                            <div class="flex-1">
                                                <div class="flex items-center gap-2 mb-1">
                                                    <a href="/marketplace/user/${replyAuthorUsername}">
                                                        <span class="font-semibold text-sm hover:underline">${reply.author.displayName != null ? reply.author.displayName : '알 수 없음'}</span>
                                                    </a>
                                                    <span class="text-xs text-gray-500">${reply.createdAtDisplay != null ? reply.createdAtDisplay : ''}</span>
                                                </div>
                                                <p class="text-sm mb-2 whitespace-pre-wrap">${reply.content}</p>
                                                <button onclick="toggleCommentLike(${reply.commentId})" class="flex items-center gap-1 text-xs text-gray-500 hover:text-red-500 ${reply.isLiked != null && reply.isLiked ? 'text-red-500' : ''}">
                                                    <i data-lucide="heart" class="h-3 w-3 ${reply.isLiked != null && reply.isLiked ? 'fill-current' : ''}"></i>
                                                    <span>${reply.likeCount != null ? reply.likeCount : 0}</span>
                                                </button>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </div>
                            </c:if>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>
    </div>
</div>

<script>
    function toggleLike() {
        fetch('/marketplace/community/post/${post.postId}/like', {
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

    function toggleCommentLike(commentId) {
        fetch('/marketplace/community/comment/' + commentId + '/like', {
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
</script>

<jsp:include page="../../layout/footer.jsp" />

