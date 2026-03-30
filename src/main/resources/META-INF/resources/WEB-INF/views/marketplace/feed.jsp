<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="pageTitle" value="블록 커뮤니티 피드" />
<c:set var="page" value="feed" />
<jsp:include page="../layout/header.jsp" />
<jsp:include page="../layout/navbar.jsp" />

<div class="container mx-auto px-4 py-6">
    <div class="grid grid-cols-1 lg:grid-cols-12 gap-6">
        <!-- Left Sidebar -->
        <aside class="hidden lg:block lg:col-span-3">
            <!-- 인기 토픽 -->
            <div class="bg-white rounded-lg border p-4 shadow-sm">
                <h3 class="font-semibold mb-4 flex items-center gap-2">
                    <i data-lucide="trending-up" class="h-4 w-4 text-blue-600"></i>
                    인기 토픽
                </h3>
                <div class="space-y-3">
                    <c:forEach items="${trendingTopics}" var="topic">
                        <div class="group cursor-pointer">
                            <div class="flex items-start justify-between">
                                <div>
                                    <p class="text-sm font-medium group-hover:text-blue-600">#${topic.name}</p>
                                    <p class="text-xs text-gray-500">게시글 ${topic.posts}개</p>
                                </div>
                                <span class="inline-flex items-center px-2 py-1 rounded text-xs bg-gray-100">
                                    <i data-lucide="flame" class="h-3 w-3 mr-1 text-orange-500"></i>
                                    ${topic.trend}
                                </span>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </div>

            <!-- 추천 사용자 -->
            <div class="bg-white rounded-lg border p-4 shadow-sm mt-4">
                <h3 class="font-semibold mb-4 flex items-center gap-2">
                    <i data-lucide="users" class="h-4 w-4 text-blue-600"></i>
                    추천 사용자
                </h3>
                <div class="space-y-4">
                    <c:forEach items="${suggestedUsers}" var="user">
                        <div class="flex items-center justify-between">
                            <div class="flex items-center gap-3">
                                <div class="h-9 w-9 rounded-full bg-gradient-to-br from-blue-500 to-purple-500"></div>
                                <div>
                                    <p class="text-sm font-medium">${user.name}</p>
                                    <p class="text-xs text-gray-500">@${user.username}</p>
                                </div>
                            </div>
                            <button class="text-xs px-3 py-1 border rounded-md hover:bg-gray-50">팔로우</button>
                        </div>
                    </c:forEach>
                </div>
            </div>
        </aside>

        <!-- Main Feed -->
        <main class="lg:col-span-6">
            <!-- Tabs -->
            <div class="bg-white rounded-t-lg border-b">
                <div class="flex">
                    <button class="flex-1 px-4 py-3 text-sm font-medium border-b-2 border-blue-600 text-blue-600">추천</button>
                    <button class="flex-1 px-4 py-3 text-sm font-medium text-gray-600 hover:text-gray-900">팔로잉</button>
                    <button class="flex-1 px-4 py-3 text-sm font-medium text-gray-600 hover:text-gray-900">최신</button>
                </div>
            </div>

            <!-- Posts -->
            <div class="space-y-4 mt-4">
                <c:forEach items="${posts}" var="post">
                    <div class="bg-white rounded-lg border p-6 shadow-sm hover:shadow-lg transition-shadow">
                        <!-- Post Header -->
                        <div class="flex items-start justify-between mb-4">
                            <div class="flex items-start gap-3">
                                <a href="/marketplace/user/${post.author.username}">
                                    <div class="h-11 w-11 rounded-full bg-gradient-to-br from-blue-500 to-purple-500 cursor-pointer"></div>
                                </a>
                                <div>
                                    <div class="flex items-center gap-2">
                                        <a href="/marketplace/user/${post.author.username}">
                                            <h4 class="font-semibold hover:underline cursor-pointer">${post.author.name}</h4>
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
                        <div class="space-y-3">
                            <p class="text-[15px] leading-relaxed">${post.content}</p>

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
                        <div class="flex items-center justify-between mt-5 pt-4 border-t">
                            <button class="flex items-center gap-1.5 px-3 py-2 hover:bg-gray-100 rounded ${post.liked ? 'text-red-500' : ''}">
                                <i data-lucide="heart" class="h-4 w-4 ${post.liked ? 'fill-current' : ''}"></i>
                                ${post.likes}
                            </button>
                            <a href="/marketplace/post/${post.id}" class="flex items-center gap-1.5 px-3 py-2 hover:bg-gray-100 rounded">
                                <i data-lucide="message-square" class="h-4 w-4"></i>
                                ${post.comments}
                            </a>
                            <button class="flex items-center gap-1.5 px-3 py-2 hover:bg-gray-100 rounded">
                                <i data-lucide="share-2" class="h-4 w-4"></i>
                                ${post.shares}
                            </button>
                            <button class="p-2 hover:bg-gray-100 rounded ${post.bookmarked ? 'text-blue-600' : ''}">
                                <i data-lucide="bookmark" class="h-4 w-4 ${post.bookmarked ? 'fill-current' : ''}"></i>
                            </button>
                        </div>
                    </div>
                </c:forEach>

                <!-- Load More -->
                <button class="w-full py-3 border rounded-lg hover:bg-gray-50 flex items-center justify-center gap-2">
                    <i data-lucide="chevron-down" class="h-4 w-4"></i>
                    게시글 더 보기
                </button>
            </div>
        </main>

        <!-- Right Sidebar -->
        <aside class="hidden xl:block xl:col-span-3">
            <!-- Community Info -->
            <div class="bg-gradient-to-br from-blue-50 to-purple-50 rounded-lg border border-blue-200 p-5">
                <h3 class="font-semibold text-lg mb-2">커뮤니티에 참여하세요</h3>
                <p class="text-sm text-gray-600 mb-4">
                    수천 명의 자동화 사용자와 함께 워크플로를 공유하고 아이디어를 나눠 보세요.
                </p>
                <div class="space-y-2">
                    <div class="flex items-center gap-2 text-sm">
                        <i data-lucide="users" class="h-4 w-4 text-blue-600"></i>
                        <span class="font-medium">회원 25.4K명</span>
                    </div>
                    <div class="flex items-center gap-2 text-sm">
                        <i data-lucide="message-square" class="h-4 w-4 text-blue-600"></i>
                        <span class="font-medium">오늘 활동 중 1.2K명</span>
                    </div>
                    <div class="flex items-center gap-2 text-sm">
                        <i data-lucide="trending-up" class="h-4 w-4 text-blue-600"></i>
                        <span class="font-medium">이번 주 게시글 5.8K개</span>
                    </div>
                </div>
            </div>

            <!-- Community Guidelines -->
            <div class="bg-white rounded-lg border p-5 mt-4 shadow-sm">
                <h3 class="font-semibold mb-4">커뮤니티 가이드라인</h3>
                <ul class="space-y-2 text-sm text-gray-600">
                    <li class="flex gap-2">
                        <span class="text-blue-600">•</span>
                        서로를 존중하며 건설적으로 대화해 주세요.
                    </li>
                    <li class="flex gap-2">
                        <span class="text-blue-600">•</span>
                        유용한 자동화 팁과 경험을 공유해 주세요.
                    </li>
                    <li class="flex gap-2">
                        <span class="text-blue-600">•</span>
                        스팸 및 과도한 홍보성 글은 지양해 주세요.
                    </li>
                    <li class="flex gap-2">
                        <span class="text-blue-600">•</span>
                        서로 배우고 성장할 수 있는 커뮤니티를 함께 만들어 주세요.
                    </li>
                </ul>
                <a href="#" class="inline-block mt-3 text-xs text-blue-600 hover:underline">
                    전체 가이드라인 보기 →
                </a>
            </div>
        </aside>
    </div>
</div>

<jsp:include page="../layout/footer.jsp" />

