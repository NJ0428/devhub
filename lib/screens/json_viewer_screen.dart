import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../widgets/json_tree_viewer.dart';
import '../database/database_helper.dart';

class JsonViewerScreen extends StatefulWidget {
  const JsonViewerScreen({super.key});

  @override
  State<JsonViewerScreen> createState() => _JsonViewerScreenState();
}

class _JsonViewerScreenState extends State<JsonViewerScreen> {
  final TextEditingController _inputController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();

  dynamic _parsedJson;
  String? _errorMessage;
  bool _isFormatted = true;
  bool _isTreeView = true;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _parseJson() {
    final input = _inputController.text.trim();
    if (input.isEmpty) {
      setState(() {
        _parsedJson = null;
        _errorMessage = null;
      });
      return;
    }

    try {
      final decoded = jsonDecode(input);
      setState(() {
        _parsedJson = decoded;
        _errorMessage = null;
      });

      // 히스토리에 저장
      _db.insertHistory(
        toolType: '기본도구',
        toolName: 'JSON 뷰어',
        inputData: input,
        outputData: _isFormatted
            ? const JsonEncoder.withIndent('  ').convert(decoded)
            : jsonEncode(decoded),
      );
    } catch (e) {
      setState(() {
        _parsedJson = null;
        _errorMessage = 'JSON 파싱 오류: ${e.toString()}';
      });
    }
  }

  void _formatJson() {
    if (_parsedJson == null) return;

    final formatted = const JsonEncoder.withIndent('  ').convert(_parsedJson);
    _inputController.text = formatted;
    setState(() {
      _isFormatted = true;
    });
  }

  void _minifyJson() {
    if (_parsedJson == null) return;

    final minified = jsonEncode(_parsedJson);
    _inputController.text = minified;
    setState(() {
      _isFormatted = false;
    });
  }

  void _copyToClipboard() {
    if (_parsedJson == null) return;

    final text = _isFormatted
        ? const JsonEncoder.withIndent('  ').convert(_parsedJson)
        : jsonEncode(_parsedJson);

    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('클립보드에 복사되었습니다'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _clearAll() {
    setState(() {
      _inputController.clear();
      _parsedJson = null;
      _errorMessage = null;
    });
  }

  void _loadSampleJson() {
    const sample = '''
{
  "name": "DevHub",
  "version": "1.0.0",
  "description": "개발자 도구 모음",
  "features": [
    "JSON 뷰어",
    "XML 변환기",
    "URL 인코딩"
  ],
  "author": {
    "name": "개발자",
    "email": "dev@example.com"
  },
  "isActive": true,
  "count": 42
}''';
    _inputController.text = sample;
    _parseJson();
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
                          SizedBox(
                            height: 400,
                            child: _buildInputPanel(),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 400,
                            child: _buildOutputPanel(),
                          ),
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
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const FaIcon(
            FontAwesomeIcons.code,
            color: AppColors.primary,
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'JSON 뷰어',
              style: AppTextStyles.heading3,
            ),
            Text(
              'JSON 데이터를 보기 쉽게 포맷팅하고 트리 구조로 확인하세요',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 14,
              ),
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
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 툴바
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.border),
              ),
            ),
            child: Row(
              children: [
                const Text(
                  '입력',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                _buildToolButton(
                  icon: FontAwesomeIcons.flask,
                  tooltip: '샘플 데이터',
                  onPressed: _loadSampleJson,
                ),
                _buildToolButton(
                  icon: FontAwesomeIcons.trashCan,
                  tooltip: '지우기',
                  onPressed: _clearAll,
                ),
              ],
            ),
          ),
          // 입력 영역
          Expanded(
            child: TextField(
              controller: _inputController,
              maxLines: null,
              expands: true,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
              ),
              decoration: const InputDecoration(
                hintText: 'JSON 데이터를 입력하세요...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
              onChanged: (_) => _parseJson(),
            ),
          ),
          // 에러 메시지
          if (_errorMessage != null)
            Container(
              padding: const EdgeInsets.all(12),
              color: AppColors.danger.withValues(alpha: 0.1),
              child: Row(
                children: [
                  const FaIcon(
                    FontAwesomeIcons.circleExclamation,
                    color: AppColors.danger,
                    size: 14,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          // 하단 버튼
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.border),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _parseJson,
                    icon: const FaIcon(FontAwesomeIcons.play, size: 14),
                    label: const Text('파싱'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _parsedJson != null ? _formatJson : null,
                    icon: const FaIcon(FontAwesomeIcons.alignLeft, size: 14),
                    label: const Text('포맷'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _parsedJson != null ? _minifyJson : null,
                    icon: const FaIcon(FontAwesomeIcons.compress, size: 14),
                    label: const Text('압축'),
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
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 툴바
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.border),
              ),
            ),
            child: Row(
              children: [
                const Text(
                  '출력',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                // 뷰 전환 토글
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      _buildViewToggle(
                        icon: FontAwesomeIcons.sitemap,
                        tooltip: '트리 뷰',
                        isSelected: _isTreeView,
                        onPressed: () => setState(() => _isTreeView = true),
                      ),
                      _buildViewToggle(
                        icon: FontAwesomeIcons.code,
                        tooltip: '코드 뷰',
                        isSelected: !_isTreeView,
                        onPressed: () => setState(() => _isTreeView = false),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildToolButton(
                  icon: FontAwesomeIcons.copy,
                  tooltip: '복사',
                  onPressed: _parsedJson != null ? _copyToClipboard : null,
                ),
              ],
            ),
          ),
          // 출력 영역
          Expanded(
            child: _parsedJson == null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(
                          FontAwesomeIcons.fileCode,
                          size: 48,
                          color: AppColors.textMuted.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'JSON 데이터를 입력하면\n결과가 여기에 표시됩니다',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : _isTreeView
                    ? SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: JsonTreeViewer(data: _parsedJson),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: SelectableText(
                          const JsonEncoder.withIndent('  ').convert(_parsedJson),
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 13,
                          ),
                        ),
                      ),
          ),
          // 상태 바
          if (_parsedJson != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.border),
                ),
              ),
              child: Row(
                children: [
                  _buildStatusChip(
                    '유효한 JSON',
                    AppColors.success,
                  ),
                  const SizedBox(width: 8),
                  _buildStatusChip(
                    _getJsonStats(),
                    AppColors.info,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildToolButton({
    required IconData icon,
    required String tooltip,
    VoidCallback? onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: IconButton(
        icon: FaIcon(icon, size: 14),
        onPressed: onPressed,
        color: AppColors.textMuted,
        splashRadius: 18,
      ),
    );
  }

  Widget _buildViewToggle({
    required IconData icon,
    required String tooltip,
    required bool isSelected,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: FaIcon(
            icon,
            size: 12,
            color: isSelected ? Colors.white : AppColors.textMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  String _getJsonStats() {
    if (_parsedJson == null) return '';

    if (_parsedJson is Map) {
      return '객체: ${(_parsedJson as Map).length}개 키';
    } else if (_parsedJson is List) {
      return '배열: ${(_parsedJson as List).length}개 항목';
    } else {
      return '원시 값';
    }
  }
}
