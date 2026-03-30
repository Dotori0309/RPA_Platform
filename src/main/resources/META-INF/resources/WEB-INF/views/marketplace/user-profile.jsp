<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="pageTitle" value="${user.name} 프로필" />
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
            <div>
                <h1 class="font-semibold">${user.name}</h1>
                <p class="text-xs text-gray-500">게시글 ${user.postCount}개</p>
            </div>
        </div>
    </header>

    <div class="container mx-auto px-4 py-0 max-w-4xl">
        <!-- Profile Header -->
        <div class="bg-white rounded-lg border p-6 shadow-sm mb-6">
            <!-- Cover Image Placeholder -->
            <div class="h-32 -mx-6 -mt-6 mb-4 bg-gradient-to-r from-blue-400 to-purple-400 rounded-t-lg"></div>

            <div class="flex flex-col sm:flex-row gap-4 items-start sm:items-end">
                <div class="h-24 w-24 border-4 border-white rounded-full bg-gradient-to-br from-blue-500 to-purple-500 -mt-16"></div>

                <div class="flex-1">
                    <div class="flex items-center gap-2 mb-1">
                        <h2 class="text-2xl font-bold">${user.name}</h2>
                        <c:if test="${user.badge != null}">
                            <span class="inline-flex items-center px-2 py-1 rounded bg-gray-100">
                                <i data-lucide="award" class="h-3 w-3 mr-1"></i>
                                ${user.badge}
                            </span>
                        </c:if>
                    </div>
                    <p class="text-gray-500">@${user.username}</p>
                </div>

                <div class="flex gap-2 w-full sm:w-auto">
                    <button onclick="toggleFollow()" id="followBtn" class="flex-1 sm:flex-none px-4 py-2 rounded-md ${user.following ? 'border hover:bg-gray-50' : 'bg-blue-600 text-white hover:bg-blue-700'}">
                        <i data-lucide="users" class="h-4 w-4 mr-2 inline"></i>
                        <span id="followText">${user.following ? '팔로잉' : '팔로우'}</span>
                    </button>
                    <button class="p-2 border rounded-md hover:bg-gray-50">
                        <i data-lucide="more-vertical" class="h-4 w-4"></i>
                    </button>
                </div>
            </div>

            <!-- Bio -->
            <p class="mt-4 leading-relaxed">${user.bio}</p>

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
                            ${user.websiteDisplay}
                        </a>
                    </div>
                </c:if>
                <div class="flex items-center gap-1.5">
                    <i data-lucide="calendar" class="h-4 w-4"></i>
                    ${user.joinDate} 가입
                </div>
            </div>

            <!-- Stats -->
            <div class="flex gap-6 mt-5 pt-5 border-t">
                <div>
                    <p class="text-2xl font-bold">${user.postCount}</p>
                    <p class="text-sm text-gray-500">게시글</p>
                </div>
                <div>
                    <p class="text-2xl font-bold">${user.followers}</p>
                    <p class="text-sm text-gray-500">팔로워</p>
                </div>
                <div>
                    <p class="text-2xl font-bold">${user.totalLikes}</p>
                    <p class="text-sm text-gray-500">좋아요</p>
                </div>
            </div>
        </div>

        <!-- Content Tabs -->
        <div class="bg-white rounded-lg border shadow-sm">
            <div class="flex border-b" id="tabsNav">
                <button class="flex-1 px-4 py-3 text-sm font-medium border-b-2 border-blue-600 text-blue-600" onclick="switchTab('posts')">
                    게시글
                </button>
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
                    <c:forEach items="${userPosts}" var="post">
                        <div class="p-5 border rounded-lg hover:shadow-lg transition-shadow">
                            <a href="/marketplace/post/${post.id}">
                                <p class="text-sm leading-relaxed mb-3">${post.content}</p>

                                <div class="flex flex-wrap gap-2 mb-4">
                                    <c:forEach items="${post.tags}" var="tag">
                                        <span class="inline-block px-2 py-1 text-xs border rounded">
                                            #${tag}
                                        </span>
                                    </c:forEach>
                                </div>
                            </a>

                            <div class="flex items-center justify-between pt-3 border-t">
                                <button class="flex items-center gap-1.5 px-3 py-2 hover:bg-gray-100 rounded">
                                    <i data-lucide="heart" class="h-4 w-4"></i>
                                    ${post.likes}
                                </button>
                                <button class="flex items-center gap-1.5 px-3 py-2 hover:bg-gray-100 rounded">
                                    <i data-lucide="message-square" class="h-4 w-4"></i>
                                    ${post.comments}
                                </button>
                                <button class="flex items-center gap-1.5 px-3 py-2 hover:bg-gray-100 rounded">
                                    <i data-lucide="share-2" class="h-4 w-4"></i>
                                    ${post.shares}
                                </button>
                                <button class="p-2 hover:bg-gray-100 rounded">
                                    <i data-lucide="bookmark" class="h-4 w-4"></i>
                                </button>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </div>

            <!-- Replies Tab -->
            <div id="repliesTab" class="p-8 text-center hidden">
                <i data-lucide="message-square" class="h-12 w-12 mx-auto text-gray-400 mb-4"></i>
                <h3 class="font-semibold text-lg mb-2">아직 답글이 없습니다</h3>
                <p class="text-gray-500 text-sm">작성한 답글이 이곳에 표시됩니다.</p>
            </div>

            <!-- Media Tab -->
            <div id="mediaTab" class="p-4 hidden">
                <div class="grid grid-cols-3 gap-2">
                    <c:forEach begin="1" end="6" var="i">
                        <div class="aspect-square rounded-lg overflow-hidden bg-gray-200">
                            <img src="/placeholder.jpg" alt="미디어 ${i}" class="w-full h-full object-cover" />
                        </div>
                    </c:forEach>
                </div>
            </div>

            <!-- Likes Tab -->
            <div id="likesTab" class="p-8 text-center hidden">
                <i data-lucide="heart" class="h-12 w-12 mx-auto text-gray-400 mb-4"></i>
                <h3 class="font-semibold text-lg mb-2">좋아요한 게시글</h3>
                <p class="text-gray-500 text-sm">
                    @${user.username} 계정이 좋아요한 게시글이 이곳에 표시됩니다.
                </p>
            </div>
        </div>
    </div>
</div>

<script>
    let isFollowing = ${user.following};
    
    function toggleFollow() {
        isFollowing = !isFollowing;
        const followBtn = document.getElementById('followBtn');
        const followText = document.getElementById('followText');
        
        if (isFollowing) {
            followBtn.className = 'flex-1 sm:flex-none px-4 py-2 rounded-md border hover:bg-gray-50';
            followText.textContent = '팔로잉';
        } else {
            followBtn.className = 'flex-1 sm:flex-none px-4 py-2 rounded-md bg-blue-600 text-white hover:bg-blue-700';
            followText.textContent = '팔로우';
        }
        lucide.createIcons();
    }
    
    function switchTab(tab) {
        // Hide all tabs
        document.getElementById('postsTab').classList.add('hidden');
        document.getElementById('repliesTab').classList.add('hidden');
        document.getElementById('mediaTab').classList.add('hidden');
        document.getElementById('likesTab').classList.add('hidden');
        
        // Show selected tab
        document.getElementById(tab + 'Tab').classList.remove('hidden');
        
        // Update nav styling
        const buttons = document.querySelectorAll('#tabsNav button');
        buttons.forEach(btn => {
            btn.className = 'flex-1 px-4 py-3 text-sm font-medium text-gray-600 hover:text-gray-900';
        });
        event.target.className = 'flex-1 px-4 py-3 text-sm font-medium border-b-2 border-blue-600 text-blue-600';
        
        lucide.createIcons();
    }
</script>

<jsp:include page="../layout/footer.jsp" />

