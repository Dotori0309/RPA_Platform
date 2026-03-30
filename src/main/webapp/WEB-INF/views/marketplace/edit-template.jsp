<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<c:set var="pageTitle" value="템플릿 수정" />
<jsp:include page="../layout/header.jsp" />

<div class="min-h-screen bg-background">
    <header class="sticky top-0 z-50 border-b bg-card">
        <div class="container mx-auto flex h-16 items-center justify-between px-4">
            <div class="flex items-center gap-4">
                <a href="/marketplace/post/${template.templateId}">
                    <button class="p-2 hover:bg-gray-100 rounded">
                        <i data-lucide="arrow-left" class="h-5 w-5"></i>
                    </button>
                </a>
                <h1 class="font-semibold text-xl">템플릿 수정</h1>
            </div>
            <button onclick="submitForm()" class="px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 disabled:opacity-50" id="submitBtn">
                저장하기
            </button>
        </div>
    </header>

    <div class="container mx-auto px-4 py-6 max-w-3xl">
        <form id="templateForm" method="post" action="/marketplace/post/${template.templateId}/edit" enctype="multipart/form-data">
            <div class="bg-white rounded-lg border p-6 shadow-sm space-y-6">
                <!-- 제목 -->
                <div>
                    <label class="block text-sm font-medium mb-2">템플릿 제목 *</label>
                    <input 
                        type="text" 
                        name="title" 
                        id="titleInput"
                        value="${template.title}"
                        placeholder="템플릿 제목을 입력하세요"
                        class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                        required
                        maxlength="200"
                        oninput="checkFormValid()"
                    />
                </div>

                <!-- 설명 -->
                <div>
                    <label class="block text-sm font-medium mb-2">템플릿 설명 *</label>
                    <textarea 
                        name="description"
                        id="descriptionInput"
                        placeholder="템플릿에 대한 자세한 설명을 입력하세요"
                        class="w-full min-h-[200px] px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 resize-none"
                        required
                        maxlength="5000"
                        oninput="updateCharCount(); checkFormValid();"
                    >${template.description}</textarea>
                    <p class="text-xs text-gray-500 mt-1">
                        <span id="charCount">${fn:length(template.description)}</span> / 5000자
                    </p>
                </div>

                <!-- 카테고리 -->
                <div>
                    <label class="block text-sm font-medium mb-2">카테고리</label>
                    <select 
                        name="categoryId" 
                        class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                    >
                        <option value="">카테고리 선택</option>
                        <c:forEach items="${categories}" var="category">
                            <option value="${category.categoryId}" ${template.categoryId == category.categoryId ? 'selected' : ''}>
                                ${category.name}
                            </option>
                        </c:forEach>
                    </select>
                </div>

                <!-- 가격 및 상태 -->
                <div class="grid grid-cols-2 gap-4">
                    <div>
                        <label class="block text-sm font-medium mb-2">가격 (원)</label>
                        <input 
                            type="number" 
                            name="price" 
                            value="<fmt:formatNumber value='${template.price}' pattern='0' />"
                            min="0" 
                            step="100"
                            placeholder="0"
                            class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                        />
                    </div>
                    <div>
                        <label class="block text-sm font-medium mb-2">상태</label>
                        <select 
                            name="status" 
                            class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                        >
                            <option value="판매중" ${template.status == '판매중' ? 'selected' : ''}>판매중</option>
                            <option value="무료" ${template.status == '무료' ? 'selected' : ''}>무료</option>
                            <option value="프리미엄" ${template.status == '프리미엄' ? 'selected' : ''}>프리미엄</option>
                            <option value="판매중지" ${template.status == '판매중지' ? 'selected' : ''}>판매중지</option>
                        </select>
                    </div>
                </div>

                <!-- 썸네일 이미지 -->
                <div>
                    <label class="block text-sm font-medium mb-2">썸네일 이미지</label>
                    <div class="space-y-2">
                        <c:if test="${template.thumbnailUrl != null && !template.thumbnailUrl.isEmpty()}">
                            <div class="relative w-32 h-32 rounded-lg overflow-hidden border">
                                <img src="${template.thumbnailUrl}" alt="썸네일" class="w-full h-full object-cover" />
                            </div>
                        </c:if>
                        <input 
                            type="file" 
                            name="thumbnail" 
                            accept="image/*"
                            class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                        />
                    </div>
                </div>

                <!-- 태그 -->
                <div>
                    <label class="block text-sm font-medium mb-2">태그 (최대 5개)</label>
                    <div class="flex gap-2">
                        <input 
                            type="text" 
                            id="tagInput"
                            placeholder="예: 자동화, 웹스크래핑"
                            class="flex-1 px-3 py-2 border rounded-md text-sm focus:outline-none focus:ring-2 focus:ring-blue-500"
                            onkeypress="if(event.key === 'Enter') { event.preventDefault(); addTag(); }"
                            <c:if test="${template.tags != null && template.tags.size() >= 5}">disabled</c:if>
                        />
                        <button type="button" onclick="addTag()" class="px-4 py-2 border rounded-md hover:bg-gray-50" 
                                id="addTagBtn" 
                                <c:if test="${template.tags != null && template.tags.size() >= 5}">disabled</c:if>>
                            추가
                        </button>
                    </div>
                    <div id="tagsList" class="flex flex-wrap gap-2 mt-2">
                        <c:if test="${template.tags != null}">
                            <c:forEach items="${template.tags}" var="tag">
                                <span class="inline-flex items-center px-2 py-1 bg-gray-100 rounded gap-1">
                                    #${tag}
                                    <button type="button" onclick="removeTag('${tag}')" class="ml-1 hover:bg-red-100 rounded-full">
                                        <i data-lucide="x" class="h-3 w-3"></i>
                                    </button>
                                </span>
                            </c:forEach>
                        </c:if>
                    </div>
                    <input type="hidden" name="tags" id="tagsHidden" />
                </div>
            </div>
        </form>
    </div>
</div>

<script>
    let tags = [];
    <c:if test="${template.tags != null}">
        <c:forEach items="${template.tags}" var="tag">
            tags.push('${tag}');
        </c:forEach>
    </c:if>
    
    // 초기 태그 렌더링
    if (tags.length > 0) {
        renderTags();
        updateTagInputState();
    }

    function updateCharCount() {
        const description = document.getElementById('descriptionInput').value;
        document.getElementById('charCount').textContent = description.length;
    }

    function checkFormValid() {
        const title = document.getElementById('titleInput').value.trim();
        const description = document.getElementById('descriptionInput').value.trim();
        const submitBtn = document.getElementById('submitBtn');
        submitBtn.disabled = title.length === 0 || description.length === 0;
    }

    function addTag() {
        const input = document.getElementById('tagInput');
        const tag = input.value.trim();
        
        if (tag && tags.length < 5 && !tags.includes(tag)) {
            tags.push(tag);
            renderTags();
            input.value = '';
            updateTagInputState();
        }
    }

    function removeTag(tag) {
        tags = tags.filter(t => t !== tag);
        renderTags();
        updateTagInputState();
    }

    function updateTagInputState() {
        const input = document.getElementById('tagInput');
        const addBtn = document.getElementById('addTagBtn');
        const disabled = tags.length >= 5;
        input.disabled = disabled;
        addBtn.disabled = disabled;
    }

    function escapeHtml(text) {
        if (!text) return '';
        var map = {
            '&': '&amp;',
            '<': '&lt;',
            '>': '&gt;',
            '"': '&quot;',
            "'": '&#39;'
        };
        return text.replace(/[&<>"']/g, function(m) { return map[m]; });
    }
    
    function escapeForJs(text) {
        if (!text) return '';
        return text.replace(/\\/g, '\\\\').replace(/'/g, "\\'").replace(/"/g, '\\"').replace(/\n/g, '\\n').replace(/\r/g, '\\r');
    }
    
    function renderTags() {
        const tagsList = document.getElementById('tagsList');
        const tagsHidden = document.getElementById('tagsHidden');
        
        if (!tagsList || !tagsHidden) {
            console.error('tagsList or tagsHidden element not found');
            return;
        }
        
        // 기존 내용 초기화
        tagsList.innerHTML = '';
        
        // 각 태그를 문자열 연결 방식으로 생성
        var html = '';
        for (var i = 0; i < tags.length; i++) {
            var tag = tags[i];
            if (!tag || typeof tag !== 'string' || tag.trim() === '') continue;
            
            var tagTrimmed = tag.trim();
            var escapedTag = escapeForJs(tagTrimmed);
            var displayTag = escapeHtml(tagTrimmed);
            
            html += '<span class="inline-flex items-center px-2 py-1 bg-gray-100 rounded gap-1">';
            html += '#' + displayTag;
            html += '<button type="button" onclick="removeTag(\'' + escapedTag + '\')" class="ml-1 hover:bg-red-100 rounded-full">';
            html += '<i data-lucide="x" class="h-3 w-3"></i>';
            html += '</button>';
            html += '</span>';
        }
        
        tagsList.innerHTML = html;
        tagsHidden.value = tags.join(',');
        
        // Lucide 아이콘 다시 초기화
        if (typeof lucide !== 'undefined' && lucide.createIcons) {
            lucide.createIcons();
        }
    }

    function submitForm() {
        document.getElementById('templateForm').submit();
    }

    lucide.createIcons();
</script>

<jsp:include page="../layout/footer.jsp" />

