<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<c:set var="pageTitle" value="관리자 대시보드" />
<jsp:include page="../layout/header.jsp" />

<div class="min-h-screen bg-background">
    <div class="container mx-auto px-4 py-6 max-w-7xl">
        <div class="mb-6">
            <h1 class="text-2xl font-bold mb-2">관리자 대시보드</h1>
            <p class="text-gray-600">시스템 전체 통계를 확인하세요.</p>
        </div>

        <!-- 통계 카드 -->
        <div class="grid grid-cols-1 md:grid-cols-4 gap-4 mb-6">
            <div class="bg-white rounded-lg border p-4 shadow-sm">
                <div class="text-sm text-gray-600 mb-1">전체 템플릿</div>
                <div class="text-2xl font-bold">${statistics.totalTemplates}</div>
            </div>
            <div class="bg-white rounded-lg border p-4 shadow-sm">
                <div class="text-sm text-gray-600 mb-1">전체 사용자</div>
                <div class="text-2xl font-bold">${statistics.totalUsers}</div>
            </div>
            <div class="bg-white rounded-lg border p-4 shadow-sm">
                <div class="text-sm text-gray-600 mb-1">대기 중인 신고</div>
                <div class="text-2xl font-bold">${statistics.pendingReports}</div>
            </div>
            <div class="bg-white rounded-lg border p-4 shadow-sm">
                <div class="text-sm text-gray-600 mb-1">오늘 등록된 템플릿</div>
                <div class="text-2xl font-bold">${statistics.todayTemplates}</div>
            </div>
        </div>

        <!-- 추가 통계 -->
        <div class="grid grid-cols-1 md:grid-cols-2 gap-4 mb-6">
            <div class="bg-white rounded-lg border p-4 shadow-sm">
                <div class="text-sm text-gray-600 mb-1">총 다운로드 수</div>
                <div class="text-2xl font-bold">
                    <fmt:formatNumber value="${statistics.totalDownloads}" pattern="#,###" />
                </div>
            </div>
            <div class="bg-white rounded-lg border p-4 shadow-sm">
                <div class="text-sm text-gray-600 mb-1">총 판매액</div>
                <div class="text-2xl font-bold">
                    <fmt:formatNumber value="${statistics.totalSales}" pattern="#,###" />원
                </div>
            </div>
        </div>

        <!-- 빠른 링크 -->
        <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
            <a href="/admin/reports" class="bg-white rounded-lg border p-6 shadow-sm hover:shadow-lg transition-shadow">
                <div class="flex items-center gap-4">
                    <div class="h-12 w-12 rounded-full bg-red-100 flex items-center justify-center">
                        <i data-lucide="flag" class="h-6 w-6 text-red-600"></i>
                    </div>
                    <div>
                        <h3 class="font-semibold">신고 관리</h3>
                        <p class="text-sm text-gray-600">사용자 신고 확인 및 처리</p>
                    </div>
                </div>
            </a>
            
            <a href="/admin/templates" class="bg-white rounded-lg border p-6 shadow-sm hover:shadow-lg transition-shadow">
                <div class="flex items-center gap-4">
                    <div class="h-12 w-12 rounded-full bg-blue-100 flex items-center justify-center">
                        <i data-lucide="file-code" class="h-6 w-6 text-blue-600"></i>
                    </div>
                    <div>
                        <h3 class="font-semibold">템플릿 관리</h3>
                        <p class="text-sm text-gray-600">전체 템플릿 조회 및 관리</p>
                    </div>
                </div>
            </a>
            
            <a href="/marketplace" class="bg-white rounded-lg border p-6 shadow-sm hover:shadow-lg transition-shadow">
                <div class="flex items-center gap-4">
                    <div class="h-12 w-12 rounded-full bg-green-100 flex items-center justify-center">
                        <i data-lucide="home" class="h-6 w-6 text-green-600"></i>
                    </div>
                    <div>
                        <h3 class="font-semibold">마켓플레이스</h3>
                        <p class="text-sm text-gray-600">마켓플레이스로 이동</p>
                    </div>
                </div>
            </a>
        </div>
    </div>
</div>

<script>
    lucide.createIcons();
</script>

<jsp:include page="../layout/footer.jsp" />

