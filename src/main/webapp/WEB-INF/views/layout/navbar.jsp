<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<header class="sticky top-0 z-50 border-b bg-card/95 backdrop-blur">
    <div class="container mx-auto flex h-16 items-center justify-between px-4">
        <div class="flex items-center gap-6">
            <a href="/marketplace" class="flex items-center gap-2">
                <div class="flex h-9 w-9 items-center justify-center rounded-lg bg-blue-600 text-white font-bold">
                    BC
                </div>
                <span class="font-semibold text-xl">블록 커뮤니티</span>
            </a>
            <nav class="hidden md:flex gap-6">
                <a href="/marketplace" class="text-sm font-medium ${page == 'feed' ? 'text-blue-600' : 'text-gray-600 hover:text-gray-900'}">
                    피드
                </a>
                <a href="/marketplace/explore" class="text-sm font-medium text-gray-600 hover:text-gray-900">
                    탐색
                </a>
                <a href="/marketplace/topics" class="text-sm font-medium text-gray-600 hover:text-gray-900">
                    토픽
                </a>
            </nav>
        </div>
        <div class="flex items-center gap-3">
            <div class="relative hidden sm:block">
                <i data-lucide="search" class="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-gray-400"></i>
                <input 
                    type="text" 
                    placeholder="커뮤니티 검색..." 
                    class="w-64 pl-9 pr-3 py-2 border rounded-md text-sm focus:outline-none focus:ring-2 focus:ring-blue-500"
                />
            </div>
            <a href="/marketplace/new" class="inline-flex items-center justify-center rounded-md bg-blue-600 px-4 py-2 text-sm font-medium text-white hover:bg-blue-700">
                <i data-lucide="plus" class="h-4 w-4 mr-1"></i>
                새 글 작성
            </a>
            <div class="h-8 w-8 rounded-full bg-gradient-to-br from-blue-500 to-purple-500 cursor-pointer"></div>
        </div>
    </div>
</header>



