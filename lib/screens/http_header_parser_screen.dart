import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class HttpHeaderParserScreen extends StatefulWidget {
  const HttpHeaderParserScreen({super.key});

  @override
  State<HttpHeaderParserScreen> createState() => _HttpHeaderParserScreenState();
}

class _HttpHeaderParserScreenState extends State<HttpHeaderParserScreen> {
  final TextEditingController _inputController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();

  List<MapEntry<String, String>> _parsedHeaders = [];
  String? _errorMessage;
  String? _requestLine;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _parse() {
    final input = _inputController.text.trim();
    if (input.isEmpty) {
      setState(() {
        _parsedHeaders = [];
        _errorMessage = null;
        _requestLine = null;
      });
      return;
    }

    try {
      final lines = input.split(RegExp(r'\r?\n'));
      final headers = <MapEntry<String, String>>[];
      String? requestLine;

      for (int i = 0; i < lines.length; i++) {
        final line = lines[i].trim();
        if (line.isEmpty) continue;

        // 첫 번째 줄이 HTTP 요청/응답 라인인지 확인
        if (i == 0 && (line.startsWith('HTTP/') ||
            line.startsWith('GET ') ||
            line.startsWith('POST ') ||
            line.startsWith('PUT ') ||
            line.startsWith('DELETE ') ||
            line.startsWith('PATCH ') ||
            line.startsWith('HEAD ') ||
            line.startsWith('OPTIONS '))) {
          requestLine = line;
          continue;
        }

        // 헤더 파싱 (Key: Value 형식)
        final colonIndex = line.indexOf(':');
        if (colonIndex > 0) {
          final key = line.substring(0, colonIndex).trim();
          final value = line.substring(colonIndex + 1).trim();
          headers.add(MapEntry(key, value));
        }
      }

      setState(() {
        _parsedHeaders = headers;
        _requestLine = requestLine;
        _errorMessage = null;
      });

      // 히스토리 저장
      if (headers.isNotEmpty) {
        _db.insertHistory(
          toolType: '분석도구',
          toolName: 'HTTP 헤더 파서',
          inputData: input,
          outputData: headers.map((e) => '${e.key}: ${e.value}').join('\n'),
        );
      }
    } catch (e) {
      setState(() {
        _parsedHeaders = [];
        _errorMessage = '파싱 오류: ${e.toString()}';
      });
    }
  }

  void _copyToClipboard() {
    if (_parsedHeaders.isEmpty) return;

    final text = _parsedHeaders.map((e) => '${e.key}: ${e.value}').join('\n');
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('클립보드에 복사되었습니다'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _copyAsJson() {
    if (_parsedHeaders.isEmpty) return;

    final map = {for (var e in _parsedHeaders) e.key: e.value};
    final json = '{\n${map.entries.map((e) => '  "${e.key}": "${e.value}"').join(',\n')}\n}';
    Clipboard.setData(ClipboardData(text: json));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('JSON 형식으로 복사되었습니다'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _clearAll() {
    setState(() {
      _inputController.clear();
      _parsedHeaders = [];
      _errorMessage = null;
      _requestLine = null;
    });
  }

  void _loadSample() {
    _inputController.text = '''GET /api/users HTTP/1.1
Host: api.example.com
Accept: application/json
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9
Content-Type: application/json; charset=utf-8
User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64)
Cache-Control: no-cache
Accept-Language: ko-KR,ko;q=0.9,en-US;q=0.8
X-Request-ID: 550e8400-e29b-41d4-a716-446655440000''';
    _parse();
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
                          SizedBox(height: 350, child: _buildInputPanel()),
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
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const FaIcon(
            FontAwesomeIcons.server,
            color: AppColors.primary,
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('HTTP 헤더 파서', style: AppTextStyles.heading3),
            Text(
              'HTTP 헤더를 파싱하여 키-값 형태로 분석합니다',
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                const Text(
                  'HTTP 헤더 입력',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const Spacer(),
                _buildToolButton(
                  icon: FontAwesomeIcons.flask,
                  tooltip: '샘플 데이터',
                  onPressed: _loadSample,
                ),
                _buildToolButton(
                  icon: FontAwesomeIcons.trashCan,
                  tooltip: '지우기',
                  onPressed: _clearAll,
                ),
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
                hintText: 'HTTP 헤더를 붙여넣기 하세요...\n예: Content-Type: application/json',
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
              onChanged: (_) => _parse(),
            ),
          ),
          if (_errorMessage != null)
            Container(
              padding: const EdgeInsets.all(12),
              color: AppColors.danger.withValues(alpha: 0.1),
              child: Row(
                children: [
                  const FaIcon(FontAwesomeIcons.circleExclamation,
                      color: AppColors.danger, size: 14),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: AppColors.danger, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: ElevatedButton.icon(
              onPressed: _parse,
              icon: const FaIcon(FontAwesomeIcons.magnifyingGlass, size: 14),
              label: const Text('파싱'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                minimumSize: const Size(double.infinity, 44),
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Text(
                  '파싱 결과 (${_parsedHeaders.length}개)',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const Spacer(),
                _buildToolButton(
                  icon: FontAwesomeIcons.copy,
                  tooltip: '복사',
                  onPressed: _parsedHeaders.isNotEmpty ? _copyToClipboard : null,
                ),
                _buildToolButton(
                  icon: FontAwesomeIcons.code,
                  tooltip: 'JSON으로 복사',
                  onPressed: _parsedHeaders.isNotEmpty ? _copyAsJson : null,
                ),
              ],
            ),
          ),
          Expanded(
            child: _parsedHeaders.isEmpty && _requestLine == null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(
                          FontAwesomeIcons.listCheck,
                          size: 48,
                          color: AppColors.textMuted.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '파싱된 헤더가 여기에 표시됩니다',
                          style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (_requestLine != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.info.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const FaIcon(FontAwesomeIcons.globe,
                                  size: 14, color: AppColors.info),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _requestLine!,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      ..._parsedHeaders.map((header) => _buildHeaderItem(header)),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderItem(MapEntry<String, String> header) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              header.key,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 12,
                fontFamily: 'monospace',
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SelectableText(
              header.value,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
              ),
            ),
          ),
          IconButton(
            icon: const FaIcon(FontAwesomeIcons.copy, size: 12),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: header.value));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${header.key} 값이 복사되었습니다'),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
            tooltip: '값 복사',
            iconSize: 12,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
            color: AppColors.textMuted,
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
}
