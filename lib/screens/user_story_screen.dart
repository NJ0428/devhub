import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';

class Persona {
  final String name;
  final String description;
  final IconData icon;
  final Color color;

  const Persona({
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
  });
}

class UserStoryScreen extends StatefulWidget {
  const UserStoryScreen({super.key});

  @override
  State<UserStoryScreen> createState() => _UserStoryScreenState();
}

class _UserStoryScreenState extends State<UserStoryScreen> {
  final _featureController = TextEditingController();
  final _benefitController = TextEditingController();
  final _contextController = TextEditingController();
  final _customPersonaController = TextEditingController();

  String _selectedPersona = '사용자';
  String _selectedPriority = 'Medium';
  int _storyPoints = 3;
  bool _generateAcceptanceCriteria = true;
  String _generatedStory = '';

  final List<Persona> _personas = const [
    Persona(
      name: '사용자',
      description: '일반 서비스 이용자',
      icon: FontAwesomeIcons.user,
      color: Color(0xFF3B82F6),
    ),
    Persona(
      name: '관리자',
      description: '시스템 관리자',
      icon: FontAwesomeIcons.userShield,
      color: Color(0xFFEF4444),
    ),
    Persona(
      name: '개발자',
      description: 'API/SDK 사용 개발자',
      icon: FontAwesomeIcons.code,
      color: Color(0xFF10B981),
    ),
    Persona(
      name: '비회원',
      description: '로그인하지 않은 방문자',
      icon: FontAwesomeIcons.userSlash,
      color: Color(0xFF6B7280),
    ),
    Persona(
      name: '프리미엄 회원',
      description: '유료 구독 사용자',
      icon: FontAwesomeIcons.crown,
      color: Color(0xFFF59E0B),
    ),
    Persona(
      name: '파트너',
      description: '비즈니스 파트너/제휴사',
      icon: FontAwesomeIcons.handshake,
      color: Color(0xFF8B5CF6),
    ),
  ];

  final List<String> _priorities = ['Low', 'Medium', 'High', 'Critical'];

  final List<Map<String, dynamic>> _examples = [
    {
      'persona': '사용자',
      'feature': '소셜 로그인으로 간편하게 가입할 수 있기를',
      'benefit': '복잡한 회원가입 절차 없이 빠르게 서비스를 이용할 수 있다',
      'context': '모바일 앱에서 Google, Kakao 로그인 지원',
    },
    {
      'persona': '관리자',
      'feature': '대시보드에서 실시간 사용자 통계를 확인할 수 있기를',
      'benefit': '서비스 현황을 빠르게 파악하고 의사결정을 할 수 있다',
      'context': 'DAU, MAU, 전환율 등 핵심 지표',
    },
    {
      'persona': '개발자',
      'feature': 'REST API로 사용자 데이터를 조회할 수 있기를',
      'benefit': '외부 시스템과 연동하여 확장된 서비스를 구축할 수 있다',
      'context': 'JSON 형식, 페이지네이션 지원',
    },
  ];

  @override
  void dispose() {
    _featureController.dispose();
    _benefitController.dispose();
    _contextController.dispose();
    _customPersonaController.dispose();
    super.dispose();
  }

  Persona _getPersona(String name) {
    return _personas.firstWhere(
      (p) => p.name == name,
      orElse: () => _personas.first,
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'Critical':
        return const Color(0xFFDC2626);
      case 'High':
        return const Color(0xFFF97316);
      case 'Medium':
        return const Color(0xFFFBBF24);
      case 'Low':
        return const Color(0xFF22C55E);
      default:
        return const Color(0xFF6B7280);
    }
  }

  void _loadExample(Map<String, dynamic> example) {
    setState(() {
      _selectedPersona = example['persona'];
      _featureController.text = example['feature'];
      _benefitController.text = example['benefit'];
      _contextController.text = example['context'];
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('예시가 로드되었습니다'), duration: Duration(seconds: 1)),
    );
  }

  void _generateStory() {
    if (_featureController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('원하는 기능을 입력해주세요')),
      );
      return;
    }

    final buffer = StringBuffer();
    final persona = _customPersonaController.text.isNotEmpty
        ? _customPersonaController.text
        : _selectedPersona;

    // User Story
    buffer.writeln('## 유저 스토리');
    buffer.writeln();
    buffer.writeln('**$_selectedPriority** | Story Points: $_storyPoints');
    buffer.writeln();
    buffer.writeln('> **$persona**로서,');
    buffer.writeln('> **${_featureController.text}** 원한다.');
    if (_benefitController.text.isNotEmpty) {
      buffer.writeln('> 그래서 **${_benefitController.text}**.');
    }
    buffer.writeln();

    // Context
    if (_contextController.text.isNotEmpty) {
      buffer.writeln('### 컨텍스트');
      buffer.writeln();
      buffer.writeln(_contextController.text);
      buffer.writeln();
    }

    // Acceptance Criteria
    if (_generateAcceptanceCriteria) {
      buffer.writeln('### 인수 조건 (Acceptance Criteria)');
      buffer.writeln();

      // Generate acceptance criteria based on feature
      final feature = _featureController.text.toLowerCase();

      buffer.writeln('#### Given-When-Then 형식');
      buffer.writeln();
      buffer.writeln('```gherkin');
      buffer.writeln('Feature: ${_featureController.text}');
      buffer.writeln();
      buffer.writeln('  Scenario: 정상적인 경우');
      buffer.writeln('    Given $persona가 [사전 조건]을 충족한 상태에서');
      buffer.writeln('    When [동작]을 수행하면');
      buffer.writeln('    Then [예상 결과]가 나타난다');
      buffer.writeln();
      buffer.writeln('  Scenario: 예외 상황');
      buffer.writeln('    Given $persona가 [예외 조건] 상태에서');
      buffer.writeln('    When [동작]을 수행하면');
      buffer.writeln('    Then [에러 처리]가 표시된다');
      buffer.writeln('```');
      buffer.writeln();

      buffer.writeln('#### 체크리스트');
      buffer.writeln();
      buffer.writeln('- [ ] 기능이 정상적으로 동작한다');
      buffer.writeln('- [ ] 에러 상황에서 적절한 메시지가 표시된다');
      buffer.writeln('- [ ] UI/UX가 디자인 가이드를 따른다');
      buffer.writeln('- [ ] 모바일/데스크톱에서 정상 동작한다');
      buffer.writeln('- [ ] 성능 기준을 충족한다');
      buffer.writeln('- [ ] 접근성 기준을 충족한다');

      if (feature.contains('로그인') || feature.contains('인증') || feature.contains('보안')) {
        buffer.writeln('- [ ] 보안 요구사항을 충족한다');
        buffer.writeln('- [ ] 세션/토큰이 올바르게 관리된다');
      }
      if (feature.contains('api') || feature.contains('데이터')) {
        buffer.writeln('- [ ] API 응답이 문서화된 형식과 일치한다');
        buffer.writeln('- [ ] 에러 코드가 표준을 따른다');
      }
      buffer.writeln();
    }

    // Definition of Done
    buffer.writeln('### 완료 정의 (Definition of Done)');
    buffer.writeln();
    buffer.writeln('- [ ] 코드 리뷰 완료');
    buffer.writeln('- [ ] 단위 테스트 작성 및 통과');
    buffer.writeln('- [ ] QA 테스트 완료');
    buffer.writeln('- [ ] 문서 업데이트');
    buffer.writeln();

    // Notes
    buffer.writeln('---');
    buffer.writeln();
    buffer.writeln('*이 유저 스토리는 DevHub에서 생성되었습니다.*');

    setState(() {
      _generatedStory = buffer.toString();
    });
  }

  void _copyStory() {
    if (_generatedStory.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('먼저 유저 스토리를 생성해주세요')),
      );
      return;
    }
    Clipboard.setData(ClipboardData(text: _generatedStory));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('유저 스토리가 복사되었습니다')),
    );
  }

  void _clearAll() {
    setState(() {
      _selectedPersona = '사용자';
      _selectedPriority = 'Medium';
      _storyPoints = 3;
      _featureController.clear();
      _benefitController.clear();
      _contextController.clear();
      _customPersonaController.clear();
      _generatedStory = '';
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
            _buildExampleBar(),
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
            color: const Color(0xFF8B5CF6).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const FaIcon(FontAwesomeIcons.bookOpen, color: Color(0xFF8B5CF6), size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('유저 스토리 생성기', style: AppTextStyles.heading3),
              Text(
                '기능 설명을 입력하면 유저 스토리와 인수 조건을 생성합니다',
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
          onPressed: _generateStory,
          icon: const FaIcon(FontAwesomeIcons.wandMagicSparkles, size: 14),
          label: const Text('생성'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF8B5CF6),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildExampleBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const FaIcon(FontAwesomeIcons.lightbulb, size: 12, color: AppColors.textMuted),
          const SizedBox(width: 10),
          Text('예시:', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
          const SizedBox(width: 12),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _examples.map((example) {
                  final persona = _getPersona(example['persona']);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      avatar: FaIcon(persona.icon, size: 12, color: persona.color),
                      label: Text(
                        '${example['persona']}: ${example['feature']}',
                        style: const TextStyle(fontSize: 11),
                        overflow: TextOverflow.ellipsis,
                      ),
                      onPressed: () => _loadExample(example),
                      backgroundColor: AppColors.background,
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
                const FaIcon(FontAwesomeIcons.penToSquare, size: 14, color: Color(0xFF8B5CF6)),
                const SizedBox(width: 8),
                Text('스토리 정보 입력', style: AppTextStyles.heading4),
              ],
            ),
            const Divider(height: 24),

            // Persona Selection
            const Text(
              '사용자 유형 (As a...)',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _personas.map((persona) {
                final isSelected = _selectedPersona == persona.name;
                return InkWell(
                  onTap: () => setState(() {
                    _selectedPersona = persona.name;
                    _customPersonaController.clear();
                  }),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? persona.color.withValues(alpha: 0.15)
                          : AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? persona.color : AppColors.border,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FaIcon(persona.icon, size: 12, color: isSelected ? persona.color : AppColors.textMuted),
                        const SizedBox(width: 6),
                        Text(
                          persona.name,
                          style: TextStyle(
                            color: isSelected ? persona.color : AppColors.textPrimary,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _customPersonaController,
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                hintText: '또는 커스텀 사용자 유형 입력...',
                hintStyle: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.6), fontSize: 13),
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
                  borderSide: const BorderSide(color: Color(0xFF8B5CF6)),
                ),
                contentPadding: const EdgeInsets.all(12),
                prefixIcon: const Icon(Icons.person_add_outlined, size: 18),
              ),
              onChanged: (value) {
                if (value.isNotEmpty) {
                  setState(() => _selectedPersona = '');
                }
              },
            ),
            const SizedBox(height: 20),

            // Feature
            _buildInputField(
              label: '원하는 기능 (I want...) *',
              controller: _featureController,
              hint: '예: 소셜 로그인으로 간편하게 가입할 수 있기를',
              icon: FontAwesomeIcons.wandMagicSparkles,
              maxLines: 2,
            ),

            // Benefit
            _buildInputField(
              label: '얻는 가치 (So that...)',
              controller: _benefitController,
              hint: '예: 복잡한 회원가입 절차 없이 빠르게 서비스를 이용할 수 있다',
              icon: FontAwesomeIcons.gift,
              maxLines: 2,
            ),

            // Context
            _buildInputField(
              label: '추가 컨텍스트',
              controller: _contextController,
              hint: '기능에 대한 추가 설명, 제약 조건 등',
              icon: FontAwesomeIcons.circleInfo,
              maxLines: 3,
            ),

            // Priority & Story Points
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const FaIcon(FontAwesomeIcons.flag, size: 12, color: AppColors.textMuted),
                          const SizedBox(width: 8),
                          const Text('우선순위', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        children: _priorities.map((priority) {
                          final isSelected = _selectedPriority == priority;
                          final color = _getPriorityColor(priority);
                          return ChoiceChip(
                            label: Text(priority, style: TextStyle(fontSize: 11, color: isSelected ? color : null)),
                            selected: isSelected,
                            onSelected: (selected) {
                              if (selected) setState(() => _selectedPriority = priority);
                            },
                            selectedColor: color.withValues(alpha: 0.2),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const FaIcon(FontAwesomeIcons.chartSimple, size: 12, color: AppColors.textMuted),
                          const SizedBox(width: 8),
                          Text('Story Points: $_storyPoints', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Slider(
                        value: _storyPoints.toDouble(),
                        min: 1,
                        max: 13,
                        divisions: 12,
                        label: _storyPoints.toString(),
                        activeColor: const Color(0xFF8B5CF6),
                        onChanged: (value) => setState(() => _storyPoints = value.round()),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Options
            const SizedBox(height: 8),
            CheckboxListTile(
              value: _generateAcceptanceCriteria,
              onChanged: (value) => setState(() => _generateAcceptanceCriteria = value ?? true),
              title: const Text('인수 조건 (Acceptance Criteria) 생성', style: TextStyle(fontSize: 13)),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              contentPadding: EdgeInsets.zero,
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
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            maxLines: maxLines,
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.6), fontSize: 13),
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
                borderSide: const BorderSide(color: Color(0xFF8B5CF6)),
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
                const FaIcon(FontAwesomeIcons.fileLines, size: 14, color: Color(0xFF8B5CF6)),
                const SizedBox(width: 8),
                Text('생성된 유저 스토리', style: AppTextStyles.heading4),
                const Spacer(),
                if (_generatedStory.isNotEmpty)
                  IconButton(
                    onPressed: _copyStory,
                    icon: const FaIcon(FontAwesomeIcons.copy, size: 14),
                    color: AppColors.textMuted,
                    tooltip: '복사',
                  ),
              ],
            ),
          ),
          Expanded(
            child: _generatedStory.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(
                          FontAwesomeIcons.bookOpen,
                          size: 48,
                          color: AppColors.textMuted.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '유저 스토리가 여기에 표시됩니다',
                          style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '정보를 입력하고 "생성" 버튼을 클릭하세요',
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
                        _generatedStory,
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
