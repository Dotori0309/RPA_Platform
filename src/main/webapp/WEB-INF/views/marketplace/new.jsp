<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="pageTitle" value="새 글 작성" />
<jsp:include page="../layout/header.jsp" />

<div class="min-h-screen bg-background">
    <!-- Header -->
    <header class="sticky top-0 z-50 border-b bg-card">
        <div class="container mx-auto flex h-16 items-center justify-between px-4">
            <div class="flex items-center gap-4">
                <a href="/marketplace">
                    <button class="p-2 hover:bg-gray-100 rounded">
                        <i data-lucide="arrow-left" class="h-5 w-5"></i>
                    </button>
                </a>
                <h1 class="font-semibold text-xl">${editTemplate != null ? '템플릿 게시' : '템플릿 등록'}</h1>
            </div>
            <button onclick="submitPost()" class="px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 disabled:opacity-50" id="submitBtn" disabled>
                게시하기
            </button>
        </div>
    </header>

    <div class="container mx-auto px-4 py-6 max-w-3xl">
        <form id="postForm" method="post" action="/marketplace/post" enctype="multipart/form-data">
            <c:if test="${editTemplate != null}">
                <input type="hidden" name="templateId" value="${editTemplate.templateId}" />
            </c:if>
            <div class="bg-white rounded-lg border p-6 shadow-sm space-y-6">
                <!-- 제목 -->
                    <div>
                    <label class="block text-sm font-medium mb-2">템플릿 제목 *</label>
                    <input 
                        type="text" 
                        name="title" 
                        id="titleInput"
                        placeholder="템플릿 제목을 입력하세요"
                        value="${editTemplate != null ? editTemplate.title : ''}"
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
                    ><c:if test="${editTemplate != null}">${editTemplate.description}</c:if></textarea>
                    <p class="text-xs text-gray-500 mt-1">
                        <span id="charCount">0</span> / 5000자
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
                            <option value="${category.categoryId}" ${editTemplate != null && editTemplate.categoryId != null && editTemplate.categoryId == category.categoryId ? 'selected' : ''}>${category.name}</option>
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
                            value="${editTemplate != null && editTemplate.price != null ? editTemplate.price : '0'}"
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
                            <option value="판매중" ${editTemplate != null && editTemplate.status == '판매중' ? 'selected' : ''}>판매중</option>
                            <option value="무료" ${editTemplate != null && editTemplate.status == '무료' ? 'selected' : ''}>무료</option>
                            <option value="프리미엄" ${editTemplate != null && editTemplate.status == '프리미엄' ? 'selected' : ''}>프리미엄</option>
                        </select>
                    </div>
                </div>

                <!-- 썸네일 이미지 -->
                <div>
                    <label class="block text-sm font-medium mb-2">썸네일 이미지</label>
                    <input 
                        type="file" 
                        name="thumbnail" 
                        accept="image/*"
                        class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                    />
                </div>

                <!-- 템플릿 파일 -->
                <div>
                    <label class="block text-sm font-medium mb-2">템플릿 파일 (Python, JSON, ZIP 등)</label>
                    <input 
                        type="file" 
                        name="templateFiles" 
                        multiple
                        accept=".py,.json,.zip,.txt"
                        class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                    />
                    <p class="text-xs text-gray-500 mt-1">여러 파일을 선택할 수 있습니다.</p>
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
                            <button type="button" onclick="addTag()" class="px-4 py-2 border rounded-md hover:bg-gray-50" id="addTagBtn">
                                추가
                            </button>
                        </div>

                        <div id="tagsList" class="flex flex-wrap gap-2 mt-2"></div>
                        <input type="hidden" name="tags" id="tagsHidden" />
                    </div>
                </div>

            </div>
        </form>
    </div>
</div>

<script>
    let tags = [];
    
    // 페이지 로드 시 기존 템플릿 정보가 있으면 태그 로드
    <c:if test="${editTemplate != null && editTemplate.tags != null}">
        tags = [
            <c:forEach items="${editTemplate.tags}" var="tag" varStatus="status">
                '<c:out value="${tag}" />'<c:if test="${!status.last}">,</c:if>
            </c:forEach>
        ];
        if (tags.length > 0) {
            renderTags();
            updateTagInputState();
        }
    </c:if>
    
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
    
    // 페이지 로드 시 폼 유효성 검사
    window.addEventListener('DOMContentLoaded', function() {
        checkFormValid();
        updateCharCount();
    });
    
    function addTag() {
        const input = document.getElementById('tagInput');
        if (!input) {
            console.error('tagInput element not found');
            return;
        }
        
        const tag = input.value.trim();
        console.log('Adding tag:', tag); // 디버깅용
        
        if (!tag) {
            alert('태그를 입력해주세요.');
            return;
        }
        
        if (tags.length >= 5) {
            alert('태그는 최대 5개까지 추가할 수 있습니다.');
            return;
        }
        
        if (tags.includes(tag)) {
            alert('이미 추가된 태그입니다.');
            return;
        }
        
        tags.push(tag);
        console.log('Tags array:', tags); // 디버깅용
        renderTags();
        input.value = '';
        updateTagInputState();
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
        
        console.log('Rendering tags, count:', tags.length, 'tags:', tags);
        
        // 기존 내용 초기화
        tagsList.innerHTML = '';
        
        // 각 태그를 DOM으로 직접 생성
        for (var i = 0; i < tags.length; i++) {
            var tag = tags[i];
            if (!tag || typeof tag !== 'string') {
                console.warn('Invalid tag at index', i, ':', tag);
                continue;
            }
            
            var tagTrimmed = tag.trim();
            if (tagTrimmed === '') {
                console.warn('Empty tag at index', i);
                continue;
            }
            
            // 태그 스팬 생성
            var tagSpan = document.createElement('span');
            tagSpan.className = 'inline-flex items-center px-2 py-1 bg-gray-100 rounded gap-1';
            
            // #태그명 텍스트 노드 생성
            var hashText = document.createTextNode('#');
            var tagText = document.createTextNode(tagTrimmed);
            tagSpan.appendChild(hashText);
            tagSpan.appendChild(tagText);
            
            // 삭제 버튼 생성
            var removeBtn = document.createElement('button');
            removeBtn.type = 'button';
            removeBtn.className = 'ml-1 hover:bg-red-100 rounded-full';
            removeBtn.onclick = (function(tagValue) {
                return function() {
                    removeTag(tagValue);
                };
            })(tagTrimmed);
            
            var icon = document.createElement('i');
            icon.setAttribute('data-lucide', 'x');
            icon.className = 'h-3 w-3';
            removeBtn.appendChild(icon);
            
            tagSpan.appendChild(removeBtn);
            tagsList.appendChild(tagSpan);
        }
        
        tagsHidden.value = tags.join(',');
        console.log('Hidden input value:', tagsHidden.value);
        
        // Lucide 아이콘 다시 초기화
        if (typeof lucide !== 'undefined' && lucide.createIcons) {
            lucide.createIcons();
        }
    }
    
    
    function submitPost() {
        document.getElementById('postForm').submit();
    }
</script>

<jsp:include page="../layout/footer.jsp" />

