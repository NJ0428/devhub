import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ShortcutScreen extends StatefulWidget {
  const ShortcutScreen({super.key});

  @override
  State<ShortcutScreen> createState() => _ShortcutScreenState();
}

class _ShortcutScreenState extends State<ShortcutScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedApp = 'VS Code';
  String _selectedOS = 'Mac';
  List<Shortcut> _filteredShortcuts = [];

  final List<String> _apps = ['VS Code', 'IntelliJ', 'Vim', 'Chrome', 'Terminal', 'macOS', 'Windows'];
  final List<String> _osList = ['Mac', 'Windows'];

  final Map<String, Map<String, List<Shortcut>>> _shortcuts = {
    'VS Code': {
      'Mac': [
        // 기본
        Shortcut(action: '명령 팔레트', keys: '⌘ + Shift + P', category: '기본'),
        Shortcut(action: '빠른 열기', keys: '⌘ + P', category: '기본'),
        Shortcut(action: '설정 열기', keys: '⌘ + ,', category: '기본'),
        Shortcut(action: '키보드 단축키', keys: '⌘ + K, ⌘ + S', category: '기본'),
        Shortcut(action: '새 창', keys: '⌘ + Shift + N', category: '기본'),
        Shortcut(action: '창 닫기', keys: '⌘ + W', category: '기본'),
        Shortcut(action: '전체 저장', keys: '⌘ + Option + S', category: '기본'),

        // 편집
        Shortcut(action: '줄 복사', keys: '⌘ + C (선택 없이)', category: '편집'),
        Shortcut(action: '줄 삭제', keys: '⌘ + Shift + K', category: '편집'),
        Shortcut(action: '줄 위로 이동', keys: 'Option + ↑', category: '편집'),
        Shortcut(action: '줄 아래로 이동', keys: 'Option + ↓', category: '편집'),
        Shortcut(action: '줄 복제 (아래)', keys: 'Shift + Option + ↓', category: '편집'),
        Shortcut(action: '줄 복제 (위)', keys: 'Shift + Option + ↑', category: '편집'),
        Shortcut(action: '들여쓰기', keys: '⌘ + ]', category: '편집'),
        Shortcut(action: '내어쓰기', keys: '⌘ + [', category: '편집'),
        Shortcut(action: '주석 토글', keys: '⌘ + /', category: '편집'),
        Shortcut(action: '블록 주석', keys: 'Shift + Option + A', category: '편집'),
        Shortcut(action: '다중 커서 (위)', keys: '⌘ + Option + ↑', category: '편집'),
        Shortcut(action: '다중 커서 (아래)', keys: '⌘ + Option + ↓', category: '편집'),
        Shortcut(action: '동일 단어 선택', keys: '⌘ + D', category: '편집'),
        Shortcut(action: '모든 동일 단어 선택', keys: '⌘ + Shift + L', category: '편집'),
        Shortcut(action: '줄 선택', keys: '⌘ + L', category: '편집'),
        Shortcut(action: '괄호로 이동', keys: '⌘ + Shift + \\', category: '편집'),

        // 검색
        Shortcut(action: '찾기', keys: '⌘ + F', category: '검색'),
        Shortcut(action: '바꾸기', keys: '⌘ + Option + F', category: '검색'),
        Shortcut(action: '전체 검색', keys: '⌘ + Shift + F', category: '검색'),
        Shortcut(action: '전체 바꾸기', keys: '⌘ + Shift + H', category: '검색'),
        Shortcut(action: '다음 찾기', keys: '⌘ + G', category: '검색'),
        Shortcut(action: '이전 찾기', keys: '⌘ + Shift + G', category: '검색'),
        Shortcut(action: '심볼로 이동', keys: '⌘ + Shift + O', category: '검색'),
        Shortcut(action: '줄로 이동', keys: '⌘ + G', category: '검색'),

        // 네비게이션
        Shortcut(action: '정의로 이동', keys: 'F12', category: '네비게이션'),
        Shortcut(action: '정의 미리보기', keys: 'Option + F12', category: '네비게이션'),
        Shortcut(action: '타입 정의로 이동', keys: '⌘ + Click', category: '네비게이션'),
        Shortcut(action: '참조 찾기', keys: 'Shift + F12', category: '네비게이션'),
        Shortcut(action: '뒤로 가기', keys: '⌃ + -', category: '네비게이션'),
        Shortcut(action: '앞으로 가기', keys: '⌃ + Shift + -', category: '네비게이션'),
        Shortcut(action: '사이드바 토글', keys: '⌘ + B', category: '네비게이션'),
        Shortcut(action: '터미널 토글', keys: '⌃ + `', category: '네비게이션'),
        Shortcut(action: '탐색기', keys: '⌘ + Shift + E', category: '네비게이션'),
        Shortcut(action: '검색', keys: '⌘ + Shift + F', category: '네비게이션'),
        Shortcut(action: 'Git', keys: '⌃ + Shift + G', category: '네비게이션'),
        Shortcut(action: '디버그', keys: '⌘ + Shift + D', category: '네비게이션'),
        Shortcut(action: '확장', keys: '⌘ + Shift + X', category: '네비게이션'),

        // 디버깅
        Shortcut(action: '디버깅 시작', keys: 'F5', category: '디버깅'),
        Shortcut(action: '디버깅 중지', keys: 'Shift + F5', category: '디버깅'),
        Shortcut(action: '재시작', keys: '⌘ + Shift + F5', category: '디버깅'),
        Shortcut(action: '스텝 오버', keys: 'F10', category: '디버깅'),
        Shortcut(action: '스텝 인투', keys: 'F11', category: '디버깅'),
        Shortcut(action: '스텝 아웃', keys: 'Shift + F11', category: '디버깅'),
        Shortcut(action: '브레이크포인트 토글', keys: 'F9', category: '디버깅'),

        // 파일
        Shortcut(action: '새 파일', keys: '⌘ + N', category: '파일'),
        Shortcut(action: '파일 저장', keys: '⌘ + S', category: '파일'),
        Shortcut(action: '다른 이름으로 저장', keys: '⌘ + Shift + S', category: '파일'),
        Shortcut(action: '탭 닫기', keys: '⌘ + W', category: '파일'),
        Shortcut(action: '닫은 탭 다시 열기', keys: '⌘ + Shift + T', category: '파일'),
        Shortcut(action: '다음 탭', keys: '⌘ + Option + →', category: '파일'),
        Shortcut(action: '이전 탭', keys: '⌘ + Option + ←', category: '파일'),
      ],
      'Windows': [
        // 기본
        Shortcut(action: '명령 팔레트', keys: 'Ctrl + Shift + P', category: '기본'),
        Shortcut(action: '빠른 열기', keys: 'Ctrl + P', category: '기본'),
        Shortcut(action: '설정 열기', keys: 'Ctrl + ,', category: '기본'),
        Shortcut(action: '키보드 단축키', keys: 'Ctrl + K, Ctrl + S', category: '기본'),
        Shortcut(action: '새 창', keys: 'Ctrl + Shift + N', category: '기본'),

        // 편집
        Shortcut(action: '줄 삭제', keys: 'Ctrl + Shift + K', category: '편집'),
        Shortcut(action: '줄 위로 이동', keys: 'Alt + ↑', category: '편집'),
        Shortcut(action: '줄 아래로 이동', keys: 'Alt + ↓', category: '편집'),
        Shortcut(action: '줄 복제', keys: 'Shift + Alt + ↓', category: '편집'),
        Shortcut(action: '주석 토글', keys: 'Ctrl + /', category: '편집'),
        Shortcut(action: '다중 커서', keys: 'Ctrl + Alt + ↑/↓', category: '편집'),
        Shortcut(action: '동일 단어 선택', keys: 'Ctrl + D', category: '편집'),

        // 검색
        Shortcut(action: '찾기', keys: 'Ctrl + F', category: '검색'),
        Shortcut(action: '바꾸기', keys: 'Ctrl + H', category: '검색'),
        Shortcut(action: '전체 검색', keys: 'Ctrl + Shift + F', category: '검색'),

        // 네비게이션
        Shortcut(action: '정의로 이동', keys: 'F12', category: '네비게이션'),
        Shortcut(action: '사이드바 토글', keys: 'Ctrl + B', category: '네비게이션'),
        Shortcut(action: '터미널 토글', keys: 'Ctrl + `', category: '네비게이션'),
      ],
    },
    'IntelliJ': {
      'Mac': [
        Shortcut(action: '어디서나 검색', keys: 'Double Shift', category: '검색'),
        Shortcut(action: '액션 찾기', keys: '⌘ + Shift + A', category: '검색'),
        Shortcut(action: '파일 찾기', keys: '⌘ + Shift + O', category: '검색'),
        Shortcut(action: '클래스 찾기', keys: '⌘ + O', category: '검색'),
        Shortcut(action: '심볼 찾기', keys: '⌘ + Option + O', category: '검색'),
        Shortcut(action: '전체 검색', keys: '⌘ + Shift + F', category: '검색'),
        Shortcut(action: '전체 바꾸기', keys: '⌘ + Shift + R', category: '검색'),

        Shortcut(action: '코드 생성', keys: '⌘ + N', category: '편집'),
        Shortcut(action: '오버라이드', keys: '⌃ + O', category: '편집'),
        Shortcut(action: '구현', keys: '⌃ + I', category: '편집'),
        Shortcut(action: '자동 완성', keys: '⌃ + Space', category: '편집'),
        Shortcut(action: '스마트 완성', keys: '⌃ + Shift + Space', category: '편집'),
        Shortcut(action: '줄 복제', keys: '⌘ + D', category: '편집'),
        Shortcut(action: '줄 삭제', keys: '⌘ + Backspace', category: '편집'),
        Shortcut(action: '줄 이동 (위)', keys: 'Shift + Option + ↑', category: '편집'),
        Shortcut(action: '줄 이동 (아래)', keys: 'Shift + Option + ↓', category: '편집'),
        Shortcut(action: '코드 포맷', keys: '⌘ + Option + L', category: '편집'),
        Shortcut(action: '임포트 정리', keys: '⌃ + Option + O', category: '편집'),
        Shortcut(action: '주석 토글', keys: '⌘ + /', category: '편집'),
        Shortcut(action: '블록 주석', keys: '⌘ + Shift + /', category: '편집'),

        Shortcut(action: '정의로 이동', keys: '⌘ + B', category: '네비게이션'),
        Shortcut(action: '구현으로 이동', keys: '⌘ + Option + B', category: '네비게이션'),
        Shortcut(action: '타입 선언으로 이동', keys: '⌘ + Shift + B', category: '네비게이션'),
        Shortcut(action: '사용 찾기', keys: 'Option + F7', category: '네비게이션'),
        Shortcut(action: '파일 구조', keys: '⌘ + F12', category: '네비게이션'),
        Shortcut(action: '뒤로 가기', keys: '⌘ + [', category: '네비게이션'),
        Shortcut(action: '앞으로 가기', keys: '⌘ + ]', category: '네비게이션'),
        Shortcut(action: '최근 파일', keys: '⌘ + E', category: '네비게이션'),

        Shortcut(action: '리팩터 메뉴', keys: '⌃ + T', category: '리팩터'),
        Shortcut(action: '이름 변경', keys: 'Shift + F6', category: '리팩터'),
        Shortcut(action: '변수 추출', keys: '⌘ + Option + V', category: '리팩터'),
        Shortcut(action: '메서드 추출', keys: '⌘ + Option + M', category: '리팩터'),
        Shortcut(action: '인라인', keys: '⌘ + Option + N', category: '리팩터'),

        Shortcut(action: '실행', keys: '⌃ + R', category: '실행'),
        Shortcut(action: '디버그', keys: '⌃ + D', category: '실행'),
        Shortcut(action: '중지', keys: '⌘ + F2', category: '실행'),
        Shortcut(action: '스텝 오버', keys: 'F8', category: '실행'),
        Shortcut(action: '스텝 인투', keys: 'F7', category: '실행'),
        Shortcut(action: '브레이크포인트 토글', keys: '⌘ + F8', category: '실행'),
      ],
      'Windows': [
        Shortcut(action: '어디서나 검색', keys: 'Double Shift', category: '검색'),
        Shortcut(action: '액션 찾기', keys: 'Ctrl + Shift + A', category: '검색'),
        Shortcut(action: '파일 찾기', keys: 'Ctrl + Shift + N', category: '검색'),
        Shortcut(action: '클래스 찾기', keys: 'Ctrl + N', category: '검색'),
        Shortcut(action: '줄 복제', keys: 'Ctrl + D', category: '편집'),
        Shortcut(action: '줄 삭제', keys: 'Ctrl + Y', category: '편집'),
        Shortcut(action: '코드 포맷', keys: 'Ctrl + Alt + L', category: '편집'),
        Shortcut(action: '정의로 이동', keys: 'Ctrl + B', category: '네비게이션'),
        Shortcut(action: '이름 변경', keys: 'Shift + F6', category: '리팩터'),
      ],
    },
    'Vim': {
      'Mac': [
        // 모드
        Shortcut(action: '노멀 모드', keys: 'Esc', category: '모드'),
        Shortcut(action: '삽입 모드', keys: 'i', category: '모드'),
        Shortcut(action: '삽입 (줄 시작)', keys: 'I', category: '모드'),
        Shortcut(action: '추가 (뒤)', keys: 'a', category: '모드'),
        Shortcut(action: '추가 (줄 끝)', keys: 'A', category: '모드'),
        Shortcut(action: '새 줄 (아래)', keys: 'o', category: '모드'),
        Shortcut(action: '새 줄 (위)', keys: 'O', category: '모드'),
        Shortcut(action: '비주얼 모드', keys: 'v', category: '모드'),
        Shortcut(action: '비주얼 라인', keys: 'V', category: '모드'),
        Shortcut(action: '비주얼 블록', keys: 'Ctrl + v', category: '모드'),
        Shortcut(action: '명령 모드', keys: ':', category: '모드'),

        // 이동
        Shortcut(action: '왼쪽', keys: 'h', category: '이동'),
        Shortcut(action: '아래', keys: 'j', category: '이동'),
        Shortcut(action: '위', keys: 'k', category: '이동'),
        Shortcut(action: '오른쪽', keys: 'l', category: '이동'),
        Shortcut(action: '단어 앞으로', keys: 'w', category: '이동'),
        Shortcut(action: '단어 뒤로', keys: 'b', category: '이동'),
        Shortcut(action: '줄 시작', keys: '0', category: '이동'),
        Shortcut(action: '줄 끝', keys: '\$', category: '이동'),
        Shortcut(action: '첫 글자', keys: '^', category: '이동'),
        Shortcut(action: '파일 시작', keys: 'gg', category: '이동'),
        Shortcut(action: '파일 끝', keys: 'G', category: '이동'),
        Shortcut(action: 'N번째 줄로', keys: ':N 또는 NG', category: '이동'),
        Shortcut(action: '페이지 아래', keys: 'Ctrl + f', category: '이동'),
        Shortcut(action: '페이지 위', keys: 'Ctrl + b', category: '이동'),
        Shortcut(action: '화면 중앙', keys: 'zz', category: '이동'),

        // 편집
        Shortcut(action: '삭제 (글자)', keys: 'x', category: '편집'),
        Shortcut(action: '삭제 (줄)', keys: 'dd', category: '편집'),
        Shortcut(action: '삭제 (단어)', keys: 'dw', category: '편집'),
        Shortcut(action: '삭제 (줄 끝까지)', keys: 'D', category: '편집'),
        Shortcut(action: '복사 (줄)', keys: 'yy', category: '편집'),
        Shortcut(action: '복사 (단어)', keys: 'yw', category: '편집'),
        Shortcut(action: '붙여넣기', keys: 'p', category: '편집'),
        Shortcut(action: '붙여넣기 (위)', keys: 'P', category: '편집'),
        Shortcut(action: '실행 취소', keys: 'u', category: '편집'),
        Shortcut(action: '다시 실행', keys: 'Ctrl + r', category: '편집'),
        Shortcut(action: '수정 (글자)', keys: 'r', category: '편집'),
        Shortcut(action: '수정 (단어)', keys: 'cw', category: '편집'),
        Shortcut(action: '수정 (줄)', keys: 'cc', category: '편집'),
        Shortcut(action: '들여쓰기', keys: '>>', category: '편집'),
        Shortcut(action: '내어쓰기', keys: '<<', category: '편집'),
        Shortcut(action: '반복', keys: '.', category: '편집'),

        // 검색
        Shortcut(action: '검색', keys: '/', category: '검색'),
        Shortcut(action: '역방향 검색', keys: '?', category: '검색'),
        Shortcut(action: '다음 검색', keys: 'n', category: '검색'),
        Shortcut(action: '이전 검색', keys: 'N', category: '검색'),
        Shortcut(action: '현재 단어 검색', keys: '*', category: '검색'),
        Shortcut(action: '바꾸기', keys: ':%s/old/new/g', category: '검색'),

        // 파일
        Shortcut(action: '저장', keys: ':w', category: '파일'),
        Shortcut(action: '종료', keys: ':q', category: '파일'),
        Shortcut(action: '저장 후 종료', keys: ':wq 또는 ZZ', category: '파일'),
        Shortcut(action: '강제 종료', keys: ':q!', category: '파일'),
        Shortcut(action: '파일 열기', keys: ':e filename', category: '파일'),
        Shortcut(action: '새 탭', keys: ':tabnew', category: '파일'),
        Shortcut(action: '다음 탭', keys: 'gt', category: '파일'),
        Shortcut(action: '이전 탭', keys: 'gT', category: '파일'),
      ],
      'Windows': [], // Vim commands are the same
    },
    'Chrome': {
      'Mac': [
        Shortcut(action: '새 탭', keys: '⌘ + T', category: '탭'),
        Shortcut(action: '새 창', keys: '⌘ + N', category: '탭'),
        Shortcut(action: '시크릿 모드', keys: '⌘ + Shift + N', category: '탭'),
        Shortcut(action: '탭 닫기', keys: '⌘ + W', category: '탭'),
        Shortcut(action: '창 닫기', keys: '⌘ + Shift + W', category: '탭'),
        Shortcut(action: '닫은 탭 복원', keys: '⌘ + Shift + T', category: '탭'),
        Shortcut(action: '다음 탭', keys: '⌘ + Option + →', category: '탭'),
        Shortcut(action: '이전 탭', keys: '⌘ + Option + ←', category: '탭'),
        Shortcut(action: 'N번째 탭', keys: '⌘ + 1~8', category: '탭'),
        Shortcut(action: '마지막 탭', keys: '⌘ + 9', category: '탭'),

        Shortcut(action: '주소창 포커스', keys: '⌘ + L', category: '네비게이션'),
        Shortcut(action: '새로고침', keys: '⌘ + R', category: '네비게이션'),
        Shortcut(action: '강력 새로고침', keys: '⌘ + Shift + R', category: '네비게이션'),
        Shortcut(action: '뒤로', keys: '⌘ + [', category: '네비게이션'),
        Shortcut(action: '앞으로', keys: '⌘ + ]', category: '네비게이션'),
        Shortcut(action: '홈페이지', keys: '⌘ + Shift + H', category: '네비게이션'),
        Shortcut(action: '전체 화면', keys: '⌃ + ⌘ + F', category: '네비게이션'),

        Shortcut(action: '개발자 도구', keys: '⌘ + Option + I', category: '개발자'),
        Shortcut(action: '콘솔', keys: '⌘ + Option + J', category: '개발자'),
        Shortcut(action: '요소 검사', keys: '⌘ + Option + C', category: '개발자'),
        Shortcut(action: '소스 보기', keys: '⌘ + Option + U', category: '개발자'),

        Shortcut(action: '페이지 내 검색', keys: '⌘ + F', category: '검색'),
        Shortcut(action: '북마크 추가', keys: '⌘ + D', category: '기타'),
        Shortcut(action: '다운로드', keys: '⌘ + Shift + J', category: '기타'),
        Shortcut(action: '확대', keys: '⌘ + +', category: '기타'),
        Shortcut(action: '축소', keys: '⌘ + -', category: '기타'),
        Shortcut(action: '기본 크기', keys: '⌘ + 0', category: '기타'),
      ],
      'Windows': [
        Shortcut(action: '새 탭', keys: 'Ctrl + T', category: '탭'),
        Shortcut(action: '새 창', keys: 'Ctrl + N', category: '탭'),
        Shortcut(action: '시크릿 모드', keys: 'Ctrl + Shift + N', category: '탭'),
        Shortcut(action: '탭 닫기', keys: 'Ctrl + W', category: '탭'),
        Shortcut(action: '닫은 탭 복원', keys: 'Ctrl + Shift + T', category: '탭'),
        Shortcut(action: '개발자 도구', keys: 'F12', category: '개발자'),
        Shortcut(action: '새로고침', keys: 'F5 또는 Ctrl + R', category: '네비게이션'),
        Shortcut(action: '강력 새로고침', keys: 'Ctrl + Shift + R', category: '네비게이션'),
      ],
    },
    'Terminal': {
      'Mac': [
        Shortcut(action: '줄 시작으로', keys: 'Ctrl + A', category: '이동'),
        Shortcut(action: '줄 끝으로', keys: 'Ctrl + E', category: '이동'),
        Shortcut(action: '한 단어 앞으로', keys: 'Option + F', category: '이동'),
        Shortcut(action: '한 단어 뒤로', keys: 'Option + B', category: '이동'),

        Shortcut(action: '커서 앞 삭제', keys: 'Ctrl + U', category: '편집'),
        Shortcut(action: '커서 뒤 삭제', keys: 'Ctrl + K', category: '편집'),
        Shortcut(action: '단어 삭제', keys: 'Ctrl + W', category: '편집'),
        Shortcut(action: '글자 삭제', keys: 'Ctrl + D', category: '편집'),
        Shortcut(action: '붙여넣기', keys: 'Ctrl + Y', category: '편집'),
        Shortcut(action: '글자 교환', keys: 'Ctrl + T', category: '편집'),

        Shortcut(action: '화면 지우기', keys: 'Ctrl + L', category: '화면'),
        Shortcut(action: '명령 중단', keys: 'Ctrl + C', category: '실행'),
        Shortcut(action: '프로세스 종료', keys: 'Ctrl + D', category: '실행'),
        Shortcut(action: '백그라운드 전환', keys: 'Ctrl + Z', category: '실행'),

        Shortcut(action: '이전 명령어', keys: '↑', category: '히스토리'),
        Shortcut(action: '다음 명령어', keys: '↓', category: '히스토리'),
        Shortcut(action: '명령어 검색', keys: 'Ctrl + R', category: '히스토리'),
        Shortcut(action: '마지막 인자', keys: 'Option + .', category: '히스토리'),

        Shortcut(action: '새 탭', keys: '⌘ + T', category: '탭'),
        Shortcut(action: '탭 닫기', keys: '⌘ + W', category: '탭'),
        Shortcut(action: '다음 탭', keys: '⌘ + Shift + ]', category: '탭'),
        Shortcut(action: '이전 탭', keys: '⌘ + Shift + [', category: '탭'),
      ],
      'Windows': [
        Shortcut(action: '줄 시작으로', keys: 'Home', category: '이동'),
        Shortcut(action: '줄 끝으로', keys: 'End', category: '이동'),
        Shortcut(action: '명령 중단', keys: 'Ctrl + C', category: '실행'),
        Shortcut(action: '이전 명령어', keys: '↑', category: '히스토리'),
        Shortcut(action: '명령어 검색', keys: 'Ctrl + R', category: '히스토리'),
      ],
    },
    'macOS': {
      'Mac': [
        Shortcut(action: '스포트라이트', keys: '⌘ + Space', category: '시스템'),
        Shortcut(action: '강제 종료', keys: '⌘ + Option + Esc', category: '시스템'),
        Shortcut(action: '스크린샷 (전체)', keys: '⌘ + Shift + 3', category: '시스템'),
        Shortcut(action: '스크린샷 (영역)', keys: '⌘ + Shift + 4', category: '시스템'),
        Shortcut(action: '스크린샷 (창)', keys: '⌘ + Shift + 4, Space', category: '시스템'),
        Shortcut(action: '화면 잠금', keys: '⌃ + ⌘ + Q', category: '시스템'),
        Shortcut(action: '잠자기', keys: '⌘ + Option + 전원', category: '시스템'),

        Shortcut(action: '앱 전환', keys: '⌘ + Tab', category: '윈도우'),
        Shortcut(action: '앱 내 창 전환', keys: '⌘ + `', category: '윈도우'),
        Shortcut(action: '창 최소화', keys: '⌘ + M', category: '윈도우'),
        Shortcut(action: '창 숨기기', keys: '⌘ + H', category: '윈도우'),
        Shortcut(action: '다른 앱 숨기기', keys: '⌘ + Option + H', category: '윈도우'),
        Shortcut(action: '전체 화면', keys: '⌃ + ⌘ + F', category: '윈도우'),
        Shortcut(action: '미션 컨트롤', keys: '⌃ + ↑', category: '윈도우'),
        Shortcut(action: '앱 윈도우 보기', keys: '⌃ + ↓', category: '윈도우'),

        Shortcut(action: '복사', keys: '⌘ + C', category: '편집'),
        Shortcut(action: '붙여넣기', keys: '⌘ + V', category: '편집'),
        Shortcut(action: '잘라내기', keys: '⌘ + X', category: '편집'),
        Shortcut(action: '실행 취소', keys: '⌘ + Z', category: '편집'),
        Shortcut(action: '다시 실행', keys: '⌘ + Shift + Z', category: '편집'),
        Shortcut(action: '전체 선택', keys: '⌘ + A', category: '편집'),
        Shortcut(action: '찾기', keys: '⌘ + F', category: '편집'),

        Shortcut(action: '앱 종료', keys: '⌘ + Q', category: '앱'),
        Shortcut(action: '설정', keys: '⌘ + ,', category: '앱'),
        Shortcut(action: '새로 만들기', keys: '⌘ + N', category: '앱'),
        Shortcut(action: '열기', keys: '⌘ + O', category: '앱'),
        Shortcut(action: '저장', keys: '⌘ + S', category: '앱'),
        Shortcut(action: '인쇄', keys: '⌘ + P', category: '앱'),
      ],
      'Windows': [],
    },
    'Windows': {
      'Mac': [],
      'Windows': [
        Shortcut(action: '시작 메뉴', keys: 'Win', category: '시스템'),
        Shortcut(action: '검색', keys: 'Win + S', category: '시스템'),
        Shortcut(action: '설정', keys: 'Win + I', category: '시스템'),
        Shortcut(action: '실행', keys: 'Win + R', category: '시스템'),
        Shortcut(action: '작업 관리자', keys: 'Ctrl + Shift + Esc', category: '시스템'),
        Shortcut(action: '화면 잠금', keys: 'Win + L', category: '시스템'),
        Shortcut(action: '스크린샷', keys: 'Win + Shift + S', category: '시스템'),
        Shortcut(action: '스크린샷 (전체)', keys: 'PrtScn', category: '시스템'),

        Shortcut(action: '창 전환', keys: 'Alt + Tab', category: '윈도우'),
        Shortcut(action: '창 최소화', keys: 'Win + ↓', category: '윈도우'),
        Shortcut(action: '창 최대화', keys: 'Win + ↑', category: '윈도우'),
        Shortcut(action: '창 왼쪽 정렬', keys: 'Win + ←', category: '윈도우'),
        Shortcut(action: '창 오른쪽 정렬', keys: 'Win + →', category: '윈도우'),
        Shortcut(action: '바탕화면', keys: 'Win + D', category: '윈도우'),
        Shortcut(action: '가상 데스크톱', keys: 'Win + Tab', category: '윈도우'),
        Shortcut(action: '새 가상 데스크톱', keys: 'Win + Ctrl + D', category: '윈도우'),
        Shortcut(action: '파일 탐색기', keys: 'Win + E', category: '윈도우'),

        Shortcut(action: '복사', keys: 'Ctrl + C', category: '편집'),
        Shortcut(action: '붙여넣기', keys: 'Ctrl + V', category: '편집'),
        Shortcut(action: '잘라내기', keys: 'Ctrl + X', category: '편집'),
        Shortcut(action: '실행 취소', keys: 'Ctrl + Z', category: '편집'),
        Shortcut(action: '다시 실행', keys: 'Ctrl + Y', category: '편집'),
        Shortcut(action: '전체 선택', keys: 'Ctrl + A', category: '편집'),
        Shortcut(action: '찾기', keys: 'Ctrl + F', category: '편집'),
        Shortcut(action: '바꾸기', keys: 'Ctrl + H', category: '편집'),
      ],
    },
  };

  @override
  void initState() {
    super.initState();
    _updateFilteredShortcuts();
    _searchController.addListener(_updateFilteredShortcuts);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _updateFilteredShortcuts() {
    final query = _searchController.text.toLowerCase();
    final shortcuts = _shortcuts[_selectedApp]?[_selectedOS] ?? [];

    if (_selectedApp == 'Vim' && _selectedOS == 'Windows') {
      // Vim은 Windows에서도 Mac 단축키와 동일
      setState(() {
        _filteredShortcuts = _shortcuts['Vim']!['Mac']!.where((s) {
          if (query.isEmpty) return true;
          return s.action.toLowerCase().contains(query) ||
              s.keys.toLowerCase().contains(query) ||
              s.category.toLowerCase().contains(query);
        }).toList();
      });
      return;
    }

    setState(() {
      _filteredShortcuts = shortcuts.where((s) {
        if (query.isEmpty) return true;
        return s.action.toLowerCase().contains(query) ||
            s.keys.toLowerCase().contains(query) ||
            s.category.toLowerCase().contains(query);
      }).toList();
    });
  }

  Color _getAppColor(String app) {
    switch (app) {
      case 'VS Code':
        return Colors.blue;
      case 'IntelliJ':
        return Colors.orange;
      case 'Vim':
        return Colors.green;
      case 'Chrome':
        return Colors.yellow.shade700;
      case 'Terminal':
        return Colors.grey;
      case 'macOS':
        return Colors.blueGrey;
      case 'Windows':
        return Colors.lightBlue;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appColor = _getAppColor(_selectedApp);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: appColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.keyboard, color: appColor, size: 24),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '단축키 모음',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            '에디터/OS별 단축키를 빠르게 찾아보세요',
                            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // App Selection
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _apps.map((app) {
                      final isSelected = _selectedApp == app;
                      final color = _getAppColor(app);
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(app),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() {
                              _selectedApp = app;
                              if (app == 'macOS') _selectedOS = 'Mac';
                              if (app == 'Windows') _selectedOS = 'Windows';
                            });
                            _updateFilteredShortcuts();
                          },
                          selectedColor: color,
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                          ),
                          backgroundColor: AppColors.cardBackground,
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),

                // OS Selection (only for apps that have different shortcuts)
                if (_selectedApp != 'macOS' && _selectedApp != 'Windows')
                  Row(
                    children: [
                      const Text('OS: ', style: TextStyle(color: AppColors.textSecondary)),
                      ..._osList.map((os) {
                        final isSelected = _selectedOS == os;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(os),
                            selected: isSelected,
                            onSelected: (_) {
                              setState(() => _selectedOS = os);
                              _updateFilteredShortcuts();
                            },
                            selectedColor: appColor,
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : AppColors.textPrimary,
                              fontSize: 12,
                            ),
                            backgroundColor: AppColors.cardBackground,
                          ),
                        );
                      }),
                    ],
                  ),
                const SizedBox(height: 16),

                // Search
                TextField(
                  controller: _searchController,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: '단축키 또는 기능 검색...',
                    hintStyle: const TextStyle(color: AppColors.textSecondary),
                    prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                    filled: true,
                    fillColor: AppColors.cardBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Text(
                  '${_filteredShortcuts.length}개 단축키',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Shortcuts List
          Expanded(
            child: _filteredShortcuts.isEmpty
                ? Center(
                    child: Text(
                      '해당 OS의 단축키 정보가 없습니다',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    itemCount: _filteredShortcuts.length,
                    itemBuilder: (context, index) {
                      final shortcut = _filteredShortcuts[index];
                      return _buildShortcutCard(shortcut, appColor);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildShortcutCard(Shortcut shortcut, Color appColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shortcut.action,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    shortcut.category,
                    style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: appColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: appColor.withValues(alpha: 0.3)),
            ),
            child: Text(
              shortcut.keys,
              style: TextStyle(
                fontFamily: 'monospace',
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: appColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Shortcut {
  final String action;
  final String keys;
  final String category;

  Shortcut({
    required this.action,
    required this.keys,
    required this.category,
  });
}
