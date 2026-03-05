import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class TextRepeatScreen extends StatefulWidget {
  const TextRepeatScreen({super.key});

  @override
  State<TextRepeatScreen> createState() => _TextRepeatScreenState();
}

class _TextRepeatScreenState extends State<TextRepeatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _countController = TextEditingController(text: '5');
  final TextEditingController _prefixController = TextEditingController();
  final TextEditingController _suffixController = TextEditingController();
  final TextEditingController _customSeparatorController = TextEditingController();

  String _generatedText = '';
  String _separator = 'newline';
  bool _addNumbering = false;
  String _numberingStyle = '1.';
  int _startNumber = 1;

  final List<Map<String, String>> _separatorOptions = [
    {'id': 'newline', 'name': '줄바꿈', 'value': '\n'},
    {'id': 'comma', 'name': '쉼표 (,)', 'value': ', '},
    {'id': 'semicolon', 'name': '세미콜론 (;)', 'value': '; '},
    {'id': 'space', 'name': '공백', 'value': ' '},
    {'id': 'tab', 'name': '탭', 'value': '\t'},
    {'id': 'pipe', 'name': '파이프 (|)', 'value': ' | '},
    {'id': 'none', 'name': '없음', 'value': ''},
    {'id': 'custom', 'name': '사용자 정의', 'value': ''},
  ];

  final List<Map<String, String>> _numberingStyles = [
    {'id': '1.', 'name': '1. 2. 3.', 'format': '{n}.'},
    {'id': '1)', 'name': '1) 2) 3)', 'format': '{n})'},
    {'id': '(1)', 'name': '(1) (2) (3)', 'format': '({n})'},
    {'id': '[1]', 'name': '[1] [2] [3]', 'format': '[{n}]'},
    {'id': '1:', 'name': '1: 2: 3:', 'format': '{n}:'},
    {'id': '#1', 'name': '#1 #2 #3', 'format': '#{n}'},
  ];

  @override
  void initState() {
    super.initState();
    _inputController.addListener(_generate);
    _countController.addListener(_generate);
    _prefixController.addListener(_generate);
    _suffixController.addListener(_generate);
    _customSeparatorController.addListener(_generate);
  }

  @override
  void dispose() {
    _inputController.dispose();
    _countController.dispose();
    _prefixController.dispose();
    _suffixController.dispose();
    _customSeparatorController.dispose();
    super.dispose();
  }

  String _getSeparator() {
    if (_separator == 'custom') {
      return _customSeparatorController.text;
    }
    return _separatorOptions.firstWhere((s) => s['id'] == _separator)['value']!;
  }

  String _formatNumber(int num) {
    final style = _numberingStyles.firstWhere((s) => s['id'] == _numberingStyle);
    return style['format']!.replaceAll('{n}', num.toString()) + ' ';
  }

  void _generate() {
    final text = _inputController.text;
    final count = int.tryParse(_countController.text) ?? 0;

    if (text.isEmpty || count <= 0) {
      setState(() => _generatedText = '');
      return;
    }

    final prefix = _prefixController.text;
    final suffix = _suffixController.text;
    final separator = _getSeparator();

    final lines = <String>[];
    for (int i = 0; i < count; i++) {
      final numbering = _addNumbering ? _formatNumber(_startNumber + i) : '';
      lines.add('$numbering$prefix$text$suffix');
    }

    setState(() => _generatedText = lines.join(separator));
  }

  void _copyToClipboard() {
    if (_generatedText.isEmpty) return;
    Clipboard.setData(ClipboardData(text: _generatedText));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('클립보드에 복사되었습니다'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _clear() {
    _inputController.clear();
    _prefixController.clear();
    _suffixController.clear();
    setState(() => _generatedText = '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.repeat,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '텍스트 반복 생성기',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '텍스트를 원하는 횟수만큼 반복 생성합니다',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Options
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // First row: Input text and count
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: _inputController,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                          ),
                          decoration: InputDecoration(
                            labelText: '반복할 텍스트',
                            labelStyle: const TextStyle(color: AppColors.textSecondary),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: AppColors.primary),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 100,
                        child: TextField(
                          controller: _countController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                          ),
                          decoration: InputDecoration(
                            labelText: '반복 횟수',
                            labelStyle: const TextStyle(color: AppColors.textSecondary),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: AppColors.primary),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Second row: Prefix and Suffix
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _prefixController,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                          ),
                          decoration: InputDecoration(
                            labelText: '접두사 (Prefix)',
                            labelStyle: const TextStyle(color: AppColors.textSecondary),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: AppColors.primary),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _suffixController,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                          ),
                          decoration: InputDecoration(
                            labelText: '접미사 (Suffix)',
                            labelStyle: const TextStyle(color: AppColors.textSecondary),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: AppColors.primary),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Separator selection
                  const Text(
                    '구분자',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _separatorOptions.map((option) {
                      final isSelected = _separator == option['id'];
                      return InkWell(
                        onTap: () {
                          setState(() => _separator = option['id']!);
                          _generate();
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected ? AppColors.primary : AppColors.border,
                            ),
                          ),
                          child: Text(
                            option['name']!,
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  // Custom separator input
                  if (_separator == 'custom') ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _customSeparatorController,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        labelText: '사용자 정의 구분자',
                        labelStyle: const TextStyle(color: AppColors.textSecondary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.primary),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),

                  // Numbering options
                  Row(
                    children: [
                      Checkbox(
                        value: _addNumbering,
                        onChanged: (value) {
                          setState(() => _addNumbering = value ?? false);
                          _generate();
                        },
                        activeColor: AppColors.primary,
                      ),
                      const Text(
                        '번호 매기기',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (_addNumbering) ...[
                        const SizedBox(width: 24),
                        const Text(
                          '스타일:',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButton<String>(
                            value: _numberingStyle,
                            dropdownColor: AppColors.cardBackground,
                            underline: const SizedBox(),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                            ),
                            items: _numberingStyles.map((style) {
                              return DropdownMenuItem(
                                value: style['id'],
                                child: Text(style['name']!),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _numberingStyle = value);
                                _generate();
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Text(
                          '시작:',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 60,
                          child: TextField(
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                            ),
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: AppColors.border),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: AppColors.border),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            ),
                            controller: TextEditingController(text: _startNumber.toString()),
                            onChanged: (value) {
                              _startNumber = int.tryParse(value) ?? 1;
                              _generate();
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Output
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Text(
                            '결과',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          if (_generatedText.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '${_generatedText.length} 글자',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: _clear,
                            icon: const Icon(Icons.clear, size: 16),
                            label: const Text('지우기'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.textSecondary,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _copyToClipboard,
                            icon: const Icon(Icons.copy, size: 16),
                            label: const Text('복사'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: SelectableText(
                          _generatedText.isEmpty ? '생성된 텍스트가 여기에 표시됩니다' : _generatedText,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 14,
                            color: _generatedText.isEmpty
                                ? AppColors.textSecondary
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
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
}
