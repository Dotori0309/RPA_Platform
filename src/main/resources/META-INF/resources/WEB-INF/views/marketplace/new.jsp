<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="pageTitle" value="새 글 작성" />
<jsp:include page="../layout/header.jsp" />

<div class="min-h-screen bg-background">
    <!-- Header -->
    <header class="sticky top-0 z-50 border-b bg-white">
        <div class="container mx-auto flex h-16 items-center justify-between px-4">
            <div class="flex items-center gap-4">
                <a href="/marketplace">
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
        <form id="postForm" method="post" action="/marketplace/post" enctype="multipart/form-data">
            <div class="bg-white rounded-lg border p-6 shadow-sm">
                <!-- Author Info -->
                <div class="flex items-center gap-3 mb-6">
                    <div class="h-12 w-12 rounded-full bg-gradient-to-br from-blue-500 to-purple-500"></div>
                    <div>
                        <h3 class="font-semibold">작성자 이름</h3>
                        <p class="text-sm text-gray-500">@username</p>
                    </div>
                </div>

                <!-- Content Input -->
                <div class="space-y-4">
                    <textarea 
                        name="content"
                        id="contentInput"
                        placeholder="무슨 생각을 하고 계신가요? 커뮤니티와 함께 나누고 싶은 생각, 팁, 질문 등을 자유롭게 작성해 보세요."
                        class="w-full min-h-[200px] text-base resize-none border-0 focus:outline-none p-0"
                        maxlength="5000"
                        oninput="updateCharCount(); checkFormValid();"
                    ></textarea>

                    <!-- Image Preview -->
                    <div id="imagePreview" class="hidden relative rounded-lg overflow-hidden border">
                        <img id="previewImg" src="" alt="이미지 미리보기" class="w-full h-auto" />
                        <button 
                            type="button"
                            onclick="removeImage()"
                            class="absolute top-2 right-2 p-2 bg-red-600 text-white rounded hover:bg-red-700"
                        >
                            <i data-lucide="x" class="h-4 w-4"></i>
                        </button>
                    </div>

                    <!-- Tags Input -->
                    <div class="space-y-2">
                        <label class="text-sm font-medium flex items-center gap-2">
                            <i data-lucide="hash" class="h-4 w-4"></i>
                            태그 추가 (최대 5개)
                        </label>
                        <div class="flex gap-2">
                            <input 
                                type="text" 
                                id="tagInput"
                                placeholder="예: 자동화, 팁, 워크플로"
                                class="flex-1 px-3 py-2 border rounded-md text-sm focus:outline-none focus:ring-2 focus:ring-blue-500"
                                onkeypress="if(event.key === 'Enter') { event.preventDefault(); addTag(); }"
                            />
                            <button type="button" onclick="addTag()" class="px-4 py-2 border rounded-md hover:bg-gray-50">
                                추가
                            </button>
                        </div>

                        <div id="tagsList" class="flex flex-wrap gap-2 mt-2"></div>
                        <input type="hidden" name="tags" id="tagsHidden" />
                    </div>
                </div>

                <!-- Actions Bar -->
                <div class="flex items-center justify-between mt-6 pt-4 border-t">
                    <div class="flex gap-2">
                        <label class="cursor-pointer inline-flex items-center px-3 py-2 border rounded-md hover:bg-gray-50">
                            <i data-lucide="image-plus" class="h-4 w-4 mr-2"></i>
                            이미지 추가
                            <input 
                                type="file" 
                                name="image"
                                id="imageInput"
                                accept="image/*"
                                class="hidden"
                                onchange="handleImageUpload(this)"
                            />
                        </label>
                    </div>
                    <p class="text-xs text-gray-500">
                        <span id="charCount">0</span> / 5000자
                    </p>
                </div>
            </div>

            <!-- AI Suggestions -->
            <div class="bg-blue-50 border border-blue-200 rounded-lg p-4 mt-4">
                <div class="flex items-start gap-3">
                    <i data-lucide="sparkles" class="h-5 w-5 text-blue-600 mt-0.5"></i>
                    <div>
                        <h3 class="font-semibold text-sm mb-1">AI 글쓰기 팁</h3>
                        <p class="text-sm text-gray-600">
                            예시나 실제 사용 사례를 함께 적어 주면 글이 더 흥미로워져요. 마지막에 질문을 덧붙여서 다른
                            사용자들의 의견을 유도해 보는 것도 좋습니다.
                        </p>
                    </div>
                </div>
            </div>
        </form>
    </div>
</div>

<script>
    let tags = [];
    
    function updateCharCount() {
        const content = document.getElementById('contentInput').value;
        document.getElementById('charCount').textContent = content.length;
    }
    
    function checkFormValid() {
        const content = document.getElementById('contentInput').value.trim();
        const submitBtn = document.getElementById('submitBtn');
        submitBtn.disabled = content.length === 0;
    }
    
    function addTag() {
        const input = document.getElementById('tagInput');
        const tag = input.value.trim();
        
        if (tag && tags.length < 5 && !tags.includes(tag)) {
            tags.push(tag);
            renderTags();
            input.value = '';
        }
    }
    
    function removeTag(tag) {
        tags = tags.filter(t => t !== tag);
        renderTags();
    }
    
    function renderTags() {
        const tagsList = document.getElementById('tagsList');
        const tagsHidden = document.getElementById('tagsHidden');
        
        tagsList.innerHTML = tags.map(tag => `
            <span class="inline-flex items-center px-2 py-1 bg-gray-100 rounded gap-1">
                #${tag}
                <button type="button" onclick="removeTag('${tag}')" class="ml-1 hover:bg-red-100 rounded-full">
                    <i data-lucide="x" class="h-3 w-3"></i>
                </button>
            </span>
        `).join('');
        
        tagsHidden.value = tags.join(',');
        lucide.createIcons();
    }
    
    function handleImageUpload(input) {
        const file = input.files[0];
        if (file) {
            const reader = new FileReader();
            reader.onload = function(e) {
                document.getElementById('previewImg').src = e.target.result;
                document.getElementById('imagePreview').classList.remove('hidden');
                lucide.createIcons();
            };
            reader.readAsDataURL(file);
        }
    }
    
    function removeImage() {
        document.getElementById('imageInput').value = '';
        document.getElementById('imagePreview').classList.add('hidden');
    }
    
    function submitPost() {
        document.getElementById('postForm').submit();
    }
</script>

<jsp:include page="../layout/footer.jsp" />

