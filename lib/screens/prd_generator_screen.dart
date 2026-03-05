import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';

class PrdGeneratorScreen extends StatefulWidget {
  const PrdGeneratorScreen({super.key});

  @override
  State<PrdGeneratorScreen> createState() => _PrdGeneratorScreenState();
}

class _PrdGeneratorScreenState extends State<PrdGeneratorScreen> {
  final _projectNameController = TextEditingController();
  final _overviewController = TextEditingController();
  final _goalsController = TextEditingController();
  final _targetUsersController = TextEditingController();
  final _featuresController = TextEditingController();
  final _techStackController = TextEditingController();
  final _timelineController = TextEditingController();
  final _constraintsController = TextEditingController();
  final _successMetricsController = TextEditingController();

  String _generatedPrd = '';
  String _selectedTemplate = '없음';

  final List<Map<String, dynamic>> _templates = [
    {
      'name': '웹 애플리케이션',
      'data': {
        'projectName': '웹 서비스 프로젝트',
        'overview': '사용자 친화적인 웹 애플리케이션을 개발하여 [문제]를 해결합니다.',
        'goals': '• 사용자 경험 개선\n• 업무 효율성 향상\n• 확장 가능한 시스템 구축',
        'targetUsers': '• 주요 사용자: [대상 그룹]\n• 연령대: [범위]\n• 기술 수준: [초급/중급/고급]',
        'features': '• 사용자 인증 (로그인/회원가입)\n• 대시보드\n• 데이터 CRUD 기능\n• 검색 및 필터링\n• 반응형 디자인',
        'techStack': '• Frontend: React, TypeScript\n• Backend: Node.js, Express\n• Database: PostgreSQL\n• Deployment: AWS',
        'timeline': '• 1단계 (2주): 기획 및 설계\n• 2단계 (4주): 핵심 기능 개발\n• 3단계 (2주): 테스트 및 QA\n• 4단계 (1주): 배포',
        'constraints': '• 예산: [금액]\n• 보안 요구사항: HTTPS, 데이터 암호화\n• 성능: 페이지 로딩 3초 이내',
        'successMetrics': '• MAU 1,000명 달성\n• 사용자 만족도 4.0/5.0 이상\n• 버그 발생률 1% 미만',
      },
    },
    {
      'name': '모바일 앱',
      'data': {
        'projectName': '모바일 앱 프로젝트',
        'overview': 'iOS/Android 네이티브 앱을 개발하여 [서비스]를 제공합니다.',
        'goals': '• 모바일 사용자 접근성 확보\n• 오프라인 기능 지원\n• 푸시 알림을 통한 사용자 참여 증가',
        'targetUsers': '• 스마트폰 사용자\n• 연령대: 20-40대\n• 모바일 친화적인 서비스 선호 사용자',
        'features': '• 소셜 로그인\n• 프로필 관리\n• 실시간 알림\n• 오프라인 모드\n• 위치 기반 서비스',
        'techStack': '• Framework: Flutter / React Native\n• Backend: Firebase\n• State Management: Provider / Redux\n• Push: FCM',
        'timeline': '• 1단계 (1주): UI/UX 디자인\n• 2단계 (3주): 핵심 기능 개발\n• 3단계 (2주): 테스트\n• 4단계 (1주): 스토어 배포',
        'constraints': '• iOS 14+, Android 10+ 지원\n• 앱 크기 50MB 이하\n• 배터리 소모 최적화 필요',
        'successMetrics': '• 다운로드 10,000회\n• 앱 평점 4.5 이상\n• DAU/MAU 비율 30% 이상',
      },
    },
    {
      'name': 'API 서비스',
      'data': {
        'projectName': 'API 서비스 프로젝트',
        'overview': 'RESTful API를 개발하여 [데이터/서비스]를 제공합니다.',
        'goals': '• 안정적인 API 서비스 제공\n• 높은 가용성 확보 (99.9%)\n• 확장 가능한 아키텍처 구축',
        'targetUsers': '• 내부 개발팀\n• 외부 파트너사\n• 서드파티 개발자',
        'features': '• RESTful API 엔드포인트\n• 인증/인가 (OAuth 2.0)\n• Rate Limiting\n• API 문서화 (Swagger)\n• 버전 관리',
        'techStack': '• Runtime: Node.js / Python\n• Framework: Express / FastAPI\n• Database: MongoDB / PostgreSQL\n• Cache: Redis\n• Documentation: Swagger/OpenAPI',
        'timeline': '• 1단계 (1주): API 설계\n• 2단계 (3주): 엔드포인트 개발\n• 3단계 (1주): 문서화\n• 4단계 (1주): 부하 테스트 및 배포',
        'constraints': '• 응답 시간 200ms 이내\n• 동시 접속 1,000 RPS 지원\n• 데이터 보안 규정 준수',
        'successMetrics': '• API 응답 성공률 99.9%\n• 평균 응답 시간 100ms\n• 개발자 문서 만족도 4.0 이상',
      },
    },
  ];

  @override
  void dispose() {
    _projectNameController.dispose();
    _overviewController.dispose();
    _goalsController.dispose();
    _targetUsersController.dispose();
    _featuresController.dispose();
    _techStackController.dispose();
    _timelineController.dispose();
    _constraintsController.dispose();
    _successMetricsController.dispose();
    super.dispose();
  }

  void _loadTemplate(Map<String, dynamic> template) {
    final data = template['data'] as Map<String, dynamic>;
    setState(() {
      _selectedTemplate = template['name'];
      _projectNameController.text = data['projectName'] ?? '';
      _overviewController.text = data['overview'] ?? '';
      _goalsController.text = data['goals'] ?? '';
      _targetUsersController.text = data['targetUsers'] ?? '';
      _featuresController.text = data['features'] ?? '';
      _techStackController.text = data['techStack'] ?? '';
      _timelineController.text = data['timeline'] ?? '';
      _constraintsController.text = data['constraints'] ?? '';
      _successMetricsController.text = data['successMetrics'] ?? '';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('템플릿 "${template['name']}" 로드됨'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _generatePrd() {
    if (_projectNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('프로젝트명을 입력해주세요')),
      );
      return;
    }

    final now = DateTime.now();
    final dateStr = '${now.year}년 ${now.month}월 ${now.day}일';

    final buffer = StringBuffer();

    buffer.writeln('# ${_projectNameController.text}');
    buffer.writeln('## Product Requirements Document (PRD)');
    buffer.writeln();
    buffer.writeln('**작성일:** $dateStr');
    buffer.writeln('**버전:** 1.0');
    buffer.writeln();
    buffer.writeln('---');
    buffer.writeln();

    buffer.writeln('## 1. 개요');
    buffer.writeln();
    if (_overviewController.text.isNotEmpty) {
      buffer.writeln(_overviewController.text);
    } else {
      buffer.writeln('(프로젝트 개요를 입력해주세요)');
    }
    buffer.writeln();

    buffer.writeln('## 2. 목표');
    buffer.writeln();
    if (_goalsController.text.isNotEmpty) {
      buffer.writeln(_goalsController.text);
    } else {
      buffer.writeln('(프로젝트 목표를 입력해주세요)');
    }
    buffer.writeln();

    buffer.writeln('## 3. 대상 사용자');
    buffer.writeln();
    if (_targetUsersController.text.isNotEmpty) {
      buffer.writeln(_targetUsersController.text);
    } else {
      buffer.writeln('(대상 사용자를 입력해주세요)');
    }
    buffer.writeln();

    buffer.writeln('## 4. 기능 요구사항');
    buffer.writeln();
    if (_featuresController.text.isNotEmpty) {
      buffer.writeln(_featuresController.text);
    } else {
      buffer.writeln('(주요 기능을 입력해주세요)');
    }
    buffer.writeln();

    buffer.writeln('## 5. 기술 스택');
    buffer.writeln();
    if (_techStackController.text.isNotEmpty) {
      buffer.writeln(_techStackController.text);
    } else {
      buffer.writeln('(기술 스택을 입력해주세요)');
    }
    buffer.writeln();

    buffer.writeln('## 6. 일정');
    buffer.writeln();
    if (_timelineController.text.isNotEmpty) {
      buffer.writeln(_timelineController.text);
    } else {
      buffer.writeln('(일정을 입력해주세요)');
    }
    buffer.writeln();

    buffer.writeln('## 7. 제약 조건');
    buffer.writeln();
    if (_constraintsController.text.isNotEmpty) {
      buffer.writeln(_constraintsController.text);
    } else {
      buffer.writeln('(제약 조건을 입력해주세요)');
    }
    buffer.writeln();

    buffer.writeln('## 8. 성공 지표');
    buffer.writeln();
    if (_successMetricsController.text.isNotEmpty) {
      buffer.writeln(_successMetricsController.text);
    } else {
      buffer.writeln('(성공 지표를 입력해주세요)');
    }
    buffer.writeln();

    buffer.writeln('---');
    buffer.writeln();
    buffer.writeln('*이 문서는 DevHub PRD 생성기로 작성되었습니다.*');

    setState(() {
      _generatedPrd = buffer.toString();
    });
  }

  void _copyPrd() {
    if (_generatedPrd.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('먼저 PRD를 생성해주세요')),
      );
      return;
    }
    Clipboard.setData(ClipboardData(text: _generatedPrd));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('PRD가 복사되었습니다')),
    );
  }

  void _clearAll() {
    setState(() {
      _selectedTemplate = '없음';
      _projectNameController.clear();
      _overviewController.clear();
      _goalsController.clear();
      _targetUsersController.clear();
      _featuresController.clear();
      _techStackController.clear();
      _timelineController.clear();
      _constraintsController.clear();
      _successMetricsController.clear();
      _generatedPrd = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1024;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            _buildTemplateBar(),
            const SizedBox(height: 16),
            Expanded(
              child: isDesktop
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildInputSection()),
                        const SizedBox(width: 16),
                        Expanded(child: _buildOutputSection()),
                      ],
                    )
                  : SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildInputSection(),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 500,
                            child: _buildOutputSection(),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF10B981).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const FaIcon(FontAwesomeIcons.fileLines, color: Color(0xFF10B981), size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('PRD 생성기', style: AppTextStyles.heading3),
              Text(
                '프로젝트 정보를 입력하면 구조화된 PRD 문서를 생성합니다',
                style: TextStyle(color: AppColors.textMuted, fontSize: 14),
              ),
            ],
          ),
        ),
        OutlinedButton.icon(
          onPressed: _clearAll,
          icon: const FaIcon(FontAwesomeIcons.trashCan, size: 14),
          label: const Text('초기화'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textMuted,
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton.icon(
          onPressed: _generatePrd,
          icon: const FaIcon(FontAwesomeIcons.wandMagicSparkles, size: 14),
          label: const Text('PRD 생성'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF10B981),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildTemplateBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const FaIcon(FontAwesomeIcons.bookmark, size: 12, color: AppColors.textMuted),
          const SizedBox(width: 10),
          Text('템플릿:', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
          const SizedBox(width: 12),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _templates.map((template) {
                  final isSelected = _selectedTemplate == template['name'];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(template['name'], style: const TextStyle(fontSize: 12)),
                      selected: isSelected,
                      onSelected: (_) => _loadTemplate(template),
                      selectedColor: const Color(0xFF10B981).withValues(alpha: 0.2),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const FaIcon(FontAwesomeIcons.penToSquare, size: 14, color: Color(0xFF10B981)),
                const SizedBox(width: 8),
                Text('프로젝트 정보 입력', style: AppTextStyles.heading4),
              ],
            ),
            const Divider(height: 24),
            _buildInputField(
              label: '프로젝트명 *',
              controller: _projectNameController,
              hint: '예: DevHub - 개발자 도구 모음',
              icon: FontAwesomeIcons.folder,
            ),
            _buildInputField(
              label: '프로젝트 개요',
              controller: _overviewController,
              hint: '프로젝트에 대한 간단한 설명을 입력하세요',
              icon: FontAwesomeIcons.alignLeft,
              maxLines: 3,
            ),
            _buildInputField(
              label: '목표',
              controller: _goalsController,
              hint: '• 목표 1\n• 목표 2\n• 목표 3',
              icon: FontAwesomeIcons.bullseye,
              maxLines: 4,
            ),
            _buildInputField(
              label: '대상 사용자',
              controller: _targetUsersController,
              hint: '주요 타겟 사용자 그룹을 설명하세요',
              icon: FontAwesomeIcons.users,
              maxLines: 3,
            ),
            _buildInputField(
              label: '주요 기능',
              controller: _featuresController,
              hint: '• 기능 1\n• 기능 2\n• 기능 3',
              icon: FontAwesomeIcons.listCheck,
              maxLines: 5,
            ),
            _buildInputField(
              label: '기술 스택',
              controller: _techStackController,
              hint: '• Frontend: React\n• Backend: Node.js\n• Database: PostgreSQL',
              icon: FontAwesomeIcons.layerGroup,
              maxLines: 4,
            ),
            _buildInputField(
              label: '일정',
              controller: _timelineController,
              hint: '• 1단계 (2주): 기획\n• 2단계 (4주): 개발\n• 3단계 (2주): 테스트',
              icon: FontAwesomeIcons.calendar,
              maxLines: 4,
            ),
            _buildInputField(
              label: '제약 조건',
              controller: _constraintsController,
              hint: '예산, 기술적 제약, 법적 요구사항 등',
              icon: FontAwesomeIcons.triangleExclamation,
              maxLines: 3,
            ),
            _buildInputField(
              label: '성공 지표',
              controller: _successMetricsController,
              hint: '• KPI 1\n• KPI 2\n• KPI 3',
              icon: FontAwesomeIcons.chartLine,
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FaIcon(icon, size: 12, color: AppColors.textMuted),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            maxLines: maxLines,
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: AppColors.textMuted.withValues(alpha: 0.6),
                fontSize: 13,
              ),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFF10B981)),
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutputSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                const FaIcon(FontAwesomeIcons.fileLines, size: 14, color: Color(0xFF10B981)),
                const SizedBox(width: 8),
                Text('생성된 PRD', style: AppTextStyles.heading4),
                const Spacer(),
                if (_generatedPrd.isNotEmpty)
                  IconButton(
                    onPressed: _copyPrd,
                    icon: const FaIcon(FontAwesomeIcons.copy, size: 14),
                    color: AppColors.textMuted,
                    tooltip: '복사',
                  ),
              ],
            ),
          ),
          Expanded(
            child: _generatedPrd.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(
                          FontAwesomeIcons.fileCirclePlus,
                          size: 48,
                          color: AppColors.textMuted.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'PRD가 여기에 표시됩니다',
                          style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '정보를 입력하고 "PRD 생성" 버튼을 클릭하세요',
                          style: TextStyle(
                            color: AppColors.textMuted.withValues(alpha: 0.7),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: SelectableText(
                        _generatedPrd,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 13,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
