<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="pageTitle" value="새 글 작성" />
<jsp:include page="../../layout/header.jsp" />

<div class="min-h-screen bg-background">
    <header class="sticky top-0 z-50 border-b bg-card">
        <div class="container mx-auto flex h-16 items-center justify-between px-4">
            <div class="flex items-center gap-4">
                <a href="/marketplace/community">
                    <button class="p-2 hover:bg-gray-100 rounded">
                        <i data-lucide="arrow-left" class="h-5 w-5"></i>
                    </button>
                </a>
                <h1 class="font-semibold text-xl">새 글 작성</h1>
            </div>
            <button onclick="submitPost()" class="px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 disabled:opacity-50" id="submitBtn" disabled>
                게시하기
            </button>
        </div>
    </header>

    <div class="container mx-auto px-4 py-6 max-w-3xl">
        <form id="postForm" method="post" action="/marketplace/community/post" enctype="multipart/form-data">
            <div class="bg-white rounded-lg border p-6 shadow-sm space-y-6">
                <!-- 제목 -->
                <div>
                    <label class="block text-sm font-medium mb-2">제목 *</label>
                    <input 
                        type="text" 
                        name="title" 
                        id="titleInput"
                        placeholder="제목을 입력하세요"
                        class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                        required
                        maxlength="200"
                        oninput="checkFormValid()"
                    />
                </div>

                <!-- 내용 -->
                <div>
                    <label class="block text-sm font-medium mb-2">내용 *</label>
                    <textarea 
                        name="content"
                        id="contentInput"
                        placeholder="내용을 입력하세요"
                        class="w-full min-h-[300px] px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 resize-none"
                        required
                        oninput="checkFormValid()"
                    ></textarea>
                </div>

                <!-- 이미지 -->
                <div>
                    <label class="block text-sm font-medium mb-2">이미지 (선택)</label>
                    <input 
                        type="file" 
                        name="image" 
                        id="imageInput"
                        accept="image/*"
                        class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                        onchange="previewImage(this)"
                    />
                    <div id="imagePreview" class="mt-2 hidden">
                        <img id="previewImg" src="" alt="미리보기" class="max-w-full max-h-64 rounded-lg">
                    </div>
                </div>
            </div>
        </form>
    </div>
</div>

<script>
    function checkFormValid() {
        const title = document.getElementById('titleInput').value.trim();
        const content = document.getElementById('contentInput').value.trim();
        const submitBtn = document.getElementById('submitBtn');
        
        if (title && content) {
            submitBtn.disabled = false;
        } else {
            submitBtn.disabled = true;
        }
    }

    function previewImage(input) {
        if (input.files && input.files[0]) {
            const reader = new FileReader();
            reader.onload = function(e) {
                document.getElementById('previewImg').src = e.target.result;
                document.getElementById('imagePreview').classList.remove('hidden');
            };
            reader.readAsDataURL(input.files[0]);
        }
    }

    function submitPost() {
        document.getElementById('postForm').submit();
    }
</script>

<jsp:include page="../../layout/footer.jsp" />

