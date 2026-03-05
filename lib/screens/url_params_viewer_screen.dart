import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class UrlParamsViewerScreen extends StatefulWidget {
  const UrlParamsViewerScreen({super.key});

  @override
  State<UrlParamsViewerScreen> createState() => _UrlParamsViewerScreenState();
}

class _UrlParamsViewerScreenState extends State<UrlParamsViewerScreen> {
  final TextEditingController _inputController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();

  Map<String, dynamic> _urlInfo = {};
  List<MapEntry<String, String>> _params = [];
  String? _errorMessage;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _parse() {
    final input = _inputController.text.trim();
    if (input.isEmpty) {
      setState(() {
        _urlInfo = {};
        _params = [];
        _errorMessage = null;
      });
      return;
    }

    try {
      final uri = Uri.parse(input);

      // URL 정보 추출
      final info = <String, dynamic>{
        'scheme': uri.scheme,
        'host': uri.host,
        'port': uri.hasPort ? uri.port.toString() : '',
        'path': uri.path,
        'fragment': uri.fragment,
      };

      // 쿼리 파라미터 추출
      final params = <MapEntry<String, String>>[];
      uri.queryParameters.forEach((key, value) {
        params.add(MapEntry(key, value));
      });

      // queryParametersAll로 중복 파라미터 처리
      uri.queryParametersAll.forEach((key, values) {
        if (values.length > 1) {
          // 중복 파라미터가 있는 경우 기존 항목 제거 후 다시 추가
          params.removeWhere((e) => e.key == key);
          for (var value in values) {
            params.add(MapEntry(key, value));
          }
        }
      });

      setState(() {
        _urlInfo = info;
        _params = params;
        _errorMessage = null;
      });

      // 히스토리 저장
      _db.insertHistory(
        toolType: '분석도구',
        toolName: 'URL 파라미터 뷰어',
        inputData: input,
        outputData: params.map((e) => '${e.key}=${e.value}').join('&'),
      );
    } catch (e) {
      setState(() {
        _urlInfo = {};
        _params = [];
        _errorMessage = 'URL 파싱 오류: 올바른 URL 형식이 아닙니다';
      });
    }
  }

  void _copyToClipboard() {
    if (_params.isEmpty) return;

    final text = _params.map((e) => '${e.key}=${e.value}').join('\n');
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('클립보드에 복사되었습니다'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _copyAsJson() {
    if (_params.isEmpty) return;

    final map = <String, dynamic>{};
    for (var param in _params) {
      if (map.containsKey(param.key)) {
        if (map[param.key] is List) {
          (map[param.key] as List).add(param.value);
        } else {
          map[param.key] = [map[param.key], param.value];
        }
      } else {
        map[param.key] = param.value;
      }
    }

    final json = '{\n${map.entries.map((e) {
      if (e.value is List) {
        return '  "${e.key}": [${(e.value as List).map((v) => '"$v"').join(', ')}]';
      }
      return '  "${e.key}": "${e.value}"';
    }).join(',\n')}\n}';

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
      _urlInfo = {};
      _params = [];
      _errorMessage = null;
    });
  }

  void _loadSample() {
    _inputController.text = 'https://api.example.com/search?q=한글검색&category=tech&page=1&limit=20&sort=date&order=desc&tags=flutter&tags=dart';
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
                          SizedBox(height: 300, child: _buildInputPanel()),
                          const SizedBox(height: 20),
                          SizedBox(height: 450, child: _buildOutputPanel()),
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
          child: const FaIcon(
            FontAwesomeIcons.link,
            color: AppColors.warning,
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('URL 파라미터 뷰어', style: AppTextStyles.heading3),
            Text(
              'URL의 쿼리 파라미터를 분석하여 표시합니다',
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
                  'URL 입력',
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
                hintText: 'URL을 입력하세요...\n예: https://example.com?key=value',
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
              label: const Text('분석'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.warning,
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
                  '파라미터 (${_params.length}개)',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const Spacer(),
                _buildToolButton(
                  icon: FontAwesomeIcons.copy,
                  tooltip: '복사',
                  onPressed: _params.isNotEmpty ? _copyToClipboard : null,
                ),
                _buildToolButton(
                  icon: FontAwesomeIcons.code,
                  tooltip: 'JSON으로 복사',
                  onPressed: _params.isNotEmpty ? _copyAsJson : null,
                ),
              ],
            ),
          ),
          Expanded(
            child: _urlInfo.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(
                          FontAwesomeIcons.magnifyingGlass,
                          size: 48,
                          color: AppColors.textMuted.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '분석 결과가 여기에 표시됩니다',
                          style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // URL 정보 섹션
                      _buildUrlInfoSection(),
                      const SizedBox(height: 16),
                      // 파라미터 섹션
                      if (_params.isNotEmpty) ...[
                        const Text(
                          '쿼리 파라미터',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ..._params.map((param) => _buildParamItem(param)),
                      ] else
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            '쿼리 파라미터가 없습니다',
                            style: TextStyle(color: AppColors.textMuted),
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildUrlInfoSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'URL 구성 요소',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          _buildInfoRow('프로토콜', _urlInfo['scheme'] ?? '-'),
          _buildInfoRow('호스트', _urlInfo['host'] ?? '-'),
          if (_urlInfo['port']?.isNotEmpty ?? false)
            _buildInfoRow('포트', _urlInfo['port']),
          _buildInfoRow('경로', _urlInfo['path']?.isNotEmpty == true ? _urlInfo['path'] : '/'),
          if (_urlInfo['fragment']?.isNotEmpty ?? false)
            _buildInfoRow('프래그먼트', '#${_urlInfo['fragment']}'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParamItem(MapEntry<String, String> param) {
    final decodedValue = Uri.decodeComponent(param.value);
    final isEncoded = decodedValue != param.value;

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  param.key,
                  style: const TextStyle(
                    color: AppColors.warning,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SelectableText(
                  param.value,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ),
              IconButton(
                icon: const FaIcon(FontAwesomeIcons.copy, size: 12),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: param.value));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${param.key} 값이 복사되었습니다'),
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
          if (isEncoded) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const FaIcon(FontAwesomeIcons.arrowRight,
                    size: 10, color: AppColors.textMuted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '디코딩: $decodedValue',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.success,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ),
          ],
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
