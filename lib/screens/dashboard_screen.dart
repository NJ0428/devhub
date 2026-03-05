import 'package:flutter/material.dart';
import '../widgets/sidebar.dart';
import '../widgets/header.dart';
import '../theme/app_theme.dart';
import 'json_viewer_screen.dart';
import 'yaml_viewer_screen.dart';
import 'markdown_preview_screen.dart';
import 'xml_to_json_screen.dart';
import 'json_to_xml_screen.dart';
import 'url_encode_screen.dart';
import 'url_decode_screen.dart';
import 'base64_encode_screen.dart';
import 'base64_decode_screen.dart';
import 'timestamp_converter_screen.dart';
import 'csv_to_json_screen.dart';
import 'json_to_csv_screen.dart';
import 'hex_rgb_converter_screen.dart';
import 'http_header_parser_screen.dart';
import 'url_params_viewer_screen.dart';
import 'html_tag_analyzer_screen.dart';
import 'regex_tester_screen.dart';
import 'jwt_decoder_screen.dart';
import 'diff_viewer_screen.dart';
import 'variable_recommender_screen.dart';
import 'developer_rate_screen.dart';
import 'uuid_generator_screen.dart';
import 'hash_generator_screen.dart';
import 'lorem_ipsum_screen.dart';
import 'string_calculator_screen.dart';
import 'qr_generator_screen.dart';
import 'password_strength_screen.dart';
import 'password_generator_screen.dart';
import 'ai_api_tester_screen.dart';
import 'token_counter_screen.dart';
import 'prompt_builder_screen.dart';
import 'ai_response_comparator_screen.dart';
import 'function_calling_screen.dart';
import 'prd_generator_screen.dart';
import 'commit_message_screen.dart';
import 'readme_generator_screen.dart';
import 'user_story_screen.dart';
import 'error_message_screen.dart';
import 'image_base64_screen.dart';
import 'whitespace_cleaner_screen.dart';
import 'case_converter_screen.dart';
import 'text_repeat_screen.dart';
import 'line_sort_screen.dart';
import 'cron_generator_screen.dart';
import 'color_palette_screen.dart';
import 'yaml_json_converter_screen.dart';
import 'curl_converter_screen.dart';
import 'linux_command_screen.dart';
import 'git_command_screen.dart';
import 'http_status_screen.dart';
import 'dev_dictionary_screen.dart';
import 'shortcut_screen.dart';
import 'home_screen.dart';
import 'sql_formatter_screen.dart';
import 'erd_generator_screen.dart';
import 'json_schema_screen.dart';
import 'gitignore_generator_screen.dart';
import 'docker_compose_screen.dart';
import 'env_generator_screen.dart';
import 'api_designer_screen.dart';
import 'markdown_table_screen.dart';
import 'ascii_art_screen.dart';
import 'java_reference_screen.dart';
import 'php_reference_screen.dart';
import 'springboot_reference_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isSidebarCollapsed = false;
  int _selectedIndex = -1;
  int _selectedSubIndex = -1;
  String _selectedToolName = '홈';
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _goHome() {
    setState(() {
      _selectedIndex = -1;
      _selectedSubIndex = -1;
      _selectedToolName = '홈';
    });
  }

  void _onSubItemSelected(int parentIndex, int subIndex, String toolName) {
    setState(() {
      _selectedIndex = parentIndex;
      _selectedSubIndex = subIndex;
      _selectedToolName = toolName;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1024;

    return Scaffold(
      key: _scaffoldKey,
      drawer: isDesktop
          ? null
          : Drawer(
              child: Sidebar(
                isCollapsed: false,
                onToggle: () => Navigator.pop(context),
                selectedIndex: _selectedIndex,
                selectedSubIndex: _selectedSubIndex,
                onSubItemSelected: (parentIndex, subIndex, toolName) {
                  _onSubItemSelected(parentIndex, subIndex, toolName);
                  Navigator.pop(context);
                },
                onHomeTap: () {
                  _goHome();
                  Navigator.pop(context);
                },
              ),
            ),
      body: Row(
        children: [
          // Sidebar (desktop only)
          if (isDesktop)
            Sidebar(
              isCollapsed: _isSidebarCollapsed,
              onToggle: () => setState(() => _isSidebarCollapsed = !_isSidebarCollapsed),
              selectedIndex: _selectedIndex,
              selectedSubIndex: _selectedSubIndex,
              onSubItemSelected: _onSubItemSelected,
              onHomeTap: _goHome,
            ),
          // Main content
          Expanded(
            child: Column(
              children: [
                // 모바일에서 상태바 영역 확보
                if (!isDesktop)
                  Container(
                    height: MediaQuery.of(context).padding.top,
                    color: AppColors.cardBackground,
                  ),
                AppHeader(
                  onMenuTap: isDesktop
                      ? null
                      : () => _scaffoldKey.currentState?.openDrawer(),
                ),
                Expanded(
                  child: _buildContent(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    // 선택된 도구에 따라 화면 전환
    switch (_selectedToolName) {
      case '홈':
        return HomeScreen(onToolSelected: _onSubItemSelected);

      // 기본도구
      case 'JSON 뷰어':
        return const JsonViewerScreen();
      case 'YAML 뷰어':
        return const YamlViewerScreen();
      case 'Markdown 미리보기':
        return const MarkdownPreviewScreen();

      // 변환도구
      case 'XML → JSON 변환기':
        return const XmlToJsonScreen();
      case 'JSON → XML 변환기':
        return const JsonToXmlScreen();
      case 'URL 인코딩':
        return const UrlEncodeScreen();
      case 'URL 디코딩':
        return const UrlDecodeScreen();
      case 'Base64 인코딩':
        return const Base64EncodeScreen();
      case 'Base64 디코딩':
        return const Base64DecodeScreen();
      case 'Unix Timestamp 변환':
        return const TimestampConverterScreen();
      case 'CSV → JSON 변환':
        return const CsvToJsonScreen();
      case 'JSON → CSV 변환':
        return const JsonToCsvScreen();
      case 'HEX ↔ RGB 변환':
        return const HexRgbConverterScreen();
      case 'YAML ↔ JSON 변환':
        return const YamlJsonConverterScreen();
      case 'cURL 변환기':
        return const CurlConverterScreen();
      case '이미지 Base64 변환':
        return const ImageBase64Screen();

      // 분석도구
      case 'HTTP 헤더 파서':
        return const HttpHeaderParserScreen();
      case 'URL 파라미터 뷰어':
        return const UrlParamsViewerScreen();
      case 'HTML 태그 분석기':
        return const HtmlTagAnalyzerScreen();
      case '정규식 테스터':
        return const RegexTesterScreen();
      case 'JWT 디코더':
        return const JwtDecoderScreen();
      case 'Diff 비교기':
        return const DiffViewerScreen();

      // 유틸리티
      case '변수 추천기':
        return const VariableRecommenderScreen();
      case '개발자 단가':
        return const DeveloperRateScreen();
      case 'UUID 생성기':
        return const UuidGeneratorScreen();
      case '해시 생성기':
        return const HashGeneratorScreen();
      case 'Lorem Ipsum 생성기':
        return const LoremIpsumScreen();
      case '문자열 계산기':
        return const StringCalculatorScreen();
      case 'QR 코드 생성기':
        return const QrGeneratorScreen();
      case '공백/줄바꿈 정리기':
        return const WhitespaceCleanerScreen();
      case '대소문자 변환기':
        return const CaseConverterScreen();
      case '텍스트 반복 생성기':
        return const TextRepeatScreen();
      case '줄 정렬/중복 제거':
        return const LineSortScreen();
      case 'Cron 표현식 생성기':
        return const CronGeneratorScreen();
      case '색상 팔레트 생성기':
        return const ColorPaletteScreen();
      case 'Markdown 테이블 생성기':
        return const MarkdownTableScreen();
      case 'ASCII 아트 생성기':
        return const AsciiArtScreen();

      // 보안도구
      case '비밀번호 강도 체커':
        return const PasswordStrengthScreen();
      case '비밀번호 생성기':
        return const PasswordGeneratorScreen();

      // AI 도구
      case 'AI API 테스터':
        return const AiApiTesterScreen();
      case '토큰 카운터':
        return const TokenCounterScreen();
      case '프롬프트 빌더':
        return const PromptBuilderScreen();
      case 'AI 응답 비교기':
        return const AiResponseComparatorScreen();
      case 'Function Calling 생성기':
        return const FunctionCallingScreen();
      case 'PRD 생성기':
        return const PrdGeneratorScreen();
      case '커밋 메시지 생성기':
        return const CommitMessageScreen();
      case 'README 생성기':
        return const ReadmeGeneratorScreen();
      case '유저 스토리 생성기':
        return const UserStoryScreen();
      case '에러 메시지 생성기':
        return const ErrorMessageScreen();

      // 데이터 도구
      case 'SQL 포맷터':
        return const SqlFormatterScreen();
      case 'ERD 생성기':
        return const ErdGeneratorScreen();
      case 'JSON Schema 생성기':
        return const JsonSchemaScreen();

      // 설정 생성기
      case '.gitignore 생성기':
        return const GitignoreGeneratorScreen();
      case 'Docker Compose 생성기':
        return const DockerComposeScreen();
      case '환경변수 생성기':
        return const EnvGeneratorScreen();
      case 'API 설계기':
        return const ApiDesignerScreen();

      // 레퍼런스
      case '리눅스 명령어':
        return const LinuxCommandScreen();
      case 'Git 명령어':
        return const GitCommandScreen();
      case 'HTTP 상태 코드':
        return const HttpStatusScreen();
      case '개발 용어 사전':
        return const DevDictionaryScreen();
      case '단축키 모음':
        return const ShortcutScreen();
      case 'Java 레퍼런스':
        return const JavaReferenceScreen();
      case 'PHP 레퍼런스':
        return const PhpReferenceScreen();
      case 'Spring Boot 레퍼런스':
        return const SpringBootReferenceScreen();

      default:
        return HomeScreen(onToolSelected: _onSubItemSelected);
    }
  }

  Widget _buildComingSoon(String toolName) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.construction,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            toolName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '준비 중입니다',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

}
