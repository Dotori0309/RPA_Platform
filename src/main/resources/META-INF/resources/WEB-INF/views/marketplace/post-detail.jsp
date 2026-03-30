<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="pageTitle" value="게시글 상세" />
<jsp:include page="../layout/header.jsp" />

<div class="min-h-screen bg-background">
    <!-- Header -->
    <header class="sticky top-0 z-50 border-b bg-white/95 backdrop-blur">
        <div class="container mx-auto flex h-16 items-center gap-4 px-4">
            <a href="/marketplace">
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
            <!-- Post Header -->
            <div class="flex items-start justify-between mb-4">
                <div class="flex items-start gap-3">
                    <a href="/marketplace/user/${post.author.username}">
                        <div class="h-12 w-12 rounded-full bg-gradient-to-br from-blue-500 to-purple-500 cursor-pointer"></div>
                    </a>
                    <div>
                        <div class="flex items-center gap-2">
                            <a href="/marketplace/user/${post.author.username}">
                                <h4 class="font-semibold text-lg hover:underline cursor-pointer">${post.author.name}</h4>
                            </a>
                            <c:if test="${post.author.badge != null}">
                                <span class="inline-flex items-center px-2 py-1 rounded text-xs bg-gray-100">
                                    <i data-lucide="award" class="h-3 w-3 mr-1"></i>
                                    ${post.author.badge}
                                </span>
                            </c:if>
                        </div>
                        <p class="text-sm text-gray-500">@${post.author.username} · ${post.timestamp}</p>
                    </div>
                </div>
                <button class="p-2 hover:bg-gray-100 rounded">
                    <i data-lucide="more-vertical" class="h-4 w-4"></i>
                </button>
            </div>

            <!-- Post Content -->
            <div class="space-y-4">
                <p class="text-base leading-relaxed">${post.content}</p>

                <c:if test="${post.image != null}">
                    <div class="rounded-lg overflow-hidden border">
                        <img src="${post.image}" alt="게시글 이미지" class="w-full h-auto object-cover" />
                    </div>
                </c:if>

                <!-- Tags -->
                <div class="flex flex-wrap gap-2">
                    <c:forEach items="${post.tags}" var="tag">
                        <span class="inline-block px-2 py-1 text-xs border rounded cursor-pointer hover:bg-blue-50">
                            #${tag}
                        </span>
                    </c:forEach>
                </div>
            </div>

            <!-- Post Actions -->
            <div class="flex items-center justify-between mt-6 pt-5 border-t">
                <button onclick="toggleLike()" class="flex items-center gap-2 px-3 py-2 hover:bg-gray-100 rounded ${post.liked ? 'text-red-500' : ''}" id="likeBtn">
                    <i data-lucide="heart" class="h-5 w-5 ${post.liked ? 'fill-current' : ''}"></i>
                    <span id="likeCount">${post.likes}</span>
                </button>
                <button class="flex items-center gap-2 px-3 py-2 hover:bg-gray-100 rounded">
                    <i data-lucide="message-square" class="h-5 w-5"></i>
                    ${post.commentCount}
                </button>
                <button class="flex items-center gap-2 px-3 py-2 hover:bg-gray-100 rounded">
                    <i data-lucide="share-2" class="h-5 w-5"></i>
                    ${post.shares}
                </button>
                <button onclick="toggleBookmark()" class="p-2 hover:bg-gray-100 rounded ${post.bookmarked ? 'text-blue-600' : ''}" id="bookmarkBtn">
                    <i data-lucide="bookmark" class="h-5 w-5 ${post.bookmarked ? 'fill-current' : ''}"></i>
                </button>
            </div>
        </div>

        <!-- Add Comment -->
        <div class="bg-white rounded-lg border p-4 shadow-sm mb-6">
            <form method="post" action="/marketplace/post/${post.id}/comment">
                <div class="flex gap-3">
                    <div class="h-10 w-10 rounded-full bg-gradient-to-br from-blue-500 to-purple-500"></div>
                    <div class="flex-1 space-y-3">
                        <textarea 
                            name="content"
                            placeholder="생각을 자유롭게 남겨보세요..."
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

        <!-- Comments -->
        <div class="space-y-4">
            <h2 class="font-semibold text-lg">댓글 (${comments.size()}개)</h2>

            <c:forEach items="${comments}" var="comment">
                <div class="bg-white rounded-lg border p-5 shadow-sm">
                    <div class="flex gap-3">
                        <div class="h-10 w-10 rounded-full bg-gradient-to-br from-green-500 to-blue-500"></div>
                        <div class="flex-1">
                            <div class="flex items-center gap-2 mb-1">
                                <h4 class="font-semibold text-sm">${comment.author.name}</h4>
                                <c:if test="${comment.author.badge != null}">
                                    <span class="inline-block px-2 py-1 text-xs bg-gray-100 rounded">
                                        ${comment.author.badge}
                                    </span>
                                </c:if>
                                <span class="text-xs text-gray-500">${comment.timestamp}</span>
                            </div>
                            <p class="text-sm mb-3 leading-relaxed">${comment.content}</p>

                            <!-- Comment Actions -->
                            <div class="flex items-center gap-4">
                                <button class="flex items-center gap-1.5 text-xs px-2 py-1 hover:bg-gray-100 rounded">
                                    <i data-lucide="thumbs-up" class="h-3 w-3"></i>
                                    ${comment.likes}
                                </button>
                                <button class="flex items-center gap-1.5 text-xs px-2 py-1 hover:bg-gray-100 rounded">
                                    <i data-lucide="reply" class="h-3 w-3"></i>
                                    답글 달기
                                </button>
                            </div>

                            <!-- Replies -->
                            <c:if test="${comment.replies != null && comment.replies.size() > 0}">
                                <div class="mt-4 space-y-4 pl-4 border-l-2">
                                    <c:forEach items="${comment.replies}" var="reply">
                                        <div class="flex gap-3">
                                            <div class="h-8 w-8 rounded-full bg-gradient-to-br from-purple-500 to-pink-500"></div>
                                            <div class="flex-1">
                                                <div class="flex items-center gap-2 mb-1">
                                                    <h4 class="font-semibold text-sm">${reply.author.name}</h4>
                                                    <span class="text-xs text-gray-500">${reply.timestamp}</span>
                                                </div>
                                                <p class="text-sm leading-relaxed">${reply.content}</p>
                                                <div class="flex items-center gap-4 mt-2">
                                                    <button class="flex items-center gap-1.5 text-xs px-2 py-1 hover:bg-gray-100 rounded">
                                                        <i data-lucide="thumbs-up" class="h-3 w-3"></i>
                                                        ${reply.likes}
                                                    </button>
                                                </div>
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
    let isLiked = ${post.liked};
    let likeCount = ${post.likes};
    let isBookmarked = ${post.bookmarked};
    
    function toggleLike() {
        isLiked = !isLiked;
        likeCount = isLiked ? likeCount + 1 : likeCount - 1;
        
        const likeBtn = document.getElementById('likeBtn');
        const likeCountSpan = document.getElementById('likeCount');
        
        likeBtn.classList.toggle('text-red-500', isLiked);
        likeCountSpan.textContent = likeCount;
        lucide.createIcons();
    }
    
    function toggleBookmark() {
        isBookmarked = !isBookmarked;
        const bookmarkBtn = document.getElementById('bookmarkBtn');
        bookmarkBtn.classList.toggle('text-blue-600', isBookmarked);
        lucide.createIcons();
    }
</script>

<jsp:include page="../layout/footer.jsp" />

