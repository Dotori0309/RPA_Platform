<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="pageTitle" value="JSON to Python 변환" />
<jsp:include page="../layout/header.jsp" />

<div class="min-h-screen bg-background">
    <!-- Header -->
    <header class="sticky top-0 z-50 border-b bg-card/95 backdrop-blur supports-[backdrop-filter]:bg-card/60">
        <div class="container mx-auto flex h-16 items-center justify-between px-4">
            <div class="flex items-center gap-6">
                <a href="/" class="flex items-center gap-2">
                    <div class="flex h-9 w-9 items-center justify-center rounded-lg bg-blue-600 text-white font-bold">
                        BM
                    </div>
                    <span class="font-semibold text-xl">JSON to Python 변환</span>
                </a>
                <nav class="hidden md:flex gap-6">
                    <a href="/" class="text-sm font-medium text-gray-600 hover:text-gray-900 transition-colors">블록 에디터</a>
                    <a href="/marketplace" class="text-sm font-medium text-blue-600">템플릿 마켓</a>
                    <a href="/marketplace/community" class="text-sm font-medium text-gray-600 hover:text-gray-900 transition-colors">커뮤니티</a>
                    <a href="/marketplace/json-to-code" class="text-sm font-medium text-gray-600 hover:text-gray-900 transition-colors">JSON 변환</a>
                </nav>
            </div>
            <div class="flex items-center gap-3">
                <c:choose>
                    <c:when test="${not empty loginUser}">
                        <div class="relative" id="userMenuContainer">
                            <button
                                    type="button"
                                    class="h-8 w-8 rounded-full bg-gradient-to-br from-blue-500 to-purple-500 cursor-pointer shadow-sm flex items-center justify-center text-xs font-semibold text-white overflow-hidden"
                                    onclick="toggleUserMenu()"
                            >
                                <c:choose>
                                    <c:when test="${loginUser.avatarUrl != null && !empty loginUser.avatarUrl}">
                                        <img src="${loginUser.avatarUrl}" alt="프로필" class="w-full h-full object-cover" onerror="handleImageError(this)">
                                    </c:when>
                                    <c:otherwise>
                                        <span class="sr-only">사용자 메뉴</span>
                                    </c:otherwise>
                                </c:choose>
                            </button>
                            <div
                                    id="userMenu"
                                    class="absolute right-0 mt-2 w-40 bg-white border border-gray-200 rounded-md shadow-lg py-1 text-sm hidden"
                            >
                                <a href="/marketplace/profile" class="block px-4 py-2 hover:bg-gray-100">내 정보</a>
                                <a href="/marketplace/my" class="block px-4 py-2 hover:bg-gray-100">내 템플릿</a>
                                <a href="/" class="block px-4 py-2 hover:bg-gray-100">블록 에디터</a>
                                <button
                                        type="button"
                                        class="w-full text-left px-4 py-2 hover:bg-gray-100"
                                        onclick="document.getElementById('logoutForm').submit()"
                                >
                                    로그아웃
                                </button>
                            </div>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <a href="/login" class="text-sm font-medium text-blue-600 hover:text-blue-500">로그인</a>
                        <a href="/signup" class="text-sm font-medium bg-blue-600 text-white px-3 py-2 rounded-md hover:bg-blue-500">회원가입</a>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </header>

    <!-- 로그아웃용 숨김 폼 -->
    <form id="logoutForm" method="post" action="/logout" class="hidden"></form>

    <div class="container mx-auto px-4 py-8 max-w-4xl">
        <div class="bg-white rounded-lg border p-6 shadow-sm">
            <h1 class="text-2xl font-bold mb-2">JSON to Python 변환</h1>
            <p class="text-gray-600 mb-6">블록 에디터에서 다운로드한 JSON 파일을 Python 코드로 변환하세요.</p>

            <!-- 파일 업로드 영역 -->
            <div class="mb-6">
                <label class="block text-sm font-medium text-gray-700 mb-2">JSON 파일 선택</label>
                <div class="border-2 border-dashed border-gray-300 rounded-lg p-8 text-center hover:border-blue-500 transition-colors">
                    <input type="file" id="jsonFileInput" accept=".json" class="hidden" />
                    <label for="jsonFileInput" class="cursor-pointer">
                        <i data-lucide="upload" class="h-12 w-12 text-gray-400 mx-auto mb-4"></i>
                        <p class="text-gray-600 mb-2">JSON 파일을 선택하거나 여기에 드래그하세요</p>
                        <p class="text-sm text-gray-500">최대 10MB</p>
                    </label>
                </div>
                <div id="fileNameDisplay" class="mt-2 text-sm text-gray-600 hidden"></div>
            </div>

            <!-- 또는 JSON 직접 입력 -->
            <div class="mb-6">
                <label class="block text-sm font-medium text-gray-700 mb-2">또는 JSON 직접 입력</label>
                <textarea
                        id="jsonTextInput"
                        rows="10"
                        class="w-full border rounded-md p-3 font-mono text-sm focus:outline-none focus:ring-2 focus:ring-blue-500"
                        placeholder='{"blocks":[...],"blockConnections":{...}}'
                ></textarea>
            </div>

            <!-- 변환 버튼 -->
            <div class="flex gap-4">
                <button
                        onclick="convertJsonToPython()"
                        id="convertBtn"
                        class="flex-1 px-6 py-3 bg-blue-600 text-white rounded-md hover:bg-blue-700 font-medium disabled:bg-gray-300 disabled:cursor-not-allowed"
                        disabled
                >
                    <i data-lucide="code" class="h-5 w-5 inline mr-2"></i>
                    Python 코드 생성
                </button>
                <button
                        onclick="clearInputs()"
                        class="px-6 py-3 bg-gray-200 text-gray-700 rounded-md hover:bg-gray-300 font-medium"
                >
                    <i data-lucide="x" class="h-5 w-5 inline mr-2"></i>
                    초기화
                </button>
            </div>

            <!-- 결과 영역 -->
            <div id="resultArea" class="mt-6 hidden">
                <div class="flex items-center justify-between mb-2">
                    <label class="block text-sm font-medium text-gray-700">생성된 Python 코드</label>
                    <button
                            onclick="downloadPythonCode()"
                            class="px-4 py-2 bg-green-600 text-white rounded-md hover:bg-green-700 text-sm"
                    >
                        <i data-lucide="download" class="h-4 w-4 inline mr-1"></i>
                        다운로드
                    </button>
                </div>
                <div class="border rounded-md bg-gray-50 p-4 max-h-96 overflow-y-auto">
                    <pre id="pythonCodeOutput" class="text-sm font-mono whitespace-pre-wrap"></pre>
                </div>
            </div>

            <!-- 에러 메시지 -->
            <div id="errorMessage" class="mt-4 hidden">
                <div class="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded">
                    <p id="errorText"></p>
                </div>
            </div>
        </div>

        <!-- 사용 방법 안내 -->
        <div class="bg-blue-50 border border-blue-200 rounded-lg p-6 mt-6">
            <h3 class="font-semibold text-blue-900 mb-2">사용 방법</h3>
            <ol class="list-decimal list-inside space-y-2 text-sm text-blue-800">
                <li>블록 에디터에서 템플릿을 저장하면 JSON 파일이 다운로드됩니다.</li>
                <li>다운로드한 JSON 파일을 업로드하거나, JSON 내용을 직접 입력하세요.</li>
                <li>"Python 코드 생성" 버튼을 클릭하면 자동화 스크립트가 생성됩니다.</li>
                <li>생성된 Python 코드를 다운로드하여 실행할 수 있습니다.</li>
            </ol>
        </div>
    </div>
</div>

<script>
    let pythonCode = '';
    let jsonData = null;

    // 파일 입력 변경 감지
    document.getElementById('jsonFileInput').addEventListener('change', function(e) {
        const file = e.target.files[0];
        if (file) {
            document.getElementById('fileNameDisplay').textContent = '선택된 파일: ' + file.name;
            document.getElementById('fileNameDisplay').classList.remove('hidden');
            document.getElementById('jsonTextInput').value = '';
            
            const reader = new FileReader();
            reader.onload = function(event) {
                try {
                    jsonData = JSON.parse(event.target.result);
                    document.getElementById('convertBtn').disabled = false;
                    document.getElementById('errorMessage').classList.add('hidden');
                } catch (error) {
                    showError('JSON 파일 형식이 올바르지 않습니다: ' + error.message);
                    document.getElementById('convertBtn').disabled = true;
                }
            };
            reader.readAsText(file);
        }
    });

    // JSON 텍스트 입력 변경 감지
    document.getElementById('jsonTextInput').addEventListener('input', function(e) {
        const text = e.target.value.trim();
        if (text) {
            try {
                jsonData = JSON.parse(text);
                document.getElementById('convertBtn').disabled = false;
                document.getElementById('errorMessage').classList.add('hidden');
                document.getElementById('fileNameDisplay').classList.add('hidden');
            } catch (error) {
                document.getElementById('convertBtn').disabled = true;
                if (text.length > 10) { // 충분히 입력되었을 때만 에러 표시
                    showError('JSON 형식이 올바르지 않습니다: ' + error.message);
                }
            }
        } else {
            document.getElementById('convertBtn').disabled = true;
            document.getElementById('errorMessage').classList.add('hidden');
        }
    });

    // JSON을 Python 코드로 변환
    function convertJsonToPython() {
        // JSON 데이터 가져오기
        if (!jsonData) {
            const textInput = document.getElementById('jsonTextInput').value.trim();
            if (textInput) {
                try {
                    jsonData = JSON.parse(textInput);
                } catch (error) {
                    showError('JSON 형식이 올바르지 않습니다: ' + error.message);
                    return;
                }
            } else {
                showError('JSON 파일을 선택하거나 JSON 내용을 입력해주세요.');
                return;
            }
        }

        // 블록 데이터 추출
        let blocks = [];
        if (jsonData.blocks && Array.isArray(jsonData.blocks)) {
            blocks = jsonData.blocks;
        } else if (Array.isArray(jsonData)) {
            blocks = jsonData;
        } else {
            showError('JSON에 블록 데이터가 없습니다. 올바른 형식의 JSON 파일인지 확인해주세요.');
            return;
        }

        if (blocks.length === 0) {
            showError('블록이 없는 템플릿입니다.');
            return;
        }

        // blockConnections 정보가 있으면 블록의 connections에 반영
        if (jsonData.blockConnections && typeof jsonData.blockConnections === 'object') {
            blocks.forEach(block => {
                if (!block.connections) {
                    block.connections = {};
                }
                // blockConnections에서 이 블록이 다른 블록을 가리키는 경우
                if (jsonData.blockConnections[block.id] && Array.isArray(jsonData.blockConnections[block.id])) {
                    const nextBlockId = jsonData.blockConnections[block.id][0];
                    if (nextBlockId) {
                        block.connections.next = nextBlockId;
                    }
                }
            });
        }

        // 변환 버튼 비활성화
        const convertBtn = document.getElementById('convertBtn');
        convertBtn.disabled = true;
        convertBtn.innerHTML = '<i data-lucide="loader" class="h-5 w-5 inline mr-2 animate-spin"></i> 생성 중...';

        // API 호출
        const apiUrl = window.location.origin;
        fetch(apiUrl + '/api/marketplace/generate-python', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
            },
            credentials: 'include',
            body: JSON.stringify({
                blocks: blocks,
                blockTypes: null // 서버에서 기본 블록 타입 사용
            })
        })
        .then(response => response.json())
        .then(data => {
            if (data.error) {
                showError('코드 생성 실패: ' + data.error);
            } else {
                pythonCode = data.code;
                document.getElementById('pythonCodeOutput').textContent = pythonCode;
                document.getElementById('resultArea').classList.remove('hidden');
                document.getElementById('errorMessage').classList.add('hidden');
            }
        })
        .catch(error => {
            showError('코드 생성 중 오류가 발생했습니다: ' + error.message);
            console.error('Error:', error);
        })
        .finally(() => {
            convertBtn.disabled = false;
            convertBtn.innerHTML = '<i data-lucide="code" class="h-5 w-5 inline mr-2"></i> Python 코드 생성';
        });
    }

    // Python 코드 다운로드
    function downloadPythonCode() {
        if (!pythonCode) {
            alert('생성된 코드가 없습니다.');
            return;
        }

        const blob = new Blob([pythonCode], { type: 'text/python' });
        const url = URL.createObjectURL(blob);
        const a = document.createElement('a');
        a.href = url;
        a.download = 'automation_' + Date.now() + '.py';
        document.body.appendChild(a);
        a.click();
        document.body.removeChild(a);
        URL.revokeObjectURL(url);
    }

    // 입력 초기화
    function clearInputs() {
        document.getElementById('jsonFileInput').value = '';
        document.getElementById('jsonTextInput').value = '';
        document.getElementById('fileNameDisplay').classList.add('hidden');
        document.getElementById('resultArea').classList.add('hidden');
        document.getElementById('errorMessage').classList.add('hidden');
        document.getElementById('convertBtn').disabled = true;
        jsonData = null;
        pythonCode = '';
    }

    // 에러 메시지 표시
    function showError(message) {
        document.getElementById('errorText').textContent = message;
        document.getElementById('errorMessage').classList.remove('hidden');
        document.getElementById('resultArea').classList.add('hidden');
    }

    // 이미지 에러 핸들러
    function handleImageError(img) {
        if (!img) return;
        if (img.dataset.errorHandled === 'true') return;
        img.dataset.errorHandled = 'true';
        img.onerror = null;
        img.style.display = 'none';
        
        const parent = img.parentElement;
        if (!parent) return;
        if (parent.querySelector('.image-error-placeholder')) return;
        
        const defaultDiv = document.createElement('div');
        defaultDiv.className = 'image-error-placeholder w-full h-full bg-gradient-to-br from-blue-500 to-purple-500';
        parent.appendChild(defaultDiv);
    }

    // 사용자 메뉴 토글
    function toggleUserMenu() {
        const menu = document.getElementById('userMenu');
        if (menu) {
            menu.classList.toggle('hidden');
        }
    }

    // 문서 클릭 시 메뉴 닫기
    document.addEventListener('click', function(event) {
        const userMenuContainer = document.getElementById('userMenuContainer');
        const userMenu = document.getElementById('userMenu');
        if (userMenuContainer && userMenu && !userMenuContainer.contains(event.target)) {
            userMenu.classList.add('hidden');
        }
    });

    // Lucide 아이콘 초기화
    lucide.createIcons();
</script>

<jsp:include page="../layout/footer.jsp" />

