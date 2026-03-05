import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class StringCalculatorScreen extends StatefulWidget {
  const StringCalculatorScreen({super.key});

  @override
  State<StringCalculatorScreen> createState() => _StringCalculatorScreenState();
}

class _StringCalculatorScreenState extends State<StringCalculatorScreen> {
  final TextEditingController _inputController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();

  Map<String, dynamic> _stats = {};

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _calculate() {
    final text = _inputController.text;

    if (text.isEmpty) {
      setState(() => _stats = {});
      return;
    }

    // Character count
    final charCount = text.length;
    final charCountNoSpaces = text.replaceAll(' ', '').length;

    // Word count
    final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final wordCount = words.length;

    // Line count
    final lines = text.split('\n');
    final lineCount = lines.length;
    final nonEmptyLineCount = lines.where((l) => l.trim().isNotEmpty).length;

    // Sentence count (rough estimate)
    final sentenceCount = RegExp(r'[.!?]+').allMatches(text).length;

    // Paragraph count
    final paragraphCount = text.split(RegExp(r'\n\s*\n')).where((p) => p.trim().isNotEmpty).length;

    // Byte count
    final byteCount = utf8.encode(text).length;

    // Character types
    final letters = RegExp(r'[a-zA-Z가-힣ㄱ-ㅎㅏ-ㅣ]').allMatches(text).length;
    final digits = RegExp(r'\d').allMatches(text).length;
    final spaces = RegExp(r'\s').allMatches(text).length;
    final specialChars = charCount - letters - digits - spaces;

    // Korean/English
    final koreanChars = RegExp(r'[가-힣ㄱ-ㅎㅏ-ㅣ]').allMatches(text).length;
    final englishChars = RegExp(r'[a-zA-Z]').allMatches(text).length;

    setState(() {
      _stats = {
        '문자 수': charCount,
        '문자 수 (공백 제외)': charCountNoSpaces,
        '단어 수': wordCount,
        '줄 수': lineCount,
        '줄 수 (비어있지 않은)': nonEmptyLineCount,
        '문장 수': sentenceCount,
        '문단 수': paragraphCount,
        '바이트': byteCount,
        '글자': letters,
        '숫자': digits,
        '공백': spaces,
        '특수문자': specialChars,
        '한글': koreanChars,
        '영문': englishChars,
      };
    });

    _db.insertHistory(
      toolType: '유틸리티',
      toolName: '문자열 계산기',
      inputData: text.substring(0, text.length > 50 ? 50 : text.length),
      outputData: '문자: $charCount, 단어: $wordCount, 바이트: $byteCount',
    );
  }

  void _clearAll() {
    setState(() {
      _inputController.clear();
      _stats = {};
    });
  }

  void _loadSample() {
    _inputController.text = '''안녕하세요! DevHub입니다.

이것은 문자열 계산기 테스트 문장입니다. Hello, World!
여러 줄의 텍스트를 입력하면 다양한 통계를 확인할 수 있습니다.

숫자도 포함됩니다: 12345
특수문자: @#\$%^&*''';
    _calculate();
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
                        SizedBox(width: 350, child: _buildStatsPanel()),
                      ],
                    );
                  } else {
                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          SizedBox(height: 300, child: _buildInputPanel()),
                          const SizedBox(height: 20),
                          _buildStatsPanel(),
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
          child: const FaIcon(FontAwesomeIcons.rulerHorizontal, color: AppColors.warning, size: 24),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('문자열 계산기', style: AppTextStyles.heading3),
            Text(
              '문자열 길이, 바이트 수, 단어 수 등을 계산합니다',
              style: TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
          ],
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
                const Text('입력', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const Spacer(),
                _buildToolButton(icon: FontAwesomeIcons.flask, tooltip: '샘플', onPressed: _loadSample),
                _buildToolButton(icon: FontAwesomeIcons.trashCan, tooltip: '지우기', onPressed: _clearAll),
              ],
            ),
          ),
          Expanded(
            child: TextField(
              controller: _inputController,
              maxLines: null,
              expands: true,
              style: const TextStyle(fontSize: 14, height: 1.5),
              decoration: const InputDecoration(
                hintText: '분석할 텍스트를 입력하세요...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
              onChanged: (_) => _calculate(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsPanel() {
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
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
            child: const Text('통계', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          ),
          if (_stats.isEmpty)
            Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FaIcon(FontAwesomeIcons.rulerHorizontal, size: 48, color: AppColors.textMuted.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  Text('텍스트를 입력하면\n통계가 표시됩니다', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  _buildStatSection('기본 정보', [
                    _buildStatRow('문자 수', _stats['문자 수']),
                    _buildStatRow('문자 수 (공백 제외)', _stats['문자 수 (공백 제외)']),
                    _buildStatRow('바이트', _stats['바이트']),
                  ]),
                  const SizedBox(height: 12),
                  _buildStatSection('텍스트 구조', [
                    _buildStatRow('단어 수', _stats['단어 수']),
                    _buildStatRow('줄 수', _stats['줄 수']),
                    _buildStatRow('문장 수', _stats['문장 수']),
                    _buildStatRow('문단 수', _stats['문단 수']),
                  ]),
                  const SizedBox(height: 12),
                  _buildStatSection('문자 유형', [
                    _buildStatRow('글자', _stats['글자']),
                    _buildStatRow('숫자', _stats['숫자']),
                    _buildStatRow('공백', _stats['공백']),
                    _buildStatRow('특수문자', _stats['특수문자']),
                  ]),
                  const SizedBox(height: 12),
                  _buildStatSection('언어', [
                    _buildStatRow('한글', _stats['한글']),
                    _buildStatRow('영문', _stats['영문']),
                  ]),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatSection(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13)),
          Text(
            _formatNumber(value),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, fontFamily: 'monospace'),
          ),
        ],
      ),
    );
  }

  String _formatNumber(dynamic value) {
    if (value is int) {
      return value.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (match) => '${match[1]},',
      );
    }
    return value.toString();
  }

  Widget _buildToolButton({required IconData icon, required String tooltip, VoidCallback? onPressed}) {
    return Tooltip(
      message: tooltip,
      child: IconButton(icon: FaIcon(icon, size: 14), onPressed: onPressed, color: AppColors.textMuted, splashRadius: 18),
    );
  }
}
