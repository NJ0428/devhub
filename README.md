# DevHub

개발자를 위한 올인원 도구 모음 앱입니다. 다양한 변환기, 생성기, 분석 도구를 한 곳에서 사용할 수 있습니다.

[![Flutter](https://img.shields.io/badge/Flutter-3.10+-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.0+-0175C2?logo=dart)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Web%20%7C%20macOS%20%7C%20Windows%20%7C%20Linux-lightgrey)]()

## Screenshots

<!-- 스크린샷 이미지 추가 -->

## Features

### 기본 도구
- **JSON 뷰어** - JSON 데이터 포맷팅 및 트리 뷰
- **YAML 뷰어** - YAML 데이터 파싱 및 시각화
- **Markdown 미리보기** - 실시간 마크다운 렌더링

### 변환 도구
| 도구 | 설명 |
|------|------|
| XML ↔ JSON 변환기 | XML과 JSON 간 상호 변환 |
| URL 인코딩/디코딩 | URL 문자열 인코딩 및 디코딩 |
| Base64 인코딩/디코딩 | Base64 변환 |
| Unix Timestamp 변환 | 타임스탬프 ↔ 날짜 변환 |
| CSV ↔ JSON 변환 | CSV와 JSON 간 변환 |
| HEX ↔ RGB 변환 | 색상 코드 변환 |
| YAML ↔ JSON 변환 | YAML과 JSON 간 변환 |
| cURL 변환기 | cURL 명령어를 코드로 변환 |
| 이미지 Base64 변환 | 이미지 파일 Base64 인코딩 |

### 분석 도구
- **HTTP 헤더 파서** - HTTP 헤더 분석
- **URL 파라미터 뷰어** - URL 쿼리 파라미터 파싱
- **HTML 태그 분석기** - HTML 구조 분석
- **정규식 테스터** - 정규 표현식 테스트
- **JWT 디코더** - JWT 토큰 디코딩 및 검증
- **Diff 비교기** - 텍스트 차이점 비교

### 데이터 도구
- **SQL 포맷터** - SQL 쿼리 정리 및 포맷팅
- **ERD 생성기** - 테이블 정의로 ERD 생성
- **JSON Schema 생성기** - JSON에서 스키마 자동 생성

### 설정 생성기
- **.gitignore 생성기** - 프로젝트별 gitignore 생성
- **Docker Compose 생성기** - docker-compose.yml 생성
- **환경변수 생성기** - .env 파일 생성
- **API 설계기** - REST API 엔드포인트 설계

### 유틸리티
| 도구 | 설명 |
|------|------|
| 변수 추천기 | 변수/함수 네이밍 추천 |
| 개발자 단가 | 개발자 단가 계산기 |
| UUID 생성기 | UUID v1, v4 생성 |
| 해시 생성기 | MD5, SHA-1, SHA-256 등 |
| Lorem Ipsum 생성기 | 더미 텍스트 생성 |
| 문자열 계산기 | 문자열 길이, 단어 수 계산 |
| QR 코드 생성기 | QR 코드 생성 |
| 공백/줄바꿈 정리기 | 텍스트 공백 정리 |
| 대소문자 변환기 | camelCase, snake_case 등 |
| 텍스트 반복 생성기 | 텍스트 반복 생성 |
| 줄 정렬/중복 제거 | 라인 정렬 및 중복 제거 |
| Cron 표현식 생성기 | Cron 스케줄 생성 |
| 색상 팔레트 생성기 | 색상 팔레트 생성 |
| Markdown 테이블 생성기 | 마크다운 표 생성 |
| ASCII 아트 생성기 | 텍스트 ASCII 아트 변환 |

### 보안 도구
- **비밀번호 강도 체커** - 비밀번호 강도 분석
- **비밀번호 생성기** - 안전한 비밀번호 생성

### AI 도구
- **AI API 테스터** - OpenAI, Claude 등 API 테스트
- **토큰 카운터** - LLM 토큰 수 계산
- **프롬프트 빌더** - AI 프롬프트 작성 도우미
- **AI 응답 비교기** - 여러 AI 응답 비교
- **Function Calling 생성기** - AI Function 스키마 생성
- **PRD 생성기** - 제품 요구사항 문서 생성
- **커밋 메시지 생성기** - Git 커밋 메시지 생성
- **README 생성기** - README.md 템플릿 생성
- **유저 스토리 생성기** - 애자일 유저 스토리 생성
- **에러 메시지 생성기** - 사용자 친화적 에러 메시지 생성

### 레퍼런스
- **리눅스 명령어** - 자주 사용하는 Linux 명령어 사전
- **Git 명령어** - Git 명령어 치트시트
- **HTTP 상태 코드** - HTTP 상태 코드 레퍼런스
- **개발 용어 사전** - 개발 관련 용어 설명
- **단축키 모음** - IDE/에디터 단축키
- **Java 레퍼런스** - Java 메서드 및 사용법
- **PHP 레퍼런스** - PHP 함수 및 사용법
- **Spring Boot 레퍼런스** - Spring Boot 어노테이션 가이드

## Tech Stack

- **Framework:** Flutter 3.10+
- **Language:** Dart 3.0+
- **State Management:** setState
- **Database:** SQLite (sqflite)
- **UI Components:** Material Design 3

### Dependencies

```yaml
dependencies:
  google_fonts: ^6.1.0      # 커스텀 폰트
  font_awesome_flutter: ^10.6.0  # 아이콘
  fl_chart: ^0.66.0         # 차트
  sqflite: ^2.3.0           # 로컬 데이터베이스
  xml: ^6.5.0               # XML 파싱
  yaml: ^3.1.2              # YAML 파싱
  flutter_markdown: ^0.6.18 # 마크다운 렌더링
  uuid: ^4.2.1              # UUID 생성
  crypto: ^3.0.3            # 해시 함수
  qr_flutter: ^4.1.0        # QR 코드 생성
  http: ^1.2.0              # HTTP 클라이언트
  file_picker: ^8.0.0       # 파일 선택
```

## Getting Started

### Prerequisites

- Flutter SDK 3.10 이상
- Dart SDK 3.0 이상

### Installation

```bash
# 저장소 클론
git clone https://github.com/yourusername/devhub.git

# 디렉토리 이동
cd devhub

# 의존성 설치
flutter pub get

# 앱 실행
flutter run
```

### Build

```bash
# Web 빌드
flutter build web

# macOS 빌드
flutter build macos

# Windows 빌드
flutter build windows

# Linux 빌드
flutter build linux
```

## Project Structure

```
lib/
├── main.dart                 # 앱 진입점
├── theme/
│   └── app_theme.dart        # 테마 설정
├── widgets/
│   ├── sidebar.dart          # 사이드바 네비게이션
│   ├── header.dart           # 헤더
│   └── ...                   # 공통 위젯
├── screens/
│   ├── dashboard_screen.dart # 메인 대시보드
│   ├── home_screen.dart      # 홈 화면
│   ├── json_viewer_screen.dart
│   ├── java_reference_screen.dart
│   ├── php_reference_screen.dart
│   ├── springboot_reference_screen.dart
│   └── ...                   # 각 기능별 화면
├── models/
│   └── ...                   # 데이터 모델
└── database/
    └── database_helper.dart  # SQLite 헬퍼
```

## Contributing

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Contact

- GitHub: [@yourusername](https://github.com/yourusername)
