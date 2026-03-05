import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';

class ErrorCategory {
  final String name;
  final String nameEn;
  final IconData icon;
  final Color color;
  final List<String> examples;

  const ErrorCategory({
    required this.name,
    required this.nameEn,
    required this.icon,
    required this.color,
    required this.examples,
  });
}

class ErrorMessageScreen extends StatefulWidget {
  const ErrorMessageScreen({super.key});

  @override
  State<ErrorMessageScreen> createState() => _ErrorMessageScreenState();
}

class _ErrorMessageScreenState extends State<ErrorMessageScreen> {
  final _situationController = TextEditingController();
  final _actionController = TextEditingController();

  String _selectedCategory = '인증';
  String _selectedTone = '친근한';
  String _selectedLanguage = '한국어';
  bool _includeSolution = true;
  bool _includeErrorCode = true;
  String _generatedMessages = '';

  final List<ErrorCategory> _categories = const [
    ErrorCategory(
      name: '인증',
      nameEn: 'Authentication',
      icon: FontAwesomeIcons.lock,
      color: Color(0xFFEF4444),
      examples: ['로그인 실패', '세션 만료', '권한 없음', '비밀번호 불일치'],
    ),
    ErrorCategory(
      name: '네트워크',
      nameEn: 'Network',
      icon: FontAwesomeIcons.wifi,
      color: Color(0xFFF59E0B),
      examples: ['연결 실패', '타임아웃', '서버 오류', 'API 호출 실패'],
    ),
    ErrorCategory(
      name: '입력값',
      nameEn: 'Validation',
      icon: FontAwesomeIcons.keyboard,
      color: Color(0xFF3B82F6),
      examples: ['필수 입력', '형식 오류', '범위 초과', '중복 값'],
    ),
    ErrorCategory(
      name: '파일',
      nameEn: 'File',
      icon: FontAwesomeIcons.file,
      color: Color(0xFF10B981),
      examples: ['파일 없음', '업로드 실패', '용량 초과', '지원하지 않는 형식'],
    ),
    ErrorCategory(
      name: '결제',
      nameEn: 'Payment',
      icon: FontAwesomeIcons.creditCard,
      color: Color(0xFF8B5CF6),
      examples: ['결제 실패', '잔액 부족', '카드 오류', '환불 불가'],
    ),
    ErrorCategory(
      name: '시스템',
      nameEn: 'System',
      icon: FontAwesomeIcons.server,
      color: Color(0xFF6B7280),
      examples: ['서버 점검', '업데이트 필요', '저장 공간 부족', '기능 비활성화'],
    ),
  ];

  final List<Map<String, String>> _tones = [
    {'name': '친근한', 'description': '부드럽고 공감하는 톤'},
    {'name': '전문적', 'description': '격식 있고 명확한 톤'},
    {'name': '간결한', 'description': '짧고 핵심만 전달'},
    {'name': '유머러스', 'description': '가벼운 유머 포함'},
  ];

  final List<String> _languages = ['한국어', 'English', '한국어 + English'];

  @override
  void dispose() {
    _situationController.dispose();
    _actionController.dispose();
    super.dispose();
  }

  ErrorCategory _getCategory(String name) {
    return _categories.firstWhere(
      (c) => c.name == name,
      orElse: () => _categories.first,
    );
  }

  void _loadExample(String example) {
    setState(() {
      _situationController.text = example;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('예시가 로드되었습니다'), duration: Duration(seconds: 1)),
    );
  }

  void _generateMessages() {
    if (_situationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('에러 상황을 입력해주세요')),
      );
      return;
    }

    final buffer = StringBuffer();
    final category = _getCategory(_selectedCategory);
    final situation = _situationController.text;
    final action = _actionController.text;

    buffer.writeln('## 에러 메시지 생성 결과');
    buffer.writeln();
    buffer.writeln('**카테고리:** ${category.name} (${category.nameEn})');
    buffer.writeln('**상황:** $situation');
    buffer.writeln('**톤:** $_selectedTone');
    buffer.writeln();
    buffer.writeln('---');
    buffer.writeln();

    // Generate messages based on language selection
    if (_selectedLanguage == '한국어' || _selectedLanguage == '한국어 + English') {
      buffer.writeln('### 한국어');
      buffer.writeln();
      _generateKoreanMessages(buffer, situation, action, category);
    }

    if (_selectedLanguage == 'English' || _selectedLanguage == '한국어 + English') {
      buffer.writeln('### English');
      buffer.writeln();
      _generateEnglishMessages(buffer, situation, action, category);
    }

    // Error Code
    if (_includeErrorCode) {
      buffer.writeln('---');
      buffer.writeln();
      buffer.writeln('### 에러 코드 예시');
      buffer.writeln();
      buffer.writeln('```');
      buffer.writeln('${category.nameEn.toUpperCase()}_${situation.toUpperCase().replaceAll(' ', '_').replaceAll(RegExp(r'[^A-Z_]'), '')}_ERROR');
      buffer.writeln('```');
      buffer.writeln();
    }

    setState(() {
      _generatedMessages = buffer.toString();
    });
  }

  void _generateKoreanMessages(StringBuffer buffer, String situation, String action, ErrorCategory category) {
    switch (_selectedTone) {
      case '친근한':
        buffer.writeln('#### 제목');
        buffer.writeln('> 앗, $situation 문제가 발생했어요');
        buffer.writeln();
        buffer.writeln('#### 본문');
        buffer.writeln('> 죄송해요, 지금 $situation 처리 중에 문제가 생겼어요. 잠시 후 다시 시도해 주시겠어요?');
        break;
      case '전문적':
        buffer.writeln('#### 제목');
        buffer.writeln('> $situation 오류가 발생했습니다');
        buffer.writeln();
        buffer.writeln('#### 본문');
        buffer.writeln('> $situation 처리 중 오류가 발생했습니다. 문제가 지속될 경우 고객센터로 문의해 주시기 바랍니다.');
        break;
      case '간결한':
        buffer.writeln('#### 제목');
        buffer.writeln('> $situation 실패');
        buffer.writeln();
        buffer.writeln('#### 본문');
        buffer.writeln('> $situation을(를) 완료할 수 없습니다.');
        break;
      case '유머러스':
        buffer.writeln('#### 제목');
        buffer.writeln('> 이런! $situation에서 막혔어요 🙈');
        buffer.writeln();
        buffer.writeln('#### 본문');
        buffer.writeln('> 저희도 당황스러워요! $situation 처리가 잘 안 됐네요. 한 번 더 도전해볼까요?');
        break;
    }
    buffer.writeln();

    if (_includeSolution) {
      buffer.writeln('#### 해결 방법');
      buffer.writeln('> • 인터넷 연결을 확인해 주세요');
      buffer.writeln('> • 잠시 후 다시 시도해 주세요');
      if (action.isNotEmpty) {
        buffer.writeln('> • $action');
      }
      buffer.writeln('> • 문제가 계속되면 고객센터에 문의해 주세요');
      buffer.writeln();
    }
  }

  void _generateEnglishMessages(StringBuffer buffer, String situation, String action, ErrorCategory category) {
    final sitEn = _translateToEnglish(situation);

    switch (_selectedTone) {
      case '친근한':
        buffer.writeln('#### Title');
        buffer.writeln('> Oops! Something went wrong with $sitEn');
        buffer.writeln();
        buffer.writeln('#### Body');
        buffer.writeln('> Sorry, we encountered a problem while processing $sitEn. Could you please try again in a moment?');
        break;
      case '전문적':
        buffer.writeln('#### Title');
        buffer.writeln('> ${category.nameEn} Error');
        buffer.writeln();
        buffer.writeln('#### Body');
        buffer.writeln('> An error occurred during $sitEn. If the problem persists, please contact our support team.');
        break;
      case '간결한':
        buffer.writeln('#### Title');
        buffer.writeln('> $sitEn Failed');
        buffer.writeln();
        buffer.writeln('#### Body');
        buffer.writeln('> Unable to complete $sitEn.');
        break;
      case '유머러스':
        buffer.writeln('#### Title');
        buffer.writeln("> Well, that didn't go as planned! 🙈");
        buffer.writeln();
        buffer.writeln('#### Body');
        buffer.writeln("> We're as surprised as you are! $sitEn didn't work out. Want to give it another shot?");
        break;
    }
    buffer.writeln();

    if (_includeSolution) {
      buffer.writeln('#### Solution');
      buffer.writeln('> • Check your internet connection');
      buffer.writeln('> • Please try again later');
      if (action.isNotEmpty) {
        buffer.writeln('> • ${_translateToEnglish(action)}');
      }
      buffer.writeln('> • Contact support if the issue persists');
      buffer.writeln();
    }
  }

  String _translateToEnglish(String korean) {
    // Simple keyword-based translation
    final translations = {
      '로그인': 'login',
      '로그아웃': 'logout',
      '회원가입': 'registration',
      '비밀번호': 'password',
      '인증': 'authentication',
      '권한': 'permission',
      '세션': 'session',
      '연결': 'connection',
      '네트워크': 'network',
      '서버': 'server',
      '타임아웃': 'timeout',
      '파일': 'file',
      '업로드': 'upload',
      '다운로드': 'download',
      '결제': 'payment',
      '카드': 'card',
      '잔액': 'balance',
      '실패': 'failure',
      '오류': 'error',
      '불일치': 'mismatch',
      '만료': 'expiration',
      '초과': 'exceeded',
      '부족': 'insufficient',
    };

    String result = korean;
    translations.forEach((ko, en) {
      result = result.replaceAll(ko, en);
    });
    return result;
  }

  void _copyMessages() {
    if (_generatedMessages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('먼저 에러 메시지를 생성해주세요')),
      );
      return;
    }
    Clipboard.setData(ClipboardData(text: _generatedMessages));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('에러 메시지가 복사되었습니다')),
    );
  }

  void _clearAll() {
    setState(() {
      _selectedCategory = '인증';
      _selectedTone = '친근한';
      _selectedLanguage = '한국어';
      _situationController.clear();
      _actionController.clear();
      _generatedMessages = '';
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
            _buildCategoryBar(),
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
            color: const Color(0xFFEF4444).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const FaIcon(FontAwesomeIcons.triangleExclamation, color: Color(0xFFEF4444), size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('에러 메시지 생성기', style: AppTextStyles.heading3),
              Text(
                '에러 상황을 입력하면 사용자 친화적인 에러 메시지를 생성합니다',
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
          onPressed: _generateMessages,
          icon: const FaIcon(FontAwesomeIcons.wandMagicSparkles, size: 14),
          label: const Text('생성'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFEF4444),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryBar() {
    final category = _getCategory(_selectedCategory);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          FaIcon(FontAwesomeIcons.tags, size: 12, color: AppColors.textMuted),
          const SizedBox(width: 10),
          Text('빠른 예시:', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
          const SizedBox(width: 12),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: category.examples.map((example) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(example, style: const TextStyle(fontSize: 12)),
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
                const FaIcon(FontAwesomeIcons.penToSquare, size: 14, color: Color(0xFFEF4444)),
                const SizedBox(width: 8),
                Text('에러 정보 입력', style: AppTextStyles.heading4),
              ],
            ),
            const Divider(height: 24),

            // Category Selection
            const Text(
              '에러 카테고리',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((category) {
                final isSelected = _selectedCategory == category.name;
                return InkWell(
                  onTap: () => setState(() => _selectedCategory = category.name),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? category.color.withValues(alpha: 0.15)
                          : AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? category.color : AppColors.border,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FaIcon(category.icon, size: 12, color: isSelected ? category.color : AppColors.textMuted),
                        const SizedBox(width: 6),
                        Text(
                          category.name,
                          style: TextStyle(
                            color: isSelected ? category.color : AppColors.textPrimary,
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
            const SizedBox(height: 20),

            // Error Situation
            _buildInputField(
              label: '에러 상황 *',
              controller: _situationController,
              hint: '예: 로그인 실패, 파일 업로드 오류, 결제 처리 실패',
              icon: FontAwesomeIcons.circleExclamation,
              maxLines: 2,
            ),

            // Suggested Action
            _buildInputField(
              label: '권장 해결 방법 (선택)',
              controller: _actionController,
              hint: '사용자에게 안내할 추가 해결 방법',
              icon: FontAwesomeIcons.lightbulb,
              maxLines: 2,
            ),

            // Tone Selection
            const Text(
              '톤 & 스타일',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _tones.map((tone) {
                final isSelected = _selectedTone == tone['name'];
                return ChoiceChip(
                  label: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tone['name']!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      Text(tone['description']!, style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
                    ],
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedTone = tone['name']!);
                  },
                  selectedColor: const Color(0xFFEF4444).withValues(alpha: 0.15),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Language Selection
            Row(
              children: [
                const FaIcon(FontAwesomeIcons.language, size: 12, color: AppColors.textMuted),
                const SizedBox(width: 8),
                const Text('언어', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(width: 16),
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    children: _languages.map((lang) {
                      final isSelected = _selectedLanguage == lang;
                      return ChoiceChip(
                        label: Text(lang, style: const TextStyle(fontSize: 12)),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) setState(() => _selectedLanguage = lang);
                        },
                        selectedColor: const Color(0xFFEF4444).withValues(alpha: 0.15),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Options
            Row(
              children: [
                Expanded(
                  child: CheckboxListTile(
                    value: _includeSolution,
                    onChanged: (value) => setState(() => _includeSolution = value ?? true),
                    title: const Text('해결 방법 포함', style: TextStyle(fontSize: 13)),
                    controlAffinity: ListTileControlAffinity.leading,
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                Expanded(
                  child: CheckboxListTile(
                    value: _includeErrorCode,
                    onChanged: (value) => setState(() => _includeErrorCode = value ?? true),
                    title: const Text('에러 코드 생성', style: TextStyle(fontSize: 13)),
                    controlAffinity: ListTileControlAffinity.leading,
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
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
                borderSide: const BorderSide(color: Color(0xFFEF4444)),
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
                const FaIcon(FontAwesomeIcons.message, size: 14, color: Color(0xFFEF4444)),
                const SizedBox(width: 8),
                Text('생성된 에러 메시지', style: AppTextStyles.heading4),
                const Spacer(),
                if (_generatedMessages.isNotEmpty)
                  IconButton(
                    onPressed: _copyMessages,
                    icon: const FaIcon(FontAwesomeIcons.copy, size: 14),
                    color: AppColors.textMuted,
                    tooltip: '복사',
                  ),
              ],
            ),
          ),
          Expanded(
            child: _generatedMessages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(
                          FontAwesomeIcons.triangleExclamation,
                          size: 48,
                          color: AppColors.textMuted.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '에러 메시지가 여기에 표시됩니다',
                          style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '에러 상황을 입력하고 "생성" 버튼을 클릭하세요',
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
                        _generatedMessages,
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
