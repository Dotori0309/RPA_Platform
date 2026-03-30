<div align="center">

# 🧩 BlockCoding - 블록 코딩 기반 자동화 플랫폼

**🚀 코딩 지식 없이도 쉽게 만드는 자동화 워크플로우**  
당신의 업무 자동화 파트너, **BlockCoding**

![Java](https://img.shields.io/badge/Java-17-007396?style=for-the-badge&logo=java&logoColor=white)
![Spring Boot](https://img.shields.io/badge/Spring_Boot-3.4-6DB33F?style=for-the-badge&logo=spring&logoColor=white)
![Next.js](https://img.shields.io/badge/Next.js-14-000000?style=for-the-badge&logo=next.js&logoColor=white)
![OpenAI](https://img.shields.io/badge/OpenAI-412991?style=for-the-badge&logo=openai&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white)

</div>

---

## 📑 목차

- [🎨 프로젝트 소개](#-프로젝트-소개)
- [✍️ 팀원 소개](#️-팀원-소개)
- [🚀 주요 기능](#-주요-기능)
- [🧰 기술 스택](#-기술-스택)
- [⚙️ 아키텍처](#️-아키텍처)
- [📦 데이터베이스 모델 (ERD)](#-데이터베이스-모델-erd)
- [🗂️ 프로젝트 구조](#️-프로젝트-구조)
- [🚀 주요 기능 미리보기](#-주요-기능-미리보기)

## 🎨 프로젝트 소개

<div align="center">

> **드래그 앤 드롭으로 쉽게 만드는 자동화 워크플로우**  
> 자연어 입력으로 AI가 블록을 자동 생성하고, 템플릿을 공유하며 자동화의 즐거움을 경험해보세요.

</div>

**BlockCoding**은 Spring Boot와 Next.js를 기반으로 구축된 블록 코딩 기반 자동화 플랫폼입니다. 사용자는 시각적 블록 인터페이스를 통해 코딩 지식 없이도 복잡한 자동화 워크플로우를 만들 수 있으며, AI를 활용한 자연어 기반 블록 생성과 템플릿 마켓플레이스를 통해 효율적인 자동화 솔루션을 제공받을 수 있습니다.

**📅 개발 기간**: 2025년 1월 ~ 현재

---

## ✍️ 팀원 소개

<div align="center">

| 이름 | 역할  |             GitHub              |
| :---: |:---:|:-------------------------------:|
| 정영진 | **Project Lead** | [https://github.com/moonpoison] |
| 김도연 | **AI Integration, Frontend & UI/UX** | [https://github.com/moonpoison] |
| 정승민 | **API & Database Design** | [https://github.com/moonpoison] |
| 김선우 | **Authentication & Platform Security** | [https://github.com/moonpoison] |

</div>

---

## 🚀 주요 기능

| 기능 | 설명 |
| :--- | :--- |
| **🧩 시각적 블록 코딩 에디터** | 드래그 앤 드롭 방식으로 블록을 연결하여 자동화 워크플로우를 직관적으로 설계할 수 있습니다. |
| **🤖 AI 기반 블록 자동 생성** | 자연어로 원하는 작업을 설명하면 OpenAI ChatGPT API가 분석하여 적절한 블록 구조를 자동으로 생성합니다. |
| **💻 Python 코드 생성** | 작성한 블록 워크플로우를 실제 실행 가능한 Python 코드로 자동 변환합니다. |
| **🏪 템플릿 마켓플레이스** | 사용자들이 만든 자동화 템플릿을 공유하고 판매할 수 있는 플랫폼입니다. |
| **🔐 사용자 인증 및 권한 관리** | Spring Security를 활용한 USER/ADMIN 권한 관리 시스템입니다. |
| **💬 커뮤니티 기능** | 템플릿에 댓글, 좋아요, 북마크를 통해 커뮤니티와 소통할 수 있습니다. |

---

## 🧰 기술 스택

### 🧩 Backend

![Spring Boot](https://img.shields.io/badge/Spring_Boot-6DB33F?style=for-the-badge&logo=spring&logoColor=white)
![Spring Security](https://img.shields.io/badge/Spring_Security-6DB33F?style=for-the-badge&logo=spring&logoColor=white)
![MyBatis](https://img.shields.io/badge/MyBatis-000000?style=for-the-badge&logo=mybatis&logoColor=white)

### 🧠 AI / ML

![OpenAI](https://img.shields.io/badge/OpenAI-412991?style=for-the-badge&logo=openai&logoColor=white)
![ChatGPT API](https://img.shields.io/badge/ChatGPT_API-412991?style=for-the-badge&logo=openai&logoColor=white)

### 🖥️ Frontend

![Next.js](https://img.shields.io/badge/Next.js-14-000000?style=for-the-badge&logo=next.js&logoColor=white)
![React](https://img.shields.io/badge/React-18-61DAFB?style=for-the-badge&logo=react&logoColor=black)
![TypeScript](https://img.shields.io/badge/TypeScript-3178C6?style=for-the-badge&logo=typescript&logoColor=white)
![Tailwind CSS](https://img.shields.io/badge/Tailwind_CSS-38B2AC?style=for-the-badge&logo=tailwind-css&logoColor=white)
![shadcn/ui](https://img.shields.io/badge/shadcn/ui-000000?style=for-the-badge)

### 🗄️ Database

![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white)

---

## 📦 데이터베이스 모델 (ERD)

| 테이블 | 설명 |
| :--- | :--- |
| **app_user** | 사용자 정보 및 권한(USER/ADMIN) |
| **templates** | 자동화 템플릿 메타데이터 |
| **template_files** | 템플릿 파일 정보 |
| **template_tags** | 템플릿 태그 |
| **template_likes** | 좋아요 기록 |
| **template_bookmarks** | 북마크 기록 |
| **template_comments** | 댓글 |
| **template_purchases** | 구매 기록 |
| **categories** | 카테고리 |

---

## 🗂️ 프로젝트 구조

```
BlockCoding/
├── build.gradle
├── code/                     # Next.js 프론트엔드 (블록 에디터)
│   ├── app/
│   ├── components/
│   ├── utils/
│   └── types/
└── src/main/java/edu/sm/blockcoding
    ├── BlockCodingApplication.java
    ├── config/
    ├── controller/
    ├── dto/
    ├── repository/
    ├── service/
    └── exception/
```

---

## 🚀 주요 기능 미리보기

| **✨ 블록 코딩 에디터** | **🤖 AI 블록 생성** |
|:---:|:---:|
| 드래그 앤 드롭으로 블록 추가/연결 | 자연어로 AI가 블록 자동 생성 |

| **🏪 템플릿 마켓플레이스** | **📦 템플릿 관리** |
|:---:|:---:|
| 카테고리별 검색, 좋아요, 북마크 | 템플릿 저장/불러오기/편집 |

---

## 🔒 보안 기능

- **XSS 방지**: 모든 사용자 입력에 대해 HTML 이스케이프 처리
- **파일 업로드 검증**: 확장자 화이트리스트, 파일 크기 제한, Path Traversal 방지
- **비밀번호 강도 검증**: 최소 8자, 대소문자/숫자/특수문자 중 3가지 이상 포함
- **세션 기반 인증**: Spring Security를 활용한 안전한 사용자 인증
