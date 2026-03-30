<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<c:set var="pageTitle" value="신고 관리" />
<jsp:include page="../layout/header.jsp" />

<div class="min-h-screen bg-background">
    <div class="container mx-auto px-4 py-6 max-w-7xl">
        <div class="mb-6">
            <h1 class="text-2xl font-bold mb-2">신고 관리</h1>
            <p class="text-gray-600">사용자 신고를 확인하고 처리하세요.</p>
        </div>

        <!-- 필터 -->
        <div class="bg-white rounded-lg border p-4 shadow-sm mb-6">
            <div class="flex items-center gap-4">
                <label class="text-sm font-medium">상태:</label>
                <select id="statusFilter" class="px-3 py-1 border rounded-md text-sm" onchange="filterReports()">
                    <option value="">전체</option>
                    <option value="대기" ${currentStatus == '대기' ? 'selected' : ''}>대기</option>
                    <option value="처리중" ${currentStatus == '처리중' ? 'selected' : ''}>처리중</option>
                    <option value="완료" ${currentStatus == '완료' ? 'selected' : ''}>완료</option>
                    <option value="기각" ${currentStatus == '기각' ? 'selected' : ''}>기각</option>
                </select>
            </div>
        </div>

        <!-- 신고 목록 -->
        <div class="space-y-4">
            <c:choose>
                <c:when test="${reports != null && reports.size() > 0}">
                    <c:forEach items="${reports}" var="report">
                        <div class="bg-white rounded-lg border p-6 shadow-sm">
                            <div class="flex items-start justify-between mb-4">
                                <div class="flex-1">
                                    <div class="flex items-center gap-2 mb-2">
                                        <span class="inline-flex items-center px-2 py-1 rounded text-xs 
                                            ${report.status == '대기' ? 'bg-yellow-100 text-yellow-700' : ''}
                                            ${report.status == '처리중' ? 'bg-blue-100 text-blue-700' : ''}
                                            ${report.status == '완료' ? 'bg-green-100 text-green-700' : ''}
                                            ${report.status == '기각' ? 'bg-gray-100 text-gray-700' : 'bg-gray-100 text-gray-700'}">
                                            ${report.status}
                                        </span>
                                        <span class="text-sm text-gray-600">${report.reportType} #${report.targetId}</span>
                                    </div>
                                    <h3 class="font-semibold mb-1">신고 사유: ${report.reason}</h3>
                                    <p class="text-sm text-gray-600 mb-2">${report.description}</p>
                                    <div class="text-xs text-gray-500">
                                        신고자: ${report.reporter != null ? report.reporter.displayName : '알 수 없음'} · 
                                        <fmt:formatDate value="${report.createdAt}" pattern="yyyy-MM-dd HH:mm" />
                                    </div>
                                </div>
                                <c:if test="${report.status == '대기' || report.status == '처리중'}">
                                    <div class="flex gap-2">
                                        <button onclick="processReport(${report.reportId}, '완료')" 
                                                class="px-3 py-1 bg-green-600 text-white rounded text-sm hover:bg-green-700">
                                            승인
                                        </button>
                                        <button onclick="processReport(${report.reportId}, '기각')" 
                                                class="px-3 py-1 bg-gray-600 text-white rounded text-sm hover:bg-gray-700">
                                            기각
                                        </button>
                                    </div>
                                </c:if>
                            </div>
                            <c:if test="${report.adminComment != null}">
                                <div class="mt-3 pt-3 border-t">
                                    <p class="text-sm text-gray-600">
                                        <strong>처리 코멘트:</strong> ${report.adminComment}
                                    </p>
                                    <p class="text-xs text-gray-500 mt-1">
                                        처리자: ${report.admin != null ? report.admin.displayName : '알 수 없음'} · 
                                        <fmt:formatDate value="${report.processedAt}" pattern="yyyy-MM-dd HH:mm" />
                                    </p>
                                </div>
                            </c:if>
                        </div>
                    </c:forEach>
                </c:when>
                <c:otherwise>
                    <div class="bg-white rounded-lg border p-12 text-center">
                        <i data-lucide="file-x" class="h-16 w-16 text-gray-400 mx-auto mb-4"></i>
                        <h3 class="text-lg font-semibold mb-2">신고 내역이 없습니다</h3>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>

<script>
    function filterReports() {
        const status = document.getElementById('statusFilter').value;
        const params = new URLSearchParams();
        if (status) params.append('status', status);
        window.location.href = '/admin/reports?' + params.toString();
    }

    function processReport(reportId, status) {
        const comment = prompt('처리 코멘트를 입력하세요 (선택사항):');
        const form = document.createElement('form');
        form.method = 'POST';
        form.action = '/admin/reports/' + reportId + '/process';
        
        const statusInput = document.createElement('input');
        statusInput.type = 'hidden';
        statusInput.name = 'status';
        statusInput.value = status;
        form.appendChild(statusInput);
        
        if (comment) {
            const commentInput = document.createElement('input');
            commentInput.type = 'hidden';
            commentInput.name = 'adminComment';
            commentInput.value = comment;
            form.appendChild(commentInput);
        }
        
        document.body.appendChild(form);
        form.submit();
    }

    lucide.createIcons();
</script>

<jsp:include page="../layout/footer.jsp" />

