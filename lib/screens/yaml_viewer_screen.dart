import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:yaml/yaml.dart';
import '../theme/app_theme.dart';
import '../widgets/json_tree_viewer.dart';
import '../database/database_helper.dart';

class YamlViewerScreen extends StatefulWidget {
  const YamlViewerScreen({super.key});

  @override
  State<YamlViewerScreen> createState() => _YamlViewerScreenState();
}

class _YamlViewerScreenState extends State<YamlViewerScreen> {
  final TextEditingController _inputController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();

  dynamic _parsedYaml;
  String? _errorMessage;
  bool _isTreeView = true;
  bool _showAsJson = false;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  dynamic _convertYamlToJson(dynamic yaml) {
    if (yaml is YamlMap) {
      return yaml.map((key, value) => MapEntry(key.toString(), _convertYamlToJson(value)));
    } else if (yaml is YamlList) {
      return yaml.map((item) => _convertYamlToJson(item)).toList();
    }
    return yaml;
  }

  void _parseYaml() {
    final input = _inputController.text.trim();
    if (input.isEmpty) {
      setState(() {
        _parsedYaml = null;
        _errorMessage = null;
      });
      return;
    }

    try {
      final yaml = loadYaml(input);
      final converted = _convertYamlToJson(yaml);
      setState(() {
        _parsedYaml = converted;
        _errorMessage = null;
      });

      _db.insertHistory(
        toolType: '기본도구',
        toolName: 'YAML 뷰어',
        inputData: input,
        outputData: const JsonEncoder.withIndent('  ').convert(converted),
      );
    } catch (e) {
      setState(() {
        _parsedYaml = null;
        _errorMessage = 'YAML 파싱 오류: ${e.toString()}';
      });
    }
  }

  void _convertToJson() {
    if (_parsedYaml == null) return;

    final json = const JsonEncoder.withIndent('  ').convert(_parsedYaml);
    Clipboard.setData(ClipboardData(text: json));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('JSON으로 변환하여 클립보드에 복사되었습니다'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _copyToClipboard() {
    Clipboard.setData(ClipboardData(text: _inputController.text));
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
      _parsedYaml = null;
      _errorMessage = null;
    });
  }

  void _loadSampleYaml() {
    const sample = '''name: DevHub
version: 1.0.0
description: 개발자 도구 모음

features:
  - JSON 뷰어
  - YAML 뷰어
  - XML 변환기

author:
  name: 개발자
  email: dev@example.com

settings:
  theme: dark
  language: ko
  notifications:
    email: true
    push: false

database:
  host: localhost
  port: 5432
  name: devhub_db''';
    _inputController.text = sample;
    _parseYaml();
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
            FontAwesomeIcons.fileLines,
            color: AppColors.primary,
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'YAML 뷰어',
              style: AppTextStyles.heading3,
            ),
            Text(
              'YAML 데이터를 파싱하고 구조화하여 확인하세요',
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
                  onPressed: _loadSampleYaml,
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
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
              ),
              decoration: const InputDecoration(
                hintText: 'YAML 데이터를 입력하세요...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
              onChanged: (_) => _parseYaml(),
            ),
          ),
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
                    onPressed: _parseYaml,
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
                    onPressed: _parsedYaml != null ? _convertToJson : null,
                    icon: const FaIcon(FontAwesomeIcons.fileCode, size: 14),
                    label: const Text('JSON 변환'),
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
                        isSelected: _isTreeView && !_showAsJson,
                        onPressed: () => setState(() {
                          _isTreeView = true;
                          _showAsJson = false;
                        }),
                      ),
                      _buildViewToggle(
                        icon: FontAwesomeIcons.code,
                        tooltip: 'JSON 뷰',
                        isSelected: _showAsJson,
                        onPressed: () => setState(() {
                          _isTreeView = false;
                          _showAsJson = true;
                        }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildToolButton(
                  icon: FontAwesomeIcons.copy,
                  tooltip: '복사',
                  onPressed: _parsedYaml != null ? _copyToClipboard : null,
                ),
              ],
            ),
          ),
          Expanded(
            child: _parsedYaml == null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(
                          FontAwesomeIcons.fileLines,
                          size: 48,
                          color: AppColors.textMuted.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'YAML 데이터를 입력하면\n결과가 여기에 표시됩니다',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : _showAsJson
                    ? SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: SelectableText(
                          const JsonEncoder.withIndent('  ').convert(_parsedYaml),
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 13,
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: JsonTreeViewer(data: _parsedYaml),
                      ),
          ),
          if (_parsedYaml != null)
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
                    '유효한 YAML',
                    AppColors.success,
                  ),
                  const SizedBox(width: 8),
                  _buildStatusChip(
                    _getYamlStats(),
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

  String _getYamlStats() {
    if (_parsedYaml == null) return '';

    if (_parsedYaml is Map) {
      return '객체: ${(_parsedYaml as Map).length}개 키';
    } else if (_parsedYaml is List) {
      return '배열: ${(_parsedYaml as List).length}개 항목';
    } else {
      return '원시 값';
    }
  }
}
