import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class LineSortScreen extends StatefulWidget {
  const LineSortScreen({super.key});

  @override
  State<LineSortScreen> createState() => _LineSortScreenState();
}

class _LineSortScreenState extends State<LineSortScreen> {
  final TextEditingController _inputController = TextEditingController();
  String _processedText = '';

  // Sort options
  String _sortType = 'none';
  bool _caseSensitive = false;
  bool _reverseOrder = false;

  // Filter options
  bool _removeDuplicates = false;
  bool _removeEmptyLines = false;
  bool _trimLines = false;

  // Stats
  int _originalLineCount = 0;
  int _processedLineCount = 0;
  int _removedDuplicates = 0;

  final List<Map<String, dynamic>> _sortOptions = [
    {'id': 'none', 'name': '정렬 안함', 'icon': Icons.remove},
    {'id': 'alpha', 'name': '알파벳순', 'icon': Icons.sort_by_alpha},
    {'id': 'numeric', 'name': '숫자순', 'icon': Icons.pin},
    {'id': 'length', 'name': '길이순', 'icon': Icons.straighten},
    {'id': 'random', 'name': '무작위', 'icon': Icons.shuffle},
  ];

  @override
  void initState() {
    super.initState();
    _inputController.addListener(_process);
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _process() {
    final text = _inputController.text;
    if (text.isEmpty) {
      setState(() {
        _processedText = '';
        _originalLineCount = 0;
        _processedLineCount = 0;
        _removedDuplicates = 0;
      });
      return;
    }

    List<String> lines = text.split('\n');
    _originalLineCount = lines.length;

    // Trim lines
    if (_trimLines) {
      lines = lines.map((line) => line.trim()).toList();
    }

    // Remove empty lines
    if (_removeEmptyLines) {
      lines = lines.where((line) => line.isNotEmpty).toList();
    }

    // Remove duplicates
    int beforeDedup = lines.length;
    if (_removeDuplicates) {
      if (_caseSensitive) {
        lines = lines.toSet().toList();
      } else {
        final seen = <String>{};
        lines = lines.where((line) {
          final key = line.toLowerCase();
          if (seen.contains(key)) return false;
          seen.add(key);
          return true;
        }).toList();
      }
    }
    _removedDuplicates = beforeDedup - lines.length;

    // Sort
    switch (_sortType) {
      case 'alpha':
        if (_caseSensitive) {
          lines.sort();
        } else {
          lines.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
        }
        break;
      case 'numeric':
        lines.sort((a, b) {
          final numA = _extractNumber(a);
          final numB = _extractNumber(b);
          return numA.compareTo(numB);
        });
        break;
      case 'length':
        lines.sort((a, b) => a.length.compareTo(b.length));
        break;
      case 'random':
        lines.shuffle(Random());
        break;
    }

    // Reverse
    if (_reverseOrder && _sortType != 'random') {
      lines = lines.reversed.toList();
    }

    _processedLineCount = lines.length;
    setState(() => _processedText = lines.join('\n'));
  }

  double _extractNumber(String text) {
    final match = RegExp(r'-?\d+\.?\d*').firstMatch(text);
    if (match != null) {
      return double.tryParse(match.group(0)!) ?? 0;
    }
    return 0;
  }

  void _copyToClipboard() {
    if (_processedText.isEmpty) return;
    Clipboard.setData(ClipboardData(text: _processedText));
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
  }

  void _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) {
      _inputController.text = data!.text!;
    }
  }

  void _applyToInput() {
    if (_processedText.isNotEmpty) {
      _inputController.text = _processedText;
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
                    Icons.sort,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '줄 정렬/중복 제거',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '텍스트 줄을 정렬하고 중복을 제거합니다',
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
                  // Sort options
                  Row(
                    children: [
                      const Text(
                        '정렬',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _sortOptions.map((option) {
                            final isSelected = _sortType == option['id'];
                            return InkWell(
                              onTap: () {
                                setState(() => _sortType = option['id']);
                                _process();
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
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      option['icon'],
                                      size: 16,
                                      color: isSelected ? Colors.white : AppColors.textSecondary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      option['name'],
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isSelected ? Colors.white : AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: AppColors.border),
                  const SizedBox(height: 12),

                  // Filter and other options
                  Wrap(
                    spacing: 24,
                    runSpacing: 12,
                    children: [
                      _buildCheckbox('중복 제거', _removeDuplicates, (v) {
                        setState(() => _removeDuplicates = v ?? false);
                        _process();
                      }),
                      _buildCheckbox('빈 줄 제거', _removeEmptyLines, (v) {
                        setState(() => _removeEmptyLines = v ?? false);
                        _process();
                      }),
                      _buildCheckbox('앞뒤 공백 제거', _trimLines, (v) {
                        setState(() => _trimLines = v ?? false);
                        _process();
                      }),
                      _buildCheckbox('역순', _reverseOrder, (v) {
                        setState(() => _reverseOrder = v ?? false);
                        _process();
                      }),
                      _buildCheckbox('대소문자 구분', _caseSensitive, (v) {
                        setState(() => _caseSensitive = v ?? false);
                        _process();
                      }),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Stats
            if (_originalLineCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    _buildStat('원본', '$_originalLineCount줄'),
                    const SizedBox(width: 24),
                    _buildStat('결과', '$_processedLineCount줄'),
                    if (_removedDuplicates > 0) ...[
                      const SizedBox(width: 24),
                      _buildStat('중복 제거', '$_removedDuplicates줄'),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 16),

            // Input/Output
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

  Widget _buildCheckbox(String label, bool value, void Function(bool?) onChanged) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: Checkbox(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildStat(String label, String value) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      ],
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
                hintText: '각 줄에 텍스트를 입력하세요...\n\n예시:\n사과\n바나나\n사과\n오렌지\n바나나',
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
                const Text(
                  '결과',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _applyToInput,
                  icon: const Icon(Icons.arrow_back, size: 16),
                  label: const Text('입력에 적용'),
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
                _processedText.isEmpty ? '처리된 결과가 여기에 표시됩니다' : _processedText,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 14,
                  color: _processedText.isEmpty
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
