import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class WhitespaceCleanerScreen extends StatefulWidget {
  const WhitespaceCleanerScreen({super.key});

  @override
  State<WhitespaceCleanerScreen> createState() => _WhitespaceCleanerScreenState();
}

class _WhitespaceCleanerScreenState extends State<WhitespaceCleanerScreen> {
  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _outputController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();

  // Options
  bool _trimLines = true;
  bool _removeEmptyLines = true;
  bool _collapseSpaces = true;
  bool _removeLeadingSpaces = false;
  bool _removeTrailingSpaces = true;
  bool _tabsToSpaces = false;
  int _tabSize = 4;
  bool _spacesToTabs = false;
  bool _removeAllSpaces = false;
  bool _removeAllLineBreaks = false;
  String _lineBreakStyle = 'LF';

  int _inputLines = 0;
  int _outputLines = 0;
  int _inputChars = 0;
  int _outputChars = 0;
  int _removedChars = 0;

  @override
  void initState() {
    super.initState();
    _inputController.addListener(_updateStats);
  }

  @override
  void dispose() {
    _inputController.dispose();
    _outputController.dispose();
    super.dispose();
  }

  void _updateStats() {
    setState(() {
      _inputChars = _inputController.text.length;
      _inputLines = _inputController.text.isEmpty ? 0 : _inputController.text.split('\n').length;
    });
  }

  void _process() {
    String text = _inputController.text;
    if (text.isEmpty) return;

    // Normalize line breaks first
    text = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n');

    List<String> lines = text.split('\n');

    // Process each line
    lines = lines.map((line) {
      String processed = line;

      // Remove all spaces (highest priority)
      if (_removeAllSpaces) {
        processed = processed.replaceAll(RegExp(r'[ \t]'), '');
        return processed;
      }

      // Tabs to spaces
      if (_tabsToSpaces) {
        processed = processed.replaceAll('\t', ' ' * _tabSize);
      }

      // Spaces to tabs
      if (_spacesToTabs) {
        processed = processed.replaceAll(' ' * _tabSize, '\t');
      }

      // Collapse multiple spaces to single space
      if (_collapseSpaces) {
        processed = processed.replaceAll(RegExp(r' {2,}'), ' ');
      }

      // Remove leading spaces
      if (_removeLeadingSpaces) {
        processed = processed.replaceAll(RegExp(r'^[ \t]+'), '');
      }

      // Remove trailing spaces
      if (_removeTrailingSpaces) {
        processed = processed.replaceAll(RegExp(r'[ \t]+$'), '');
      }

      // Trim lines (both leading and trailing)
      if (_trimLines) {
        processed = processed.trim();
      }

      return processed;
    }).toList();

    // Remove empty lines
    if (_removeEmptyLines) {
      lines = lines.where((line) => line.isNotEmpty).toList();
    }

    // Join lines
    String result;
    if (_removeAllLineBreaks) {
      result = lines.join(' ');
      if (_collapseSpaces) {
        result = result.replaceAll(RegExp(r' {2,}'), ' ');
      }
    } else {
      String lineBreak;
      switch (_lineBreakStyle) {
        case 'CRLF':
          lineBreak = '\r\n';
          break;
        case 'CR':
          lineBreak = '\r';
          break;
        default:
          lineBreak = '\n';
      }
      result = lines.join(lineBreak);
    }

    setState(() {
      _outputController.text = result;
      _outputChars = result.length;
      _outputLines = result.isEmpty ? 0 : result.split('\n').length;
      _removedChars = _inputChars - _outputChars;
    });

    _db.insertHistory(
      toolType: '유틸리티',
      toolName: '공백/줄바꿈 정리기',
      inputData: '$_inputChars chars → $_outputChars chars',
      outputData: '$_removedChars chars removed',
    );
  }

  void _copyOutput() {
    if (_outputController.text.isEmpty) return;
    Clipboard.setData(ClipboardData(text: _outputController.text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('복사되었습니다'), duration: Duration(seconds: 2)),
    );
  }

  void _pasteInput() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) {
      _inputController.text = data!.text!;
    }
  }

  void _clearAll() {
    setState(() {
      _inputController.clear();
      _outputController.clear();
      _inputChars = 0;
      _outputChars = 0;
      _inputLines = 0;
      _outputLines = 0;
      _removedChars = 0;
    });
  }

  void _swapText() {
    final temp = _inputController.text;
    _inputController.text = _outputController.text;
    _outputController.text = temp;
    _updateStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth <= 0) return const SizedBox.shrink();
                  if (constraints.maxWidth >= 1000) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: _buildEditorPanel()),
                        const SizedBox(width: 20),
                        SizedBox(width: 280, child: _buildOptionsPanel()),
                      ],
                    );
                  } else {
                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildOptionsPanel(),
                          const SizedBox(height: 20),
                          SizedBox(height: 500, child: _buildEditorPanel()),
                        ],
                      ),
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

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const FaIcon(FontAwesomeIcons.eraser, color: AppColors.warning, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('공백/줄바꿈 정리기', style: AppTextStyles.heading3),
              Text(
                '불필요한 공백, 줄바꿈, 탭 문자를 정리합니다',
                style: TextStyle(color: AppColors.textMuted, fontSize: 14),
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          onPressed: _process,
          icon: const FaIcon(FontAwesomeIcons.wandMagicSparkles, size: 14),
          label: const Text('정리하기'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.warning,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildOptionsPanel() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
              child: const Text('옵션', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Basic options
                  const Text('기본 정리', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.textMuted)),
                  const SizedBox(height: 8),
                  _buildCheckbox('각 줄 앞뒤 공백 제거 (trim)', _trimLines, (v) => setState(() => _trimLines = v!)),
                  _buildCheckbox('빈 줄 제거', _removeEmptyLines, (v) => setState(() => _removeEmptyLines = v!)),
                  _buildCheckbox('연속 공백 → 단일 공백', _collapseSpaces, (v) => setState(() => _collapseSpaces = v!)),

                  const Divider(height: 24),

                  // Advanced options
                  const Text('고급 옵션', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.textMuted)),
                  const SizedBox(height: 8),
                  _buildCheckbox('줄 앞 공백만 제거', _removeLeadingSpaces, (v) => setState(() => _removeLeadingSpaces = v!)),
                  _buildCheckbox('줄 뒤 공백만 제거', _removeTrailingSpaces, (v) => setState(() => _removeTrailingSpaces = v!)),

                  const Divider(height: 24),

                  // Tab options
                  const Text('탭 변환', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.textMuted)),
                  const SizedBox(height: 8),
                  _buildCheckbox('탭 → 공백', _tabsToSpaces, (v) => setState(() {
                    _tabsToSpaces = v!;
                    if (v) _spacesToTabs = false;
                  })),
                  _buildCheckbox('공백 → 탭', _spacesToTabs, (v) => setState(() {
                    _spacesToTabs = v!;
                    if (v) _tabsToSpaces = false;
                  })),
                  if (_tabsToSpaces || _spacesToTabs) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Text('탭 크기: ', style: TextStyle(fontSize: 12)),
                        const SizedBox(width: 8),
                        SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(value: 2, label: Text('2')),
                            ButtonSegment(value: 4, label: Text('4')),
                            ButtonSegment(value: 8, label: Text('8')),
                          ],
                          selected: {_tabSize},
                          onSelectionChanged: (v) => setState(() => _tabSize = v.first),
                          style: const ButtonStyle(visualDensity: VisualDensity.compact),
                        ),
                      ],
                    ),
                  ],

                  const Divider(height: 24),

                  // Extreme options
                  const Text('전체 제거', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.textMuted)),
                  const SizedBox(height: 8),
                  _buildCheckbox('모든 공백 제거', _removeAllSpaces, (v) => setState(() => _removeAllSpaces = v!)),
                  _buildCheckbox('모든 줄바꿈 제거', _removeAllLineBreaks, (v) => setState(() => _removeAllLineBreaks = v!)),

                  const Divider(height: 24),

                  // Line break style
                  const Text('줄바꿈 스타일', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.textMuted)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('LF (\\n)', style: TextStyle(fontSize: 11)),
                        selected: _lineBreakStyle == 'LF',
                        onSelected: (v) => setState(() => _lineBreakStyle = 'LF'),
                        visualDensity: VisualDensity.compact,
                      ),
                      ChoiceChip(
                        label: const Text('CRLF (\\r\\n)', style: TextStyle(fontSize: 11)),
                        selected: _lineBreakStyle == 'CRLF',
                        onSelected: (v) => setState(() => _lineBreakStyle = 'CRLF'),
                        visualDensity: VisualDensity.compact,
                      ),
                      ChoiceChip(
                        label: const Text('CR (\\r)', style: TextStyle(fontSize: 11)),
                        selected: _lineBreakStyle == 'CR',
                        onSelected: (v) => setState(() => _lineBreakStyle = 'CR'),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckbox(String label, bool value, ValueChanged<bool?> onChanged) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: Checkbox(
                value: value,
                onChanged: onChanged,
                visualDensity: VisualDensity.compact,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(label, style: const TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditorPanel() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          // Stats bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                _buildStat('입력', '$_inputChars자', '$_inputLines줄'),
                const SizedBox(width: 20),
                _buildStat('출력', '$_outputChars자', '$_outputLines줄'),
                if (_removedChars > 0) ...[
                  const SizedBox(width: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '-$_removedChars자 제거됨',
                      style: const TextStyle(fontSize: 11, color: AppColors.success, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
                const Spacer(),
                IconButton(
                  icon: const FaIcon(FontAwesomeIcons.arrowsRotate, size: 14),
                  onPressed: _swapText,
                  tooltip: '입출력 교환',
                  color: AppColors.textMuted,
                ),
                IconButton(
                  icon: const FaIcon(FontAwesomeIcons.trashCan, size: 14),
                  onPressed: _clearAll,
                  tooltip: '초기화',
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
          // Editors
          Expanded(
            child: Row(
              children: [
                // Input
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: const BoxDecoration(
                          border: Border(bottom: BorderSide(color: AppColors.border)),
                        ),
                        child: Row(
                          children: [
                            const Text('입력', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                            const Spacer(),
                            IconButton(
                              icon: const FaIcon(FontAwesomeIcons.paste, size: 12),
                              onPressed: _pasteInput,
                              tooltip: '붙여넣기',
                              color: AppColors.textMuted,
                              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _inputController,
                          maxLines: null,
                          expands: true,
                          textAlignVertical: TextAlignVertical.top,
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 13, height: 1.5),
                          decoration: const InputDecoration(
                            hintText: '정리할 텍스트를 입력하세요...',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.all(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Divider
                Container(
                  width: 1,
                  color: AppColors.border,
                ),
                // Output
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: const BoxDecoration(
                          border: Border(bottom: BorderSide(color: AppColors.border)),
                        ),
                        child: Row(
                          children: [
                            const Text('출력', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                            const Spacer(),
                            IconButton(
                              icon: const FaIcon(FontAwesomeIcons.copy, size: 12),
                              onPressed: _copyOutput,
                              tooltip: '복사',
                              color: AppColors.textMuted,
                              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _outputController,
                          maxLines: null,
                          expands: true,
                          readOnly: true,
                          textAlignVertical: TextAlignVertical.top,
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 13, height: 1.5),
                          decoration: const InputDecoration(
                            hintText: '정리된 결과가 여기에 표시됩니다',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.all(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value1, String value2) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label: ', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
        Text(value1, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        Text(' / ', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
        Text(value2, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
