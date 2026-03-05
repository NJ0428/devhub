import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class RegexTesterScreen extends StatefulWidget {
  const RegexTesterScreen({super.key});

  @override
  State<RegexTesterScreen> createState() => _RegexTesterScreenState();
}

class _RegexTesterScreenState extends State<RegexTesterScreen> {
  final TextEditingController _patternController = TextEditingController();
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _replaceController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();

  List<RegExpMatch> _matches = [];
  String? _errorMessage;
  bool _caseSensitive = true;
  bool _multiLine = false;
  bool _dotAll = false;
  bool _showReplace = false;

  @override
  void dispose() {
    _patternController.dispose();
    _textController.dispose();
    _replaceController.dispose();
    super.dispose();
  }

  void _testRegex() {
    final pattern = _patternController.text;
    final text = _textController.text;

    if (pattern.isEmpty) {
      setState(() {
        _matches = [];
        _errorMessage = null;
      });
      return;
    }

    try {
      final regex = RegExp(
        pattern,
        caseSensitive: _caseSensitive,
        multiLine: _multiLine,
        dotAll: _dotAll,
      );

      setState(() {
        _matches = regex.allMatches(text).toList();
        _errorMessage = null;
      });

      if (_matches.isNotEmpty) {
        _db.insertHistory(
          toolType: '분석도구',
          toolName: '정규식 테스터',
          inputData: 'Pattern: $pattern\nText: $text',
          outputData: '${_matches.length}개 매치',
        );
      }
    } catch (e) {
      setState(() {
        _matches = [];
        _errorMessage = '정규식 오류: ${e.toString().replaceAll('FormatException: ', '')}';
      });
    }
  }

  String _getReplacedText() {
    if (_matches.isEmpty || _replaceController.text.isEmpty) return '';

    try {
      final regex = RegExp(
        _patternController.text,
        caseSensitive: _caseSensitive,
        multiLine: _multiLine,
        dotAll: _dotAll,
      );
      return _textController.text.replaceAll(regex, _replaceController.text);
    } catch (e) {
      return '';
    }
  }

  void _copyMatches() {
    final matchTexts = _matches.map((m) => m.group(0)).join('\n');
    Clipboard.setData(ClipboardData(text: matchTexts));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('매치 결과가 복사되었습니다'), duration: Duration(seconds: 2)),
    );
  }

  void _clearAll() {
    setState(() {
      _patternController.clear();
      _textController.clear();
      _replaceController.clear();
      _matches = [];
      _errorMessage = null;
    });
  }

  void _loadSample() {
    _patternController.text = r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b';
    _textController.text = '''연락처 정보:
홍길동: hong@example.com
김철수: kim.chulsoo@company.co.kr
이영희: lee_yh@test.org
잘못된 이메일: invalid@, @nodomain.com''';
    _testRegex();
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
                  if (constraints.maxWidth >= 900) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildInputPanel()),
                        const SizedBox(width: 20),
                        Expanded(child: _buildResultPanel()),
                      ],
                    );
                  } else {
                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          SizedBox(height: 500, child: _buildInputPanel()),
                          const SizedBox(height: 20),
                          SizedBox(height: 400, child: _buildResultPanel()),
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
            color: AppColors.info.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const FaIcon(FontAwesomeIcons.magnifyingGlass, color: AppColors.info, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('정규식 테스터', style: AppTextStyles.heading3),
              Text(
                '정규표현식 패턴을 테스트하고 매칭 결과를 확인하세요',
                style: TextStyle(color: AppColors.textMuted, fontSize: 14),
              ),
            ],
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
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
            child: Row(
              children: [
                const Text('정규식 패턴', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const Spacer(),
                _buildToolButton(icon: FontAwesomeIcons.flask, tooltip: '샘플', onPressed: _loadSample),
                _buildToolButton(icon: FontAwesomeIcons.trashCan, tooltip: '지우기', onPressed: _clearAll),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _patternController,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 14),
              decoration: InputDecoration(
                hintText: '정규식 패턴 입력 (예: \\d+, [a-z]+)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                contentPadding: const EdgeInsets.all(12),
                prefixIcon: const Padding(
                  padding: EdgeInsets.only(left: 12, right: 8),
                  child: Text('/', style: TextStyle(fontFamily: 'monospace', fontSize: 16, color: AppColors.info)),
                ),
                prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                suffixIcon: const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Text('/g', style: TextStyle(fontFamily: 'monospace', fontSize: 16, color: AppColors.info)),
                ),
                suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
              ),
              onChanged: (_) => _testRegex(),
            ),
          ),
          if (_errorMessage != null)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const FaIcon(FontAwesomeIcons.circleExclamation, color: AppColors.danger, size: 14),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_errorMessage!, style: const TextStyle(color: AppColors.danger, fontSize: 12))),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 16,
              children: [
                _buildOptionChip('대소문자 구분', _caseSensitive, (v) {
                  setState(() => _caseSensitive = v);
                  _testRegex();
                }),
                _buildOptionChip('멀티라인', _multiLine, (v) {
                  setState(() => _multiLine = v);
                  _testRegex();
                }),
                _buildOptionChip('DotAll', _dotAll, (v) {
                  setState(() => _dotAll = v);
                  _testRegex();
                }),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
            child: const Text('테스트 문자열', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: TextField(
                controller: _textController,
                maxLines: null,
                expands: true,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                decoration: InputDecoration(
                  hintText: '테스트할 문자열을 입력하세요...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  contentPadding: const EdgeInsets.all(12),
                ),
                onChanged: (_) => _testRegex(),
              ),
            ),
          ),
          // Replace section
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
            child: Column(
              children: [
                Row(
                  children: [
                    Checkbox(
                      value: _showReplace,
                      onChanged: (v) => setState(() => _showReplace = v ?? false),
                      activeColor: AppColors.primary,
                    ),
                    const Text('치환 모드', style: TextStyle(fontSize: 13)),
                  ],
                ),
                if (_showReplace) ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: _replaceController,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                    decoration: InputDecoration(
                      hintText: '치환할 문자열',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultPanel() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
            child: Row(
              children: [
                Text(
                  _showReplace ? '치환 결과' : '매치 결과',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const SizedBox(width: 8),
                if (_matches.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${_matches.length}개 매치',
                      style: const TextStyle(color: AppColors.success, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                const Spacer(),
                if (_matches.isNotEmpty)
                  _buildToolButton(icon: FontAwesomeIcons.copy, tooltip: '복사', onPressed: _copyMatches),
              ],
            ),
          ),
          Expanded(
            child: _matches.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(FontAwesomeIcons.magnifyingGlass, size: 48, color: AppColors.textMuted.withValues(alpha: 0.3)),
                        const SizedBox(height: 16),
                        Text(
                          _patternController.text.isEmpty ? '정규식 패턴을 입력하세요' : '매치되는 항목이 없습니다',
                          style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                        ),
                      ],
                    ),
                  )
                : _showReplace
                    ? SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: SelectableText(
                          _getReplacedText(),
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _matches.length,
                        itemBuilder: (context, index) {
                          final match = _matches[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.info.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        '#${index + 1}',
                                        style: const TextStyle(color: AppColors.info, fontSize: 11, fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '위치: ${match.start}-${match.end}',
                                      style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                SelectableText(
                                  match.group(0) ?? '',
                                  style: const TextStyle(fontFamily: 'monospace', fontSize: 13, color: AppColors.success),
                                ),
                                if (match.groupCount > 0) ...[
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    children: List.generate(match.groupCount, (i) {
                                      final group = match.group(i + 1);
                                      if (group == null) return const SizedBox.shrink();
                                      return Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.secondary.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          'Group ${i + 1}: $group',
                                          style: const TextStyle(fontSize: 11, color: AppColors.secondary),
                                        ),
                                      );
                                    }),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionChip(String label, bool value, Function(bool) onChanged) {
    return FilterChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      selected: value,
      onSelected: onChanged,
      selectedColor: AppColors.primary.withValues(alpha: 0.2),
      checkmarkColor: AppColors.primary,
    );
  }

  Widget _buildToolButton({required IconData icon, required String tooltip, VoidCallback? onPressed}) {
    return Tooltip(
      message: tooltip,
      child: IconButton(icon: FaIcon(icon, size: 14), onPressed: onPressed, color: AppColors.textMuted, splashRadius: 18),
    );
  }
}
