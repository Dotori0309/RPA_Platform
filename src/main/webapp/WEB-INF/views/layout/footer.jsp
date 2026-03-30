<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!-- 채팅 위젯 -->
<c:if test="${loginUser != null}">
    <div id="chatWidget" class="fixed bottom-4 right-4 z-50">
        <!-- 채팅 버튼 (접기/펼치기) -->
        <button id="chatToggleBtn" 
                onclick="toggleChatWidget()"
                class="relative w-14 h-14 bg-blue-600 text-white rounded-full shadow-lg hover:bg-blue-700 transition-all flex items-center justify-center">
            <i data-lucide="message-circle" class="h-6 w-6"></i>
            <span id="chatUnreadBadge" class="absolute -top-1 -right-1 bg-red-500 text-white text-xs rounded-full w-5 h-5 flex items-center justify-center hidden">0</span>
        </button>

        <!-- 채팅 창 -->
        <div id="chatWindow" class="hidden absolute bottom-16 right-0 w-80 h-96 bg-white rounded-lg shadow-2xl border flex flex-col">
            <!-- 채팅 헤더 -->
            <div class="flex items-center justify-between p-4 border-b bg-blue-600 text-white rounded-t-lg">
                <h3 class="font-semibold">메시지</h3>
                <button onclick="toggleChatWidget()" class="p-1 hover:bg-blue-700 rounded">
                    <i data-lucide="x" class="h-5 w-5"></i>
                </button>
            </div>

            <!-- 대화방 목록 / 채팅 내용 -->
            <div id="chatContent" class="flex-1 overflow-y-auto">
                <!-- 대화방 목록 -->
                <div id="conversationList" class="h-full">
                    <div class="p-4 text-center text-gray-500">
                        <i data-lucide="message-circle" class="h-8 w-8 mx-auto mb-2"></i>
                        <p>대화방을 선택하세요</p>
                    </div>
                </div>

                <!-- 채팅 메시지 영역 -->
                <div id="messageArea" class="hidden h-full flex flex-col">
                    <div id="messageHeader" class="p-3 border-b bg-gray-50">
                        <button onclick="showConversationList()" class="flex items-center gap-2 text-sm text-gray-600 hover:text-gray-900">
                            <i data-lucide="arrow-left" class="h-4 w-4"></i>
                            <span id="messageHeaderName">대화방</span>
                        </button>
                    </div>
                    <div id="messagesContainer" class="flex-1 overflow-y-auto p-4 space-y-3">
                        <!-- 메시지들이 여기에 동적으로 추가됨 -->
                    </div>
                    <div class="p-3 border-t">
                        <form id="messageForm" onsubmit="sendMessage(event)" class="flex gap-2">
                            <input type="text" 
                                   id="messageInput" 
                                   placeholder="메시지를 입력하세요..." 
                                   class="flex-1 px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                                   required>
                            <button type="submit" class="px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700">
                                <i data-lucide="send" class="h-4 w-4"></i>
                            </button>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        let currentConversationId = null;
        let messagePollInterval = null;

        // 채팅 위젯 토글
        function toggleChatWidget() {
            const chatWindow = document.getElementById('chatWindow');
            const isHidden = chatWindow.classList.contains('hidden');
            
            if (isHidden) {
                chatWindow.classList.remove('hidden');
                loadConversations();
            } else {
                chatWindow.classList.add('hidden');
                stopMessagePolling();
            }
            
            lucide.createIcons();
        }

        // 대화방 목록 로드
        function loadConversations() {
            fetch('/api/chat/conversations', {
                credentials: 'include'
            })
            .then(response => response.json())
            .then(data => {
                if (data.error) {
                    console.error(data.error);
                    return;
                }
                
                updateUnreadBadge(data.unreadCount || 0);
                renderConversationList(data.conversations || []);
            })
            .catch(error => {
                console.error('대화방 목록 로드 실패:', error);
            });
        }

        // 대화방 목록 렌더링
        function renderConversationList(conversations) {
            const listContainer = document.getElementById('conversationList');
            
            if (!listContainer) {
                console.error('conversationList 요소를 찾을 수 없습니다.');
                return;
            }
            
            if (conversations.length === 0) {
                listContainer.innerHTML = '<div class="p-4 text-center text-gray-500">' +
                    '<i data-lucide="message-circle" class="h-8 w-8 mx-auto mb-2"></i>' +
                    '<p>대화방이 없습니다</p>' +
                    '</div>';
                lucide.createIcons();
                return;
            }
            
            // JSP EL 표현식을 JavaScript 변수로 추출
            <c:set var="currentUserIdForList" value="${loginUser.userId}" />
            const currentUserId = ${currentUserIdForList != null ? currentUserIdForList : 'null'};
            listContainer.innerHTML = conversations.map(conv => {
                const otherUser = conv.buyer.userId === currentUserId ? conv.seller : conv.buyer;
                const unreadCount = conv.buyer.userId === currentUserId ? 
                    (conv.buyerUnreadCount || 0) : (conv.sellerUnreadCount || 0);
                const lastMessage = conv.lastMessage ? conv.lastMessage.content : '메시지가 없습니다';
                const lastMessageTime = conv.lastMessage ? conv.lastMessage.createdAtDisplay : '';
                const avatarUrl = otherUser && otherUser.avatarUrl ? otherUser.avatarUrl : '';
                const displayName = otherUser && otherUser.displayName ? otherUser.displayName : '알 수 없음';
                
                // 이미지 로드 실패 시 기본 이미지 표시
                let avatarHtml = '';
                if (avatarUrl) {
                    avatarHtml = '<img src="' + avatarUrl + '" alt="프로필" ' +
                        'class="w-full h-full object-cover" ' +
                        'onerror="this.onerror=null; this.style.display=\'none\'; this.parentElement.style.background=\'linear-gradient(to bottom right, #3b82f6, #a855f7)\';">';
                }
                
                let unreadBadge = '';
                if (unreadCount > 0) {
                    unreadBadge = '<span class="bg-red-500 text-white text-xs rounded-full px-2 py-0.5">' + unreadCount + '</span>';
                }
                
                const conversationId = conv.conversationId || 0;
                return '<div data-conversation-id="' + conversationId + '" ' +
                       'onclick="handleOpenConversation(this)" ' +
                       'class="p-3 border-b hover:bg-gray-50 cursor-pointer">' +
                       '<div class="flex items-start gap-3">' +
                       '<div class="h-10 w-10 rounded-full bg-gradient-to-br from-blue-500 to-purple-500 overflow-hidden flex-shrink-0">' +
                       avatarHtml +
                       '</div>' +
                       '<div class="flex-1 min-w-0">' +
                       '<div class="flex items-center justify-between mb-1">' +
                       '<span class="font-semibold text-sm">' + displayName + '</span>' +
                       unreadBadge +
                       '</div>' +
                       '<p class="text-xs text-gray-600 truncate">' + lastMessage + '</p>' +
                       '<p class="text-xs text-gray-400 mt-1">' + lastMessageTime + '</p>' +
                       '</div>' +
                       '</div>' +
                       '</div>';
            }).join('');
            
            lucide.createIcons();
        }

        // 대화방 열기 (data-* 속성에서 conversationId 읽기)
        function handleOpenConversation(element) {
            const conversationId = element.getAttribute('data-conversation-id');
            if (!conversationId || conversationId === '0' || conversationId === 'undefined' || conversationId === 'null') {
                console.error('유효하지 않은 conversationId:', conversationId);
                alert('대화방을 열 수 없습니다.');
                return;
            }
            openConversation(Number(conversationId));
        }
        
        // 대화방 열기
        function openConversation(conversationId) {
            if (!conversationId || conversationId === 0 || isNaN(conversationId)) {
                console.error('유효하지 않은 conversationId:', conversationId);
                alert('대화방을 열 수 없습니다.');
                return;
            }
            
            currentConversationId = conversationId;
            
            // JSP EL 표현식을 JavaScript 변수로 추출
            <c:set var="currentUserId" value="${loginUser.userId}" />
            const currentUserId = ${currentUserId != null ? currentUserId : 'null'};
            
            fetch('/api/chat/conversation/' + conversationId, {
                credentials: 'include',
                headers: {
                    'Content-Type': 'application/json'
                }
            })
            .then(response => {
                if (!response.ok) {
                    return response.text().then(text => {
                        console.error('응답 상태:', response.status, '응답 내용:', text);
                        throw new Error('대화방을 불러올 수 없습니다.');
                    });
                }
                return response.json();
            })
            .then(data => {
                if (data.error) {
                    console.error(data.error);
                    return;
                }
                
                const conversation = data.conversation;
                const otherUser = conversation.buyer.userId === currentUserId ? 
                    conversation.seller : conversation.buyer;
                
                const otherUserName = otherUser && otherUser.displayName ? otherUser.displayName : '알 수 없음';
                const messageHeaderName = document.getElementById('messageHeaderName');
                const conversationList = document.getElementById('conversationList');
                const messageArea = document.getElementById('messageArea');
                
                if (messageHeaderName) {
                    messageHeaderName.textContent = otherUserName;
                } else {
                    console.error('messageHeaderName 요소를 찾을 수 없습니다.');
                }
                if (conversationList) {
                    conversationList.classList.add('hidden');
                } else {
                    console.error('conversationList 요소를 찾을 수 없습니다.');
                }
                if (messageArea) {
                    messageArea.classList.remove('hidden');
                } else {
                    console.error('messageArea 요소를 찾을 수 없습니다.');
                }
                
                loadMessages(conversationId);
                startMessagePolling(conversationId);
            })
            .catch(error => {
                console.error('대화방 열기 실패:', error);
                alert('대화방을 불러올 수 없습니다: ' + error.message);
            });
        }

        // 메시지 로드
        function loadMessages(conversationId) {
            fetch('/api/chat/conversation/' + conversationId + '/messages', {
                credentials: 'include',
                headers: {
                    'Content-Type': 'application/json'
                }
            })
            .then(response => {
                if (!response.ok) {
                    return response.text().then(text => {
                        console.error('응답 상태:', response.status, '응답 내용:', text);
                        throw new Error('메시지를 불러올 수 없습니다.');
                    });
                }
                return response.json();
            })
            .then(data => {
                if (data.error) {
                    console.error(data.error);
                    return;
                }
                
                renderMessages(data.messages || []);
            })
            .catch(error => {
                console.error('메시지 로드 실패:', error);
            });
        }

        // 메시지 렌더링
        function renderMessages(messages) {
            const container = document.getElementById('messagesContainer');
            if (!container) {
                console.error('messagesContainer를 찾을 수 없습니다.');
                return;
            }
            
            if (!messages || messages.length === 0) {
                container.innerHTML = '<div class="p-4 text-center text-gray-500 text-sm">메시지가 없습니다</div>';
                return;
            }
            
            // JSP EL 표현식을 JavaScript 변수로 추출
            <c:set var="currentUserIdForMessages" value="${loginUser.userId}" />
            const currentUserId = ${currentUserIdForMessages != null ? currentUserIdForMessages : 'null'};
            
            // 메시지를 시간순으로 정렬 (혹시 서버에서 순서가 잘못된 경우 대비)
            const sortedMessages = messages.slice().sort((a, b) => {
                const timeA = a.createdAt ? new Date(a.createdAt).getTime() : 0;
                const timeB = b.createdAt ? new Date(b.createdAt).getTime() : 0;
                return timeA - timeB;
            });
            
            container.innerHTML = sortedMessages.map(msg => {
                if (!msg || !msg.sender) {
                    return '';
                }
                const isOwn = msg.sender.userId === currentUserId;
                const alignClass = isOwn ? 'justify-end' : 'justify-start';
                const bgClass = isOwn ? 'bg-blue-600 text-white' : 'bg-gray-100 text-gray-900';
                const content = (msg.content || '').replace(/</g, '&lt;').replace(/>/g, '&gt;'); // XSS 방지
                const timeDisplay = msg.createdAtDisplay || '';
                
                return '<div class="flex ' + alignClass + ' mb-2">' +
                    '<div class="max-w-[70%] ' + bgClass + ' rounded-lg px-3 py-2">' +
                    '<p class="text-sm">' + content + '</p>' +
                    '<p class="text-xs mt-1 opacity-70">' + timeDisplay + '</p>' +
                    '</div>' +
                    '</div>';
            }).join('');
            
            // 스크롤을 맨 아래로
            container.scrollTop = container.scrollHeight;
        }

        // 메시지 전송
        function sendMessage(event) {
            event.preventDefault();
            
            if (!currentConversationId) {
                return;
            }
            
            const input = document.getElementById('messageInput');
            const content = input.value.trim();
            
            if (!content) {
                return;
            }
            
            const formData = new URLSearchParams();
            formData.append('content', content);
            
            fetch('/api/chat/conversation/' + currentConversationId + '/message', {
                method: 'POST',
                credentials: 'include',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded'
                },
                body: formData
            })
            .then(response => {
                if (!response.ok) {
                    return response.json().then(data => {
                        throw new Error(data.error || '메시지 전송에 실패했습니다.');
                    });
                }
                return response.json();
            })
            .then(data => {
                if (data.error) {
                    console.error(data.error);
                    alert(data.error);
                    return;
                }
                
                // 입력 필드 초기화
                input.value = '';
                
                // 메시지 목록 다시 로드 (서버에서 최신 상태 확인)
                // optimistic update는 하지 않고 서버에서 최신 메시지를 가져옴
                // 폴링이 자동으로 최신 메시지를 가져오므로 여기서는 즉시 한 번만 로드
                setTimeout(() => {
                    loadMessages(currentConversationId);
                }, 100); // 약간의 지연을 두어 서버에 메시지가 저장될 시간을 줌
                
                loadConversations(); // 대화방 목록 업데이트
            })
            .catch(error => {
                console.error('메시지 전송 실패:', error);
            });
        }

        // 판매자에게 문의하기
        function openChatWithSeller(templateId, sellerId) {
            console.log('openChatWithSeller 호출:', 'templateId:', templateId, 'sellerId:', sellerId, 'types:', typeof templateId, typeof sellerId);
            
            // sellerId 유효성 검사
            if (sellerId == null || sellerId === undefined) {
                alert('판매자 정보를 찾을 수 없습니다.');
                console.error('Invalid sellerId (null/undefined):', sellerId);
                return;
            }
            
            // sellerId를 숫자로 변환
            const sellerIdNum = Number(sellerId);
            if (isNaN(sellerIdNum) || sellerIdNum <= 0) {
                alert('유효하지 않은 판매자 정보입니다.');
                console.error('Invalid sellerId (not a number or <= 0):', sellerId, '->', sellerIdNum);
                return;
            }
            
            // URL 생성 (명시적으로 문자열로 변환)
            let url = '/api/chat/conversation?sellerId=' + encodeURIComponent(sellerIdNum);
            if (templateId != null && templateId !== undefined && templateId !== 'null' && templateId !== 'undefined') {
                const templateIdNum = Number(templateId);
                if (!isNaN(templateIdNum) && templateIdNum > 0) {
                    url += '&templateId=' + encodeURIComponent(templateIdNum);
                }
            }
            
            console.log('대화방 생성 요청:', url); // 디버깅용
            console.log('sellerIdNum:', sellerIdNum, 'templateId:', templateId); // 추가 디버깅
            
            fetch(url, {
                method: 'GET',
                credentials: 'include',
                headers: {
                    'Content-Type': 'application/json'
                }
            })
            .then(response => {
                console.log('응답 상태:', response.status); // 디버깅용
                if (!response.ok) {
                    return response.json().then(data => {
                        console.error('에러 응답:', data); // 디버깅용
                        throw new Error(data.error || '대화방 생성에 실패했습니다.');
                    });
                }
                return response.json();
            })
            .then(data => {
                console.log('성공 응답:', data); // 디버깅용
                if (data.error) {
                    alert(data.error);
                    return;
                }
                
                // 채팅 위젯 열기
                const chatWindow = document.getElementById('chatWindow');
                if (chatWindow && chatWindow.classList.contains('hidden')) {
                    toggleChatWidget();
                }
                
                // 대화방 열기
                if (data.conversation && data.conversation.conversationId) {
                    openConversation(data.conversation.conversationId);
                }
            })
            .catch(error => {
                console.error('대화방 생성 실패:', error);
                alert(error.message || '대화방 생성에 실패했습니다.');
            });
        }

        // 대화방 목록 보기
        function showConversationList() {
            stopMessagePolling();
            currentConversationId = null;
            document.getElementById('messageArea').classList.add('hidden');
            document.getElementById('conversationList').classList.remove('hidden');
            loadConversations();
        }

        // 메시지 폴링 시작
        function startMessagePolling(conversationId) {
            stopMessagePolling();
            messagePollInterval = setInterval(() => {
                loadMessages(conversationId);
            }, 2000); // 2초마다 업데이트
        }

        // 메시지 폴링 중지
        function stopMessagePolling() {
            if (messagePollInterval) {
                clearInterval(messagePollInterval);
                messagePollInterval = null;
            }
        }

        // 미읽음 배지 업데이트
        function updateUnreadBadge(count) {
            const badge = document.getElementById('chatUnreadBadge');
            if (count > 0) {
                badge.textContent = count > 99 ? '99+' : count;
                badge.classList.remove('hidden');
            } else {
                badge.classList.add('hidden');
            }
        }

        // 페이지 로드 시 미읽음 수 확인
        document.addEventListener('DOMContentLoaded', () => {
            fetch('/api/chat/unread-count', {
                credentials: 'include'
            })
            .then(response => response.json())
            .then(data => {
                updateUnreadBadge(data.unreadCount || 0);
            })
            .catch(error => {
                console.error('미읽음 수 확인 실패:', error);
            });
            
            // 주기적으로 미읽음 수 업데이트
            setInterval(() => {
                fetch('/api/chat/unread-count', {
                    credentials: 'include'
                })
                .then(response => response.json())
                .then(data => {
                    updateUnreadBadge(data.unreadCount || 0);
                })
                .catch(error => {
                    console.error('미읽음 수 확인 실패:', error);
                });
            }, 10000); // 10초마다
        });
    </script>
</c:if>

<script>
    // Lucide Icons 초기화
    lucide.createIcons();
</script>

</body>
</html>



