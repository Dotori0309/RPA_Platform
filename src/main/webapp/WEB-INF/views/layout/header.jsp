<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${pageTitle != null ? pageTitle : '블록 커뮤니티'} - BlockCoding</title>

    <!-- Tailwind CSS CDN -->
    <script src="https://cdn.tailwindcss.com"></script>

    <!-- Lucide Icons -->
    <script src="https://unpkg.com/lucide@latest"></script>

    <style>
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
        }
        .bg-background { background-color: #f9fafb; }
        .bg-card { background-color: white; }
        .text-primary { color: #3b82f6; }
        .text-muted-foreground { color: #6b7280; }
        .border { border-color: #e5e7eb; }
        .hover\:shadow-lg:hover { box-shadow: 0 10px 15px -3px rgb(0 0 0 / 0.1); }
    </style>
</head>
<body class="bg-background">

<header class="bg-white border-b">
    <nav class="container mx-auto px-4 py-3 flex justify-between items-center">
        <a href="${pageContext.request.contextPath}/" class="text-xl font-bold">🧱 BlockCoding</a>
        <div class="flex items-center gap-4">
            <c:choose>
                <c:when test="${not empty sessionScope.loginUser}">
                    <span class="font-semibold">${sessionScope.loginUser.displayName} 님</span>
                    <a href="${pageContext.request.contextPath}/logout" class="text-sm text-gray-600 hover:text-gray-900">로그아웃</a>
                </c:when>
                <c:otherwise>
                    <a href="${pageContext.request.contextPath}/login" class="text-sm font-medium text-blue-600 hover:text-blue-500">로그인</a>
                    <a href="${pageContext.request.contextPath}/signup" class="text-sm font-medium bg-blue-600 text-white px-3 py-2 rounded-md hover:bg-blue-500">회원가입</a>
                </c:otherwise>
            </c:choose>
        </div>
    </nav>
</header>



