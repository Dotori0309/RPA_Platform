<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="pageTitle" value="프로필 수정" />
<jsp:include page="../layout/header.jsp" />

<div class="min-h-screen bg-background">
    <!-- Header -->
    <header class="sticky top-0 z-50 border-b bg-card/95 backdrop-blur supports-[backdrop-filter]:bg-card/60">
        <div class="container mx-auto flex h-16 items-center gap-4 px-4">
            <a href="/marketplace/profile">
                <button class="p-2 hover:bg-gray-100 rounded">
                    <i data-lucide="arrow-left" class="h-5 w-5"></i>
                </button>
            </a>
            <h1 class="font-semibold">프로필 수정</h1>
        </div>
    </header>

    <div class="container mx-auto px-4 py-6 max-w-2xl">
        <!-- Error Message -->
        <c:if test="${not empty errorMessage}">
            <div class="mb-4 p-4 bg-red-50 border border-red-200 rounded-md text-red-700">
                ${errorMessage}
            </div>
        </c:if>

        <form method="post" action="/marketplace/profile/edit" enctype="multipart/form-data" class="bg-white rounded-lg border p-6 shadow-sm">
            <!-- 프로필 이미지 -->
            <div class="mb-6">
                <label class="block text-sm font-medium mb-2">프로필 이미지</label>
                <div class="flex items-center gap-4">
                    <div class="h-24 w-24 border-4 border-gray-200 rounded-full bg-gradient-to-br from-blue-500 to-purple-500 overflow-hidden">
                        <c:if test="${user.avatarUrl != null}">
                            <img src="${user.avatarUrl}" alt="프로필" class="w-full h-full object-cover" id="avatarPreview">
                        </c:if>
                    </div>
                    <div>
                        <input type="file" name="avatar" id="avatarInput" accept="image/*" class="hidden" onchange="previewAvatar(this)">
                        <button type="button" onclick="document.getElementById('avatarInput').click()" class="px-4 py-2 border rounded-md hover:bg-gray-50 text-sm">
                            이미지 변경
                        </button>
                        <p class="text-xs text-gray-500 mt-1">JPG, PNG (최대 5MB)</p>
                    </div>
                </div>
            </div>

            <!-- 표시 이름 -->
            <div class="mb-4">
                <label for="displayName" class="block text-sm font-medium mb-2">표시 이름</label>
                <input
                    type="text"
                    id="displayName"
                    name="displayName"
                    value="${user.displayName != null ? user.displayName : ''}"
                    class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                    placeholder="표시할 이름을 입력하세요"
                />
            </div>

            <!-- 사용자명 -->
            <div class="mb-4">
                <label for="username" class="block text-sm font-medium mb-2">사용자명</label>
                <input
                    type="text"
                    id="username"
                    name="username"
                    value="${user.username != null ? user.username : ''}"
                    class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                    placeholder="사용자명 (URL용)"
                />
                <p class="text-xs text-gray-500 mt-1">프로필 URL에 사용됩니다. 영문, 숫자, 언더스코어만 사용 가능합니다.</p>
            </div>

            <!-- 자기소개 -->
            <div class="mb-4">
                <label for="bio" class="block text-sm font-medium mb-2">자기소개</label>
                <textarea
                    id="bio"
                    name="bio"
                    rows="4"
                    class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                    placeholder="자기소개를 입력하세요"
                >${user.bio != null ? user.bio : ''}</textarea>
            </div>

            <!-- 웹사이트 -->
            <div class="mb-4">
                <label for="website" class="block text-sm font-medium mb-2">웹사이트</label>
                <input
                    type="url"
                    id="website"
                    name="website"
                    value="${user.website != null ? user.website : ''}"
                    class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                    placeholder="https://example.com"
                />
            </div>

            <!-- 위치 -->
            <div class="mb-6">
                <label for="location" class="block text-sm font-medium mb-2">위치</label>
                <input
                    type="text"
                    id="location"
                    name="location"
                    value="${user.location != null ? user.location : ''}"
                    class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                    placeholder="예: 서울, 대한민국"
                />
            </div>

            <!-- 버튼 -->
            <div class="flex gap-3">
                <button
                    type="submit"
                    class="flex-1 px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700"
                >
                    저장
                </button>
                <a
                    href="/marketplace/profile"
                    class="flex-1 px-4 py-2 border rounded-md hover:bg-gray-50 text-center"
                >
                    취소
                </a>
            </div>
        </form>
    </div>
</div>

<script>
    function previewAvatar(input) {
        if (input.files && input.files[0]) {
            const reader = new FileReader();
            reader.onload = function(e) {
                const preview = document.getElementById('avatarPreview');
                if (preview) {
                    preview.src = e.target.result;
                } else {
                    const avatarDiv = input.closest('.flex').querySelector('.rounded-full');
                    avatarDiv.innerHTML = '<img src="' + e.target.result + '" alt="프로필" class="w-full h-full object-cover" id="avatarPreview">';
                }
            };
            reader.readAsDataURL(input.files[0]);
        }
    }
</script>

<jsp:include page="../layout/footer.jsp" />

