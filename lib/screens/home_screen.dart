import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class _ToolInfo {
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final int parentIndex;
  final int subIndex;

  const _ToolInfo({
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.parentIndex,
    required this.subIndex,
  });
}

class _CategoryInfo {
  final String title;
  final IconData icon;
  final Color color;
  final List<_ToolInfo> tools;

  const _CategoryInfo({
    required this.title,
    required this.icon,
    required this.color,
    required this.tools,
  });
}

class HomeScreen extends StatefulWidget {
  final Function(int, int, String) onToolSelected;

  const HomeScreen({super.key, required this.onToolSelected});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseHelper _db = DatabaseHelper();
  List<Map<String, dynamic>> _recentHistory = [];

  final List<_CategoryInfo> _categories = [
    _CategoryInfo(
      title: '기본도구',
      icon: FontAwesomeIcons.toolbox,
      color: AppColors.primary,
      tools: [
        _ToolInfo(
          name: 'JSON 뷰어',
          description: 'JSON 데이터를 파싱하고 트리 구조로 시각화',
          icon: FontAwesomeIcons.code,
          color: AppColors.primary,
          parentIndex: 0,
          subIndex: 0,
        ),
        _ToolInfo(
          name: 'YAML 뷰어',
          description: 'YAML 데이터를 파싱하고 구조화하여 표시',
          icon: FontAwesomeIcons.fileLines,
          color: AppColors.primary,
          parentIndex: 0,
          subIndex: 1,
        ),
        _ToolInfo(
          name: 'Markdown 미리보기',
          description: 'Markdown 문서를 실시간으로 렌더링하여 미리보기',
          icon: FontAwesomeIcons.markdown,
          color: AppColors.primary,
          parentIndex: 0,
          subIndex: 2,
        ),
      ],
    ),
    _CategoryInfo(
      title: '변환도구',
      icon: FontAwesomeIcons.arrowsRotate,
      color: AppColors.success,
      tools: [
        _ToolInfo(
          name: 'XML → JSON 변환기',
          description: 'XML 문서를 JSON 형식으로 변환',
          icon: FontAwesomeIcons.fileCode,
          color: AppColors.success,
          parentIndex: 1,
          subIndex: 0,
        ),
        _ToolInfo(
          name: 'JSON → XML 변환기',
          description: 'JSON 데이터를 XML 문서로 변환',
          icon: FontAwesomeIcons.fileExport,
          color: AppColors.success,
          parentIndex: 1,
          subIndex: 1,
        ),
        _ToolInfo(
          name: 'URL 인코딩',
          description: '문자열을 URL 인코딩 형식으로 변환',
          icon: FontAwesomeIcons.lock,
          color: AppColors.success,
          parentIndex: 1,
          subIndex: 2,
        ),
        _ToolInfo(
          name: 'URL 디코딩',
          description: 'URL 인코딩된 문자열을 원래 형태로 복원',
          icon: FontAwesomeIcons.lockOpen,
          color: AppColors.success,
          parentIndex: 1,
          subIndex: 3,
        ),
        _ToolInfo(
          name: 'Base64 인코딩',
          description: '텍스트를 Base64 형식으로 인코딩',
          icon: FontAwesomeIcons.fileArrowUp,
          color: AppColors.success,
          parentIndex: 1,
          subIndex: 4,
        ),
        _ToolInfo(
          name: 'Base64 디코딩',
          description: 'Base64 문자열을 원본 텍스트로 디코딩',
          icon: FontAwesomeIcons.fileArrowDown,
          color: AppColors.success,
          parentIndex: 1,
          subIndex: 5,
        ),
        _ToolInfo(
          name: 'Unix Timestamp 변환',
          description: 'Unix 타임스탬프와 날짜/시간 간 상호 변환',
          icon: FontAwesomeIcons.clock,
          color: AppColors.success,
          parentIndex: 1,
          subIndex: 6,
        ),
        _ToolInfo(
          name: 'CSV → JSON 변환',
          description: 'CSV 데이터를 JSON 배열로 변환',
          icon: FontAwesomeIcons.fileCirclePlus,
          color: AppColors.success,
          parentIndex: 1,
          subIndex: 7,
        ),
        _ToolInfo(
          name: 'JSON → CSV 변환',
          description: 'JSON 배열을 CSV 형식으로 변환',
          icon: FontAwesomeIcons.fileCsv,
          color: AppColors.success,
          parentIndex: 1,
          subIndex: 8,
        ),
        _ToolInfo(
          name: 'HEX ↔ RGB 변환',
          description: 'HEX 색상코드와 RGB 값 간 상호 변환',
          icon: FontAwesomeIcons.palette,
          color: AppColors.success,
          parentIndex: 1,
          subIndex: 9,
        ),
        _ToolInfo(
          name: 'YAML ↔ JSON 변환',
          description: 'YAML과 JSON 포맷 간 상호 변환',
          icon: FontAwesomeIcons.fileCode,
          color: AppColors.success,
          parentIndex: 1,
          subIndex: 10,
        ),
        _ToolInfo(
          name: 'cURL 변환기',
          description: 'cURL 명령어를 다양한 프로그래밍 언어 코드로 변환',
          icon: FontAwesomeIcons.terminal,
          color: AppColors.success,
          parentIndex: 1,
          subIndex: 11,
        ),
      ],
    ),
    _CategoryInfo(
      title: '분석도구',
      icon: FontAwesomeIcons.chartLine,
      color: AppColors.info,
      tools: [
        _ToolInfo(
          name: 'HTTP 헤더 파서',
          description: 'HTTP 헤더를 파싱하여 키-값 쌍으로 분석',
          icon: FontAwesomeIcons.globe,
          color: AppColors.info,
          parentIndex: 2,
          subIndex: 0,
        ),
        _ToolInfo(
          name: 'URL 파라미터 뷰어',
          description: 'URL에서 쿼리 파라미터를 추출하고 분석',
          icon: FontAwesomeIcons.link,
          color: AppColors.info,
          parentIndex: 2,
          subIndex: 1,
        ),
        _ToolInfo(
          name: 'HTML 태그 분석기',
          description: 'HTML 문서의 태그 구조와 속성을 분석',
          icon: FontAwesomeIcons.html5,
          color: AppColors.info,
          parentIndex: 2,
          subIndex: 2,
        ),
        _ToolInfo(
          name: '정규식 테스터',
          description: '정규표현식 패턴을 테스트하고 매칭 결과 확인',
          icon: FontAwesomeIcons.magnifyingGlass,
          color: AppColors.info,
          parentIndex: 2,
          subIndex: 3,
        ),
        _ToolInfo(
          name: 'JWT 디코더',
          description: 'JWT 토큰을 디코딩하여 페이로드 분석',
          icon: FontAwesomeIcons.key,
          color: AppColors.info,
          parentIndex: 2,
          subIndex: 4,
        ),
        _ToolInfo(
          name: 'Diff 비교기',
          description: '두 텍스트의 차이점을 비교하고 표시',
          icon: FontAwesomeIcons.codeBranch,
          color: AppColors.info,
          parentIndex: 2,
          subIndex: 5,
        ),
      ],
    ),
    _CategoryInfo(
      title: '유틸리티',
      icon: FontAwesomeIcons.screwdriverWrench,
      color: AppColors.warning,
      tools: [
        _ToolInfo(
          name: '변수 추천기',
          description: '설명을 기반으로 적절한 변수명을 추천',
          icon: FontAwesomeIcons.wandMagicSparkles,
          color: AppColors.warning,
          parentIndex: 3,
          subIndex: 0,
        ),
        _ToolInfo(
          name: '개발자 단가',
          description: '경력과 기술 스택에 따른 예상 단가 산출',
          icon: FontAwesomeIcons.calculator,
          color: AppColors.warning,
          parentIndex: 3,
          subIndex: 1,
        ),
        _ToolInfo(
          name: 'UUID 생성기',
          description: '고유한 UUID/GUID 식별자 생성',
          icon: FontAwesomeIcons.fingerprint,
          color: AppColors.warning,
          parentIndex: 3,
          subIndex: 2,
        ),
        _ToolInfo(
          name: '해시 생성기',
          description: 'MD5, SHA-256 등 다양한 해시값 생성',
          icon: FontAwesomeIcons.hashtag,
          color: AppColors.warning,
          parentIndex: 3,
          subIndex: 3,
        ),
        _ToolInfo(
          name: 'Lorem Ipsum 생성기',
          description: '더미 텍스트 Lorem Ipsum 생성',
          icon: FontAwesomeIcons.paragraph,
          color: AppColors.warning,
          parentIndex: 3,
          subIndex: 4,
        ),
        _ToolInfo(
          name: '문자열 계산기',
          description: '문자열 길이, 바이트 수, 단어 수 계산',
          icon: FontAwesomeIcons.rulerHorizontal,
          color: AppColors.warning,
          parentIndex: 3,
          subIndex: 5,
        ),
        _ToolInfo(
          name: 'QR 코드 생성기',
          description: '텍스트나 URL로 QR 코드 이미지 생성',
          icon: FontAwesomeIcons.qrcode,
          color: AppColors.warning,
          parentIndex: 3,
          subIndex: 6,
        ),
        _ToolInfo(
          name: '공백/줄바꿈 정리기',
          description: '불필요한 공백, 줄바꿈, 탭 문자 정리',
          icon: FontAwesomeIcons.eraser,
          color: AppColors.warning,
          parentIndex: 3,
          subIndex: 7,
        ),
        _ToolInfo(
          name: '대소문자 변환기',
          description: 'UPPER, lower, camelCase, snake_case 등 변환',
          icon: FontAwesomeIcons.font,
          color: AppColors.warning,
          parentIndex: 3,
          subIndex: 8,
        ),
        _ToolInfo(
          name: '텍스트 반복 생성기',
          description: '패턴을 반복하여 텍스트 생성',
          icon: FontAwesomeIcons.repeat,
          color: AppColors.warning,
          parentIndex: 3,
          subIndex: 9,
        ),
        _ToolInfo(
          name: '줄 정렬/중복 제거',
          description: '텍스트 줄 정렬, 중복 제거, 빈 줄 삭제',
          icon: FontAwesomeIcons.listOl,
          color: AppColors.warning,
          parentIndex: 3,
          subIndex: 10,
        ),
        _ToolInfo(
          name: 'Cron 표현식 생성기',
          description: '시각적으로 Cron 스케줄 표현식 생성',
          icon: FontAwesomeIcons.clock,
          color: AppColors.warning,
          parentIndex: 3,
          subIndex: 11,
        ),
        _ToolInfo(
          name: '색상 팔레트 생성기',
          description: '조화로운 색상 조합 팔레트 생성',
          icon: FontAwesomeIcons.swatchbook,
          color: AppColors.warning,
          parentIndex: 3,
          subIndex: 12,
        ),
      ],
    ),
    _CategoryInfo(
      title: '보안도구',
      icon: FontAwesomeIcons.shield,
      color: AppColors.danger,
      tools: [
        _ToolInfo(
          name: '비밀번호 강도 체커',
          description: '비밀번호의 보안 강도를 분석하고 평가',
          icon: FontAwesomeIcons.shieldHalved,
          color: AppColors.danger,
          parentIndex: 4,
          subIndex: 0,
        ),
        _ToolInfo(
          name: '비밀번호 생성기',
          description: '안전한 랜덤 비밀번호 생성',
          icon: FontAwesomeIcons.userShield,
          color: AppColors.danger,
          parentIndex: 4,
          subIndex: 1,
        ),
      ],
    ),
    _CategoryInfo(
      title: 'AI 도구',
      icon: FontAwesomeIcons.robot,
      color: const Color(0xFF8B5CF6),
      tools: [
        _ToolInfo(
          name: 'AI API 테스터',
          description: 'OpenAI, Anthropic 등 AI API 테스트',
          icon: FontAwesomeIcons.flask,
          color: const Color(0xFF8B5CF6),
          parentIndex: 5,
          subIndex: 0,
        ),
        _ToolInfo(
          name: '토큰 카운터',
          description: '텍스트의 AI 모델별 토큰 수 계산',
          icon: FontAwesomeIcons.calculator,
          color: const Color(0xFF8B5CF6),
          parentIndex: 5,
          subIndex: 1,
        ),
        _ToolInfo(
          name: '프롬프트 빌더',
          description: 'AI 프롬프트 템플릿 작성 및 관리',
          icon: FontAwesomeIcons.pencil,
          color: const Color(0xFF8B5CF6),
          parentIndex: 5,
          subIndex: 2,
        ),
        _ToolInfo(
          name: 'AI 응답 비교기',
          description: '여러 AI 모델의 응답을 비교 분석',
          icon: FontAwesomeIcons.codeBranch,
          color: const Color(0xFF8B5CF6),
          parentIndex: 5,
          subIndex: 3,
        ),
        _ToolInfo(
          name: 'Function Calling 생성기',
          description: 'AI 함수 호출용 JSON Schema 생성',
          icon: FontAwesomeIcons.gears,
          color: const Color(0xFF8B5CF6),
          parentIndex: 5,
          subIndex: 4,
        ),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadRecentHistory();
  }

  Future<void> _loadRecentHistory() async {
    final history = await _db.getHistory(limit: 5);
    setState(() => _recentHistory = history);
  }

  int get _totalToolCount =>
      _categories.fold(0, (sum, cat) => sum + cat.tools.length);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final padding = isMobile ? 16.0 : 24.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeBanner(isMobile),
            SizedBox(height: isMobile ? 16 : 24),
            _buildStatsRow(),
            SizedBox(height: isMobile ? 20 : 28),
            ..._categories.expand((category) => [
                  _buildCategorySection(category),
                  SizedBox(height: isMobile ? 16 : 24),
                ]),
            if (_recentHistory.isNotEmpty) ...[
              _buildRecentHistory(isMobile),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeBanner(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A2035), Color(0xFF2A3A5C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A2035).withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const FaIcon(
                        FontAwesomeIcons.rocket,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'DevHub',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '개발자를 위한 올인원 도구 모음',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'DevHub',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '개발자를 위한 올인원 도구 모음',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'JSON, XML, URL, HTTP 등 다양한 개발 도구를 한 곳에서 사용하세요.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const FaIcon(
                    FontAwesomeIcons.rocket,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildStatsRow() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isMobile = width < 400;
        final spacing = isMobile ? 8.0 : 16.0;

        final items = [
          _StatItem(
            label: '전체 도구',
            value: '$_totalToolCount개',
            icon: FontAwesomeIcons.toolbox,
            color: AppColors.primary,
          ),
          _StatItem(
            label: '카테고리',
            value: '${_categories.length}개',
            icon: FontAwesomeIcons.layerGroup,
            color: AppColors.secondary,
          ),
          _StatItem(
            label: '최근 사용',
            value: '${_recentHistory.length}건',
            icon: FontAwesomeIcons.clockRotateLeft,
            color: AppColors.success,
          ),
          _StatItem(
            label: '즐겨찾기',
            value: '-',
            icon: FontAwesomeIcons.star,
            color: AppColors.warning,
          ),
        ];

        if (width >= 600) {
          final widgets = <Widget>[];
          for (var i = 0; i < items.length; i++) {
            if (i > 0) widgets.add(SizedBox(width: spacing));
            widgets.add(Expanded(child: _buildStatCard(items[i], false)));
          }
          return Row(children: widgets);
        }

        // 2x2 grid for mobile
        final cardWidth = ((width - spacing) / 2).clamp(0.0, double.infinity);
        if (cardWidth <= 0) return const SizedBox.shrink();
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: items
              .map((item) => SizedBox(
                    width: cardWidth,
                    child: _buildStatCard(item, isMobile),
                  ))
              .toList(),
        );
      },
    );
  }

  Widget _buildStatCard(_StatItem item, [bool isMobile = false]) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 10 : 16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(isMobile ? 8 : 12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isMobile ? 8 : 10),
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(isMobile ? 8 : 10),
            ),
            child: FaIcon(item.icon, size: isMobile ? 14 : 16, color: item.color),
          ),
          SizedBox(width: isMobile ? 8 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.value,
                  style: TextStyle(
                    fontSize: isMobile ? 14 : 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  item.label,
                  style: TextStyle(
                    fontSize: isMobile ? 10 : 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(_CategoryInfo category) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: category.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: FaIcon(category.icon, size: 14, color: category.color),
            ),
            const SizedBox(width: 10),
            Text(
              category.title,
              style: AppTextStyles.heading4,
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: category.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${category.tools.length}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: category.color,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            if (width <= 0) return const SizedBox.shrink();
            final crossAxisCount = width >= 900
                ? 4
                : width >= 600
                    ? 3
                    : width >= 400
                        ? 2
                        : 1;
            final aspectRatio = width >= 600
                ? 1.6
                : width >= 400
                    ? 1.8
                    : 2.5;
            final spacing = width >= 600 ? 16.0 : 12.0;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                childAspectRatio: aspectRatio,
              ),
              itemCount: category.tools.length,
              itemBuilder: (context, index) =>
                  _buildToolCard(category.tools[index], width < 600),
            );
          },
        ),
      ],
    );
  }

  Widget _buildToolCard(_ToolInfo tool, [bool isMobile = false]) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () =>
            widget.onToolSelected(tool.parentIndex, tool.subIndex, tool.name),
        borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
        child: Container(
          padding: EdgeInsets.all(isMobile ? 12 : 16),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(isMobile ? 6 : 8),
                    decoration: BoxDecoration(
                      color: tool.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(isMobile ? 6 : 8),
                    ),
                    child: FaIcon(tool.icon, size: isMobile ? 12 : 14, color: tool.color),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      tool.name,
                      style: TextStyle(
                        fontSize: isMobile ? 12 : 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 10,
                    color: AppColors.textMuted.withValues(alpha: 0.5),
                  ),
                ],
              ),
              if (!isMobile) ...[
                const SizedBox(height: 10),
                Expanded(
                  child: Text(
                    tool.description,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentHistory(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const FaIcon(
                FontAwesomeIcons.clockRotateLeft,
                size: 14,
                color: AppColors.secondary,
              ),
            ),
            const SizedBox(width: 10),
            Text('최근 사용 기록', style: AppTextStyles.heading4),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: _recentHistory.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isLast = index == _recentHistory.length - 1;
              return _buildHistoryRow(item, isLast, isMobile);
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryRow(Map<String, dynamic> item, bool isLast, bool isMobile) {
    final toolName = item['tool_name'] as String? ?? '';
    final toolType = item['tool_type'] as String? ?? '';
    final createdAt = item['created_at'] as String? ?? '';
    final inputData = item['input_data'] as String? ?? '';

    String timeAgo = '';
    if (createdAt.isNotEmpty) {
      final date = DateTime.tryParse(createdAt);
      if (date != null) {
        final diff = DateTime.now().difference(date);
        if (diff.inMinutes < 1) {
          timeAgo = '방금 전';
        } else if (diff.inMinutes < 60) {
          timeAgo = '${diff.inMinutes}분 전';
        } else if (diff.inHours < 24) {
          timeAgo = '${diff.inHours}시간 전';
        } else {
          timeAgo = '${diff.inDays}일 전';
        }
      }
    }

    Color typeColor;
    switch (toolType) {
      case '기본도구':
        typeColor = AppColors.primary;
        break;
      case '변환도구':
        typeColor = AppColors.success;
        break;
      case '분석도구':
        typeColor = AppColors.info;
        break;
      case '유틸리티':
        typeColor = AppColors.warning;
        break;
      default:
        typeColor = AppColors.textMuted;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 16,
        vertical: isMobile ? 10 : 12,
      ),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: typeColor,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: isMobile ? 8 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        toolName,
                        style: TextStyle(
                          fontSize: isMobile ? 12 : 13,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      timeAgo,
                      style: TextStyle(fontSize: isMobile ? 10 : 11, color: AppColors.textMuted),
                    ),
                  ],
                ),
                if (inputData.isNotEmpty && !isMobile)
                  Text(
                    inputData.length > 50
                        ? '${inputData.substring(0, 50)}...'
                        : inputData,
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          if (!isMobile) ...[
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: typeColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                toolType,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: typeColor,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatItem {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
}
