import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class CaseConverterScreen extends StatefulWidget {
  const CaseConverterScreen({super.key});

  @override
  State<CaseConverterScreen> createState() => _CaseConverterScreenState();
}

class _CaseConverterScreenState extends State<CaseConverterScreen> {
  final TextEditingController _inputController = TextEditingController();
  String _convertedText = '';
  String _selectedCase = 'UPPERCASE';

  final List<Map<String, String>> _caseTypes = [
    {'id': 'UPPERCASE', 'name': 'UPPERCASE', 'example': 'HELLO WORLD'},
    {'id': 'lowercase', 'name': 'lowercase', 'example': 'hello world'},
    {'id': 'Title Case', 'name': 'Title Case', 'example': 'Hello World'},
    {'id': 'Sentence case', 'name': 'Sentence case', 'example': 'Hello world'},
    {'id': 'camelCase', 'name': 'camelCase', 'example': 'helloWorld'},
    {'id': 'PascalCase', 'name': 'PascalCase', 'example': 'HelloWorld'},
    {'id': 'snake_case', 'name': 'snake_case', 'example': 'hello_world'},
    {'id': 'SCREAMING_SNAKE_CASE', 'name': 'SCREAMING_SNAKE_CASE', 'example': 'HELLO_WORLD'},
    {'id': 'kebab-case', 'name': 'kebab-case', 'example': 'hello-world'},
    {'id': 'COBOL-CASE', 'name': 'COBOL-CASE', 'example': 'HELLO-WORLD'},
    {'id': 'dot.case', 'name': 'dot.case', 'example': 'hello.world'},
    {'id': 'path/case', 'name': 'path/case', 'example': 'hello/world'},
    {'id': 'aLtErNaTiNg', 'name': 'aLtErNaTiNg CaSe', 'example': 'hElLo WoRlD'},
    {'id': 'iNVERSE', 'name': 'iNVERSE cASE', 'example': 'hELLO wORLD'},
  ];

  @override
  void initState() {
    super.initState();
    _inputController.addListener(_convert);
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  List<String> _splitIntoWords(String text) {
    // Handle various separators and case boundaries
    String normalized = text
        .replaceAll(RegExp(r'[-_./\\]'), ' ')
        .replaceAll(RegExp(r'([a-z])([A-Z])'), r'$1 $2')
        .replaceAll(RegExp(r'([A-Z]+)([A-Z][a-z])'), r'$1 $2');

    return normalized
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
  }

  String _toUpperCase(String text) => text.toUpperCase();

  String _toLowerCase(String text) => text.toLowerCase();

  String _toTitleCase(String text) {
    return text.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  String _toSentenceCase(String text) {
    if (text.isEmpty) return text;

    return text.split(RegExp(r'(?<=[.!?]\s)')).map((sentence) {
      sentence = sentence.trimLeft();
      if (sentence.isEmpty) return sentence;
      return sentence[0].toUpperCase() + sentence.substring(1).toLowerCase();
    }).join(' ');
  }

  String _toCamelCase(String text) {
    final words = _splitIntoWords(text);
    if (words.isEmpty) return '';

    return words.asMap().entries.map((entry) {
      final word = entry.value.toLowerCase();
      if (entry.key == 0) return word;
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1);
    }).join('');
  }

  String _toPascalCase(String text) {
    final words = _splitIntoWords(text);
    return words.map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join('');
  }

  String _toSnakeCase(String text) {
    final words = _splitIntoWords(text);
    return words.map((word) => word.toLowerCase()).join('_');
  }

  String _toScreamingSnakeCase(String text) {
    final words = _splitIntoWords(text);
    return words.map((word) => word.toUpperCase()).join('_');
  }

  String _toKebabCase(String text) {
    final words = _splitIntoWords(text);
    return words.map((word) => word.toLowerCase()).join('-');
  }

  String _toCobolCase(String text) {
    final words = _splitIntoWords(text);
    return words.map((word) => word.toUpperCase()).join('-');
  }

  String _toDotCase(String text) {
    final words = _splitIntoWords(text);
    return words.map((word) => word.toLowerCase()).join('.');
  }

  String _toPathCase(String text) {
    final words = _splitIntoWords(text);
    return words.map((word) => word.toLowerCase()).join('/');
  }

  String _toAlternatingCase(String text) {
    final buffer = StringBuffer();
    bool upper = false;
    for (int i = 0; i < text.length; i++) {
      final char = text[i];
      if (char.contains(RegExp(r'[a-zA-Z]'))) {
        buffer.write(upper ? char.toUpperCase() : char.toLowerCase());
        upper = !upper;
      } else {
        buffer.write(char);
      }
    }
    return buffer.toString();
  }

  String _toInverseCase(String text) {
    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      final char = text[i];
      if (char == char.toUpperCase()) {
        buffer.write(char.toLowerCase());
      } else {
        buffer.write(char.toUpperCase());
      }
    }
    return buffer.toString();
  }

  void _convert() {
    final text = _inputController.text;
    if (text.isEmpty) {
      setState(() => _convertedText = '');
      return;
    }

    String result;
    switch (_selectedCase) {
      case 'UPPERCASE':
        result = _toUpperCase(text);
        break;
      case 'lowercase':
        result = _toLowerCase(text);
        break;
      case 'Title Case':
        result = _toTitleCase(text);
        break;
      case 'Sentence case':
        result = _toSentenceCase(text);
        break;
      case 'camelCase':
        result = _toCamelCase(text);
        break;
      case 'PascalCase':
        result = _toPascalCase(text);
        break;
      case 'snake_case':
        result = _toSnakeCase(text);
        break;
      case 'SCREAMING_SNAKE_CASE':
        result = _toScreamingSnakeCase(text);
        break;
      case 'kebab-case':
        result = _toKebabCase(text);
        break;
      case 'COBOL-CASE':
        result = _toCobolCase(text);
        break;
      case 'dot.case':
        result = _toDotCase(text);
        break;
      case 'path/case':
        result = _toPathCase(text);
        break;
      case 'aLtErNaTiNg':
        result = _toAlternatingCase(text);
        break;
      case 'iNVERSE':
        result = _toInverseCase(text);
        break;
      default:
        result = text;
    }

    setState(() => _convertedText = result);
  }

  void _copyToClipboard() {
    if (_convertedText.isEmpty) return;
    Clipboard.setData(ClipboardData(text: _convertedText));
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
    setState(() => _convertedText = '');
  }

  void _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) {
      _inputController.text = data!.text!;
    }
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
                    Icons.text_fields,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '대소문자 변환기',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '텍스트를 다양한 케이스 형식으로 변환합니다',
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

            // Case Type Selector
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
                  const Text(
                    '변환 형식 선택',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _caseTypes.map((caseType) {
                      final isSelected = _selectedCase == caseType['id'];
                      return InkWell(
                        onTap: () {
                          setState(() => _selectedCase = caseType['id']!);
                          _convert();
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                caseType['name']!,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                caseType['example']!,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: isSelected
                                      ? Colors.white70
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Input/Output Area
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 800;

                  if (isWide) {
                    return Row(
                      children: [
                        Expanded(child: _buildInputPanel()),
                        const SizedBox(width: 16),
                        Expanded(child: _buildOutputPanel()),
                      ],
                    );
                  } else {
                    return Column(
                      children: [
                        Expanded(child: _buildInputPanel()),
                        const SizedBox(height: 16),
                        Expanded(child: _buildOutputPanel()),
                      ],
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputPanel() {
    return Container(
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
                  '입력',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _pasteFromClipboard,
                  icon: const Icon(Icons.paste, size: 16),
                  label: const Text('붙여넣기'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                  ),
                ),
                TextButton.icon(
                  onPressed: _clear,
                  icon: const Icon(Icons.clear, size: 16),
                  label: const Text('지우기'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          Expanded(
            child: TextField(
              controller: _inputController,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
              decoration: const InputDecoration(
                hintText: '변환할 텍스트를 입력하세요...',
                hintStyle: TextStyle(color: AppColors.textSecondary),
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutputPanel() {
    return Container(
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
                Text(
                  '결과 ($_selectedCase)',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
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
                _convertedText.isEmpty ? '변환된 결과가 여기에 표시됩니다' : _convertedText,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 14,
                  color: _convertedText.isEmpty
                      ? AppColors.textSecondary
                      : AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
