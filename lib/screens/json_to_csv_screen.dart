import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class JsonToCsvScreen extends StatefulWidget {
  const JsonToCsvScreen({super.key});

  @override
  State<JsonToCsvScreen> createState() => _JsonToCsvScreenState();
}

class _JsonToCsvScreenState extends State<JsonToCsvScreen> {
  final TextEditingController _inputController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();

  String _outputText = '';
  String? _errorMessage;
  String _delimiter = ',';
  bool _includeHeader = true;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _convert() {
    final input = _inputController.text.trim();
    if (input.isEmpty) {
      setState(() {
        _outputText = '';
        _errorMessage = null;
      });
      return;
    }

    try {
      final decoded = jsonDecode(input);

      if (decoded is! List) {
        setState(() {
          _errorMessage = 'JSON 배열이 필요합니다';
          _outputText = '';
        });
        return;
      }

      if (decoded.isEmpty) {
        setState(() {
          _outputText = '';
          _errorMessage = null;
        });
        return;
      }

      // Collect all keys
      Set<String> allKeys = {};
      for (var item in decoded) {
        if (item is Map) {
          allKeys.addAll(item.keys.map((k) => k.toString()));
        }
      }

      final keys = allKeys.toList();
      StringBuffer csv = StringBuffer();

      // Header
      if (_includeHeader) {
        csv.writeln(keys.map((k) => _escapeValue(k)).join(_delimiter));
      }

      // Rows
      for (var item in decoded) {
        if (item is Map) {
          final values = keys.map((key) {
            final value = item[key];
            return _escapeValue(value?.toString() ?? '');
          });
          csv.writeln(values.join(_delimiter));
        }
      }

      setState(() {
        _outputText = csv.toString().trim();
        _errorMessage = null;
      });

      _db.insertHistory(
        toolType: '변환도구',
        toolName: 'JSON → CSV 변환',
        inputData: input,
        outputData: _outputText,
      );
    } catch (e) {
      setState(() {
        _errorMessage = 'JSON 파싱 오류: $e';
        _outputText = '';
      });
    }
  }

  String _escapeValue(String value) {
    if (value.contains(_delimiter) || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  void _copyToClipboard() {
    if (_outputText.isEmpty) return;
    Clipboard.setData(ClipboardData(text: _outputText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('클립보드에 복사되었습니다'), duration: Duration(seconds: 2)),
    );
  }

  void _clearAll() {
    setState(() {
      _inputController.clear();
      _outputText = '';
      _errorMessage = null;
    });
  }

  void _loadSample() {
    _inputController.text = '''[
  {"이름": "홍길동", "나이": 30, "도시": "서울", "활성": true},
  {"이름": "김철수", "나이": 25, "도시": "부산", "활성": false},
  {"이름": "이영희", "나이": 28, "도시": "대구", "활성": true}
]''';
    _convert();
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
                        Expanded(child: _buildOutputPanel()),
                      ],
                    );
                  } else {
                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          SizedBox(height: 400, child: _buildInputPanel()),
                          const SizedBox(height: 20),
                          SizedBox(height: 400, child: _buildOutputPanel()),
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
            color: AppColors.success.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const FaIcon(FontAwesomeIcons.fileCsv, color: AppColors.success, size: 24),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('JSON → CSV 변환', style: AppTextStyles.heading3),
            Text(
              'JSON 배열을 CSV 형식으로 변환합니다',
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
                const Text('JSON 입력', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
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
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
              decoration: const InputDecoration(
                hintText: 'JSON 배열을 입력하세요...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
              onChanged: (_) => _convert(),
            ),
          ),
          if (_errorMessage != null)
            Container(
              padding: const EdgeInsets.all(12),
              color: AppColors.danger.withValues(alpha: 0.1),
              child: Row(
                children: [
                  const FaIcon(FontAwesomeIcons.circleExclamation, color: AppColors.danger, size: 14),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_errorMessage!, style: const TextStyle(color: AppColors.danger, fontSize: 12))),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Text('구분자:', style: TextStyle(fontSize: 13)),
                          const SizedBox(width: 8),
                          DropdownButton<String>(
                            value: _delimiter,
                            items: const [
                              DropdownMenuItem(value: ',', child: Text('쉼표 (,)')),
                              DropdownMenuItem(value: '\t', child: Text('탭')),
                              DropdownMenuItem(value: ';', child: Text('세미콜론 (;)')),
                              DropdownMenuItem(value: '|', child: Text('파이프 (|)')),
                            ],
                            onChanged: (value) {
                              setState(() => _delimiter = value ?? ',');
                              _convert();
                            },
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Checkbox(
                          value: _includeHeader,
                          onChanged: (value) {
                            setState(() => _includeHeader = value ?? true);
                            _convert();
                          },
                          activeColor: AppColors.primary,
                        ),
                        const Text('헤더 포함', style: TextStyle(fontSize: 13)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: _convert,
                  icon: const FaIcon(FontAwesomeIcons.arrowRightArrowLeft, size: 14),
                  label: const Text('변환'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    minimumSize: const Size(double.infinity, 44),
                  ),
                ),
              ],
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
                const Text('CSV 결과', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const Spacer(),
                _buildToolButton(icon: FontAwesomeIcons.copy, tooltip: '복사', onPressed: _outputText.isNotEmpty ? _copyToClipboard : null),
              ],
            ),
          ),
          Expanded(
            child: _outputText.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(FontAwesomeIcons.fileCsv, size: 48, color: AppColors.textMuted.withValues(alpha: 0.3)),
                        const SizedBox(height: 16),
                        Text('CSV 결과가 여기에 표시됩니다', style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: SelectableText(_outputText, style: const TextStyle(fontFamily: 'monospace', fontSize: 13)),
                  ),
          ),
          if (_outputText.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
              child: Text(
                '${_outputText.split('\n').length} 행',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildToolButton({required IconData icon, required String tooltip, VoidCallback? onPressed}) {
    return Tooltip(
      message: tooltip,
      child: IconButton(icon: FaIcon(icon, size: 14), onPressed: onPressed, color: AppColors.textMuted, splashRadius: 18),
    );
  }
}
