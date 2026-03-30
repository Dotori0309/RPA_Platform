<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="pageTitle" value="회원가입" />
<jsp:include page="../layout/header.jsp" />

<div class="min-h-screen bg-gray-50 flex items-center justify-center py-10">
  <div class="w-full max-w-md bg-white rounded-2xl shadow-lg border px-8 py-8">
    <h1 class="text-2xl font-semibold text-center mb-6">회원가입</h1>

    <!-- 에러 메시지 -->
    <c:if test="${not empty signupError}">
      <div class="mb-4 p-3 bg-red-50 border border-red-200 rounded-lg text-sm text-red-600 text-center">
          <c:out value="${signupError}" />
      </div>
    </c:if>

    <form method="post" action="/signup" class="space-y-4">
      <!-- 이메일 -->
      <div>
        <label class="block text-sm mb-1">이메일</label>
        <input
                type="email"
                name="email"
                value="${prevEmail != null ? prevEmail : ''}"
                class="w-full rounded-lg border px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-emerald-500"
                required
        />
      </div>

      <!-- 표시 이름 -->
      <div>
        <label class="block text-sm mb-1">표시 이름</label>
        <input
                type="text"
                name="displayName"
                value="${prevDisplayName != null ? prevDisplayName : ''}"
                class="w-full rounded-lg border px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-emerald-500"
                required
        />
      </div>

      <!-- 비밀번호 -->
      <div>
        <label class="block text-sm mb-1">비밀번호</label>
        <input
                type="password"
                name="password"
                class="w-full rounded-lg border px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-emerald-500"
                required
        />
      </div>

      <!-- 비밀번호 확인 -->
      <div>
        <label class="block text-sm mb-1">비밀번호 확인</label>
        <input
                type="password"
                name="passwordConfirm"
                class="w-full rounded-lg border px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-emerald-500"
                required
        />
      </div>

      <button
              type="submit"
              class="w-full mt-2 rounded-lg bg-emerald-500 py-2.5 text-sm font-semibold text-white hover:bg-emerald-600"
      >
        회원가입
      </button>
    </form>

    <div class="mt-4 text-center text-xs text-gray-500">
      이미 계정이 있으신가요?
      <a href="/marketplace" class="text-emerald-500 hover:underline">로그인 하러 가기</a>
    </div>
  </div>
</div>

<jsp:include page="../layout/footer.jsp" />
