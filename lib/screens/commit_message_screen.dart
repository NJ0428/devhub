import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';

class CommitType {
  final String type;
  final String emoji;
  final String description;
  final Color color;

  const CommitType({
    required this.type,
    required this.emoji,
    required this.description,
    required this.color,
  });
}

class CommitMessageScreen extends StatefulWidget {
  const CommitMessageScreen({super.key});

  @override
  State<CommitMessageScreen> createState() => _CommitMessageScreenState();
}

class _CommitMessageScreenState extends State<CommitMessageScreen> {
  final _changesController = TextEditingController();
  final _scopeController = TextEditingController();
  final _bodyController = TextEditingController();
  final _issueController = TextEditingController();

  String _selectedType = 'feat';
  bool _isBreakingChange = false;
  bool _includeEmoji = true;
  String _generatedMessage = '';

  final List<CommitType> _commitTypes = const [
    CommitType(
      type: 'feat',
      emoji: '✨',
      description: '새로운 기능 추가',
      color: Color(0xFF10B981),
    ),
    CommitType(
      type: 'fix',
      emoji: '🐛',
      description: '버그 수정',
      color: Color(0xFFEF4444),
    ),
    CommitType(
      type: 'docs',
      emoji: '📝',
      description: '문서 변경',
      color: Color(0xFF3B82F6),
    ),
    CommitType(
      type: 'style',
      emoji: '💄',
      description: '코드 포맷팅, 세미콜론 누락 등',
      color: Color(0xFFF59E0B),
    ),
    CommitType(
      type: 'refactor',
      emoji: '♻️',
      description: '코드 리팩토링',
      color: Color(0xFF8B5CF6),
    ),
    CommitType(
      type: 'test',
      emoji: '✅',
      description: '테스트 추가/수정',
      color: Color(0xFF06B6D4),
    ),
    CommitType(
      type: 'chore',
      emoji: '🔧',
      description: '빌드, 패키지 등 기타 변경',
      color: Color(0xFF6B7280),
    ),
    CommitType(
      type: 'perf',
      emoji: '⚡',
      description: '성능 개선',
      color: Color(0xFFEC4899),
    ),
    CommitType(
      type: 'ci',
      emoji: '👷',
      description: 'CI 설정 변경',
      color: Color(0xFF14B8A6),
    ),
    CommitType(
      type: 'build',
      emoji: '📦',
      description: '빌드 시스템 변경',
      color: Color(0xFFF97316),
    ),
    CommitType(
      type: 'revert',
      emoji: '⏪',
      description: '이전 커밋 되돌리기',
      color: Color(0xFF78716C),
    ),
  ];

  final List<Map<String, String>> _examples = [
    {
      'type': 'feat',
      'scope': 'auth',
      'changes': '소셜 로그인 기능 추가',
      'body': 'Google, Kakao, Naver 로그인 지원',
    },
    {
      'type': 'fix',
      'scope': 'api',
      'changes': '토큰 만료 시 자동 갱신 안되는 버그 수정',
      'body': '',
    },
    {
      'type': 'refactor',
      'scope': 'components',
      'changes': 'Button 컴포넌트 props 정리',
      'body': '',
    },
    {
      'type': 'docs',
      'scope': '',
      'changes': 'README에 설치 방법 추가',
      'body': '',
    },
  ];

  @override
  void dispose() {
    _changesController.dispose();
    _scopeController.dispose();
    _bodyController.dispose();
    _issueController.dispose();
    super.dispose();
  }

  CommitType _getCommitType(String type) {
    return _commitTypes.firstWhere(
      (t) => t.type == type,
      orElse: () => _commitTypes.first,
    );
  }

  void _loadExample(Map<String, String> example) {
    setState(() {
      _selectedType = example['type'] ?? 'feat';
      _scopeController.text = example['scope'] ?? '';
      _changesController.text = example['changes'] ?? '';
      _bodyController.text = example['body'] ?? '';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('예시가 로드되었습니다'), duration: Duration(seconds: 1)),
    );
  }

  void _generateMessage() {
    if (_changesController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('변경 내용을 입력해주세요')),
      );
      return;
    }

    final commitType = _getCommitType(_selectedType);
    final buffer = StringBuffer();

    // Header
    if (_includeEmoji) {
      buffer.write('${commitType.emoji} ');
    }
    buffer.write(_selectedType);
    if (_scopeController.text.isNotEmpty) {
      buffer.write('(${_scopeController.text})');
    }
    if (_isBreakingChange) {
      buffer.write('!');
    }
    buffer.write(': ');
    buffer.write(_changesController.text);

    // Body
    if (_bodyController.text.isNotEmpty) {
      buffer.writeln();
      buffer.writeln();
      buffer.write(_bodyController.text);
    }

    // Breaking Change Footer
    if (_isBreakingChange) {
      buffer.writeln();
      buffer.writeln();
      buffer.write('BREAKING CHANGE: 이 변경은 기존 API와 호환되지 않습니다.');
    }

    // Issue Reference
    if (_issueController.text.isNotEmpty) {
      buffer.writeln();
      buffer.writeln();
      final issues = _issueController.text.split(',').map((e) => e.trim());
      for (final issue in issues) {
        if (issue.startsWith('#')) {
          buffer.writeln('Closes $issue');
        } else {
          buffer.writeln('Closes #$issue');
        }
      }
    }

    setState(() {
      _generatedMessage = buffer.toString().trim();
    });
  }

  void _copyMessage() {
    if (_generatedMessage.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('먼저 커밋 메시지를 생성해주세요')),
      );
      return;
    }
    Clipboard.setData(ClipboardData(text: _generatedMessage));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('커밋 메시지가 복사되었습니다')),
    );
  }

  void _clearAll() {
    setState(() {
      _selectedType = 'feat';
      _changesController.clear();
      _scopeController.clear();
      _bodyController.clear();
      _issueController.clear();
      _isBreakingChange = false;
      _generatedMessage = '';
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
                            height: 400,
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
            color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const FaIcon(FontAwesomeIcons.codeBranch, color: Color(0xFFF59E0B), size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('커밋 메시지 생성기', style: AppTextStyles.heading3),
              Text(
                'Conventional Commits 형식의 커밋 메시지를 생성합니다',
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
          onPressed: _generateMessage,
          icon: const FaIcon(FontAwesomeIcons.wandMagicSparkles, size: 14),
          label: const Text('생성'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF59E0B),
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
                  final type = _getCommitType(example['type']!);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      avatar: Text(type.emoji, style: const TextStyle(fontSize: 12)),
                      label: Text(
                        '${example['type']}: ${example['changes']}',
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
                const FaIcon(FontAwesomeIcons.penToSquare, size: 14, color: Color(0xFFF59E0B)),
                const SizedBox(width: 8),
                Text('커밋 정보 입력', style: AppTextStyles.heading4),
              ],
            ),
            const Divider(height: 24),

            // Commit Type Selection
            const Text(
              '커밋 타입 *',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _commitTypes.map((type) {
                final isSelected = _selectedType == type.type;
                return InkWell(
                  onTap: () => setState(() => _selectedType = type.type),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? type.color.withValues(alpha: 0.15)
                          : AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? type.color : AppColors.border,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(type.emoji, style: const TextStyle(fontSize: 14)),
                        const SizedBox(width: 6),
                        Text(
                          type.type,
                          style: TextStyle(
                            color: isSelected ? type.color : AppColors.textPrimary,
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
            const SizedBox(height: 8),
            Text(
              _getCommitType(_selectedType).description,
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 20),

            // Scope
            _buildInputField(
              label: '스코프 (선택)',
              controller: _scopeController,
              hint: '예: auth, api, ui, components',
              icon: FontAwesomeIcons.folderOpen,
            ),

            // Changes
            _buildInputField(
              label: '변경 내용 *',
              controller: _changesController,
              hint: '간결하게 변경 내용을 설명하세요 (50자 이내 권장)',
              icon: FontAwesomeIcons.pencil,
            ),

            // Body
            _buildInputField(
              label: '상세 설명 (선택)',
              controller: _bodyController,
              hint: '변경 이유, 상세 내용 등을 작성하세요',
              icon: FontAwesomeIcons.alignLeft,
              maxLines: 3,
            ),

            // Issue Reference
            _buildInputField(
              label: '관련 이슈 (선택)',
              controller: _issueController,
              hint: '예: 123 또는 #123, #456',
              icon: FontAwesomeIcons.hashtag,
            ),

            // Options
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: CheckboxListTile(
                    value: _includeEmoji,
                    onChanged: (value) => setState(() => _includeEmoji = value ?? true),
                    title: const Text('이모지 포함', style: TextStyle(fontSize: 13)),
                    controlAffinity: ListTileControlAffinity.leading,
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                Expanded(
                  child: CheckboxListTile(
                    value: _isBreakingChange,
                    onChanged: (value) => setState(() => _isBreakingChange = value ?? false),
                    title: const Text('Breaking Change', style: TextStyle(fontSize: 13)),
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
              Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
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
                borderSide: const BorderSide(color: Color(0xFFF59E0B)),
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutputSection() {
    final commitType = _getCommitType(_selectedType);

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
                const FaIcon(FontAwesomeIcons.terminal, size: 14, color: Color(0xFFF59E0B)),
                const SizedBox(width: 8),
                Text('생성된 커밋 메시지', style: AppTextStyles.heading4),
                const Spacer(),
                if (_generatedMessage.isNotEmpty)
                  IconButton(
                    onPressed: _copyMessage,
                    icon: const FaIcon(FontAwesomeIcons.copy, size: 14),
                    color: AppColors.textMuted,
                    tooltip: '복사',
                  ),
              ],
            ),
          ),
          Expanded(
            child: _generatedMessage.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(
                          FontAwesomeIcons.codeBranch,
                          size: 48,
                          color: AppColors.textMuted.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '커밋 메시지가 여기에 표시됩니다',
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Preview Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E1E1E),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: SelectableText(
                            _generatedMessage,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 14,
                              color: Color(0xFFD4D4D4),
                              height: 1.6,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Format Guide
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: commitType.color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: commitType.color.withValues(alpha: 0.3)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  FaIcon(FontAwesomeIcons.circleInfo, size: 12, color: commitType.color),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Conventional Commits 형식',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                      color: commitType.color,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '<type>(<scope>): <description>\n\n[optional body]\n\n[optional footer(s)]',
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11,
                                  color: AppColors.textMuted,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
