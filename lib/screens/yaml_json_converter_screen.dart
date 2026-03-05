import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';
import '../theme/app_theme.dart';

class YamlJsonConverterScreen extends StatefulWidget {
  const YamlJsonConverterScreen({super.key});

  @override
  State<YamlJsonConverterScreen> createState() => _YamlJsonConverterScreenState();
}

class _YamlJsonConverterScreenState extends State<YamlJsonConverterScreen> {
  final TextEditingController _inputController = TextEditingController();
  String _output = '';
  String _error = '';
  String _mode = 'yaml_to_json'; // yaml_to_json, json_to_yaml
  int _indentSize = 2;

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

  void _convert() {
    final input = _inputController.text.trim();
    if (input.isEmpty) {
      setState(() {
        _output = '';
        _error = '';
      });
      return;
    }

    try {
      if (_mode == 'yaml_to_json') {
        _yamlToJson(input);
      } else {
        _jsonToYaml(input);
      }
    } catch (e) {
      setState(() {
        _output = '';
        _error = e.toString();
      });
    }
  }

  void _yamlToJson(String yaml) {
    final dynamic parsed = loadYaml(yaml);
    final jsonOutput = const JsonEncoder.withIndent('  ').convert(_convertYamlNode(parsed));
    setState(() {
      _output = jsonOutput;
      _error = '';
    });
  }

  dynamic _convertYamlNode(dynamic node) {
    if (node is YamlMap) {
      return Map<String, dynamic>.fromEntries(
        node.entries.map((e) => MapEntry(e.key.toString(), _convertYamlNode(e.value))),
      );
    } else if (node is YamlList) {
      return node.map((e) => _convertYamlNode(e)).toList();
    } else {
      return node;
    }
  }

  void _jsonToYaml(String jsonStr) {
    final dynamic parsed = json.decode(jsonStr);
    final yamlOutput = _toYaml(parsed, 0);
    setState(() {
      _output = yamlOutput.trim();
      _error = '';
    });
  }

  String _toYaml(dynamic node, int indent) {
    final indentStr = ' ' * (indent * _indentSize);
    final nextIndentStr = ' ' * ((indent + 1) * _indentSize);

    if (node == null) {
      return 'null';
    } else if (node is Map) {
      if (node.isEmpty) return '{}';
      final buffer = StringBuffer();
      if (indent > 0) buffer.writeln();
      node.forEach((key, value) {
        if (value is Map || value is List) {
          if ((value is Map && value.isEmpty) || (value is List && value.isEmpty)) {
            buffer.writeln('$indentStr$key: ${value is Map ? '{}' : '[]'}');
          } else {
            buffer.write('$indentStr$key:');
            buffer.write(_toYaml(value, indent + 1));
          }
        } else {
          buffer.writeln('$indentStr$key: ${_formatYamlValue(value)}');
        }
      });
      return buffer.toString();
    } else if (node is List) {
      if (node.isEmpty) return '[]';
      final buffer = StringBuffer();
      buffer.writeln();
      for (final item in node) {
        if (item is Map || item is List) {
          if ((item is Map && item.isEmpty) || (item is List && item.isEmpty)) {
            buffer.writeln('$indentStr- ${item is Map ? '{}' : '[]'}');
          } else if (item is Map) {
            buffer.write('$indentStr-');
            final mapContent = _toYaml(item, indent + 1);
            final lines = mapContent.trim().split('\n');
            if (lines.isNotEmpty) {
              buffer.writeln(' ${lines[0].trim()}');
              for (int i = 1; i < lines.length; i++) {
                buffer.writeln('$nextIndentStr${lines[i].trim()}');
              }
            }
          } else {
            buffer.write('$indentStr-');
            buffer.write(_toYaml(item, indent + 1));
          }
        } else {
          buffer.writeln('$indentStr- ${_formatYamlValue(item)}');
        }
      }
      return buffer.toString();
    } else {
      return _formatYamlValue(node);
    }
  }

  String _formatYamlValue(dynamic value) {
    if (value == null) return 'null';
    if (value is bool) return value.toString();
    if (value is num) return value.toString();
    if (value is String) {
      if (value.isEmpty) return '""';
      if (value.contains('\n')) {
        return '|\n${value.split('\n').map((line) => '  $line').join('\n')}';
      }
      if (_needsQuoting(value)) {
        return '"${_escapeString(value)}"';
      }
      return value;
    }
    return value.toString();
  }

  bool _needsQuoting(String value) {
    if (value.isEmpty) return true;
    if (value == 'true' || value == 'false' || value == 'null') return true;
    if (value == 'yes' || value == 'no' || value == 'on' || value == 'off') return true;
    if (double.tryParse(value) != null) return true;
    if (value.startsWith(' ') || value.endsWith(' ')) return true;
    if (value.contains(':') || value.contains('#') || value.contains('{') ||
        value.contains('}') || value.contains('[') || value.contains(']') ||
        value.contains(',') || value.contains('&') || value.contains('*') ||
        value.contains('?') || value.contains('|') || value.contains('>') ||
        value.contains("'") || value.contains('"') || value.contains('%') ||
        value.contains('@') || value.contains('`')) {
      return true;
    }
    return false;
  }

  String _escapeString(String value) {
    return value
        .replaceAll('\\', '\\\\')
        .replaceAll('"', '\\"')
        .replaceAll('\n', '\\n')
        .replaceAll('\r', '\\r')
        .replaceAll('\t', '\\t');
  }

  void _autoDetectAndConvert() {
    final input = _inputController.text.trim();
    if (input.isEmpty) return;

    // Try to detect format
    if (input.startsWith('{') || input.startsWith('[')) {
      // Likely JSON
      setState(() => _mode = 'json_to_yaml');
    } else {
      // Likely YAML
      setState(() => _mode = 'yaml_to_json');
    }
    _convert();
  }

  void _swapInputOutput() {
    if (_output.isEmpty) return;

    setState(() {
      _inputController.text = _output;
      _mode = _mode == 'yaml_to_json' ? 'json_to_yaml' : 'yaml_to_json';
    });
  }

  void _copyToClipboard() {
    if (_output.isEmpty) return;
    Clipboard.setData(ClipboardData(text: _output));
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
    setState(() {
      _output = '';
      _error = '';
    });
  }

  void _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) {
      _inputController.text = data!.text!;
      _autoDetectAndConvert();
    }
  }

  void _loadSampleYaml() {
    _inputController.text = '''name: my-project
version: 1.0.0
description: A sample project

dependencies:
  flutter: ^3.0.0
  http: ^0.13.0

dev_dependencies:
  test: ^1.20.0

environment:
  sdk: ">=2.19.0 <4.0.0"

scripts:
  build: flutter build
  test: flutter test

authors:
  - name: John Doe
    email: john@example.com
  - name: Jane Smith
    email: jane@example.com

features:
  - authentication
  - database
  - api

settings:
  debug: true
  maxRetries: 3
  timeout: 30.5''';
    setState(() => _mode = 'yaml_to_json');
    _convert();
  }

  void _loadSampleJson() {
    _inputController.text = '''{
  "name": "my-project",
  "version": "1.0.0",
  "description": "A sample project",
  "dependencies": {
    "flutter": "^3.0.0",
    "http": "^0.13.0"
  },
  "dev_dependencies": {
    "test": "^1.20.0"
  },
  "environment": {
    "sdk": ">=2.19.0 <4.0.0"
  },
  "scripts": {
    "build": "flutter build",
    "test": "flutter test"
  },
  "authors": [
    {
      "name": "John Doe",
      "email": "john@example.com"
    },
    {
      "name": "Jane Smith",
      "email": "jane@example.com"
    }
  ],
  "features": ["authentication", "database", "api"],
  "settings": {
    "debug": true,
    "maxRetries": 3,
    "timeout": 30.5
  }
}''';
    setState(() => _mode = 'json_to_yaml');
    _convert();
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
                    Icons.swap_horiz,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'YAML ↔ JSON 변환',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'YAML과 JSON 형식을 상호 변환합니다',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Mode Selection & Actions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  // Mode toggle
                  _buildModeButton(
                    'YAML → JSON',
                    'yaml_to_json',
                    Icons.arrow_forward,
                  ),
                  const SizedBox(width: 8),
                  _buildModeButton(
                    'JSON → YAML',
                    'json_to_yaml',
                    Icons.arrow_forward,
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    onPressed: _swapInputOutput,
                    icon: const Icon(Icons.swap_vert),
                    tooltip: '입력/출력 교체',
                    color: AppColors.textSecondary,
                  ),
                  const Spacer(),
                  // Sample buttons
                  TextButton.icon(
                    onPressed: _loadSampleYaml,
                    icon: const Icon(Icons.description, size: 16),
                    label: const Text('YAML 예시'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _loadSampleJson,
                    icon: const Icon(Icons.data_object, size: 16),
                    label: const Text('JSON 예시'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                    ),
                  ),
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

  Widget _buildModeButton(String label, String mode, IconData icon) {
    final isSelected = _mode == mode;
    return InkWell(
      onTap: () {
        setState(() => _mode = mode);
        _convert();
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputPanel() {
    final inputLabel = _mode == 'yaml_to_json' ? 'YAML' : 'JSON';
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
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    inputLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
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
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: _mode == 'yaml_to_json'
                    ? 'YAML을 입력하세요...\n\nname: my-app\nversion: 1.0.0'
                    : 'JSON을 입력하세요...\n\n{\n  "name": "my-app",\n  "version": "1.0.0"\n}',
                hintStyle: const TextStyle(color: AppColors.textSecondary),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutputPanel() {
    final outputLabel = _mode == 'yaml_to_json' ? 'JSON' : 'YAML';
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _error.isNotEmpty ? Colors.red.shade400 : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _error.isNotEmpty
                        ? Colors.red.withValues(alpha: 0.1)
                        : Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    outputLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _error.isNotEmpty ? Colors.red : Colors.green,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _error.isNotEmpty ? '오류' : '결과',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _error.isNotEmpty ? Colors.red : AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                if (_output.isNotEmpty)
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
                _error.isNotEmpty
                    ? _error
                    : (_output.isEmpty ? '변환된 결과가 여기에 표시됩니다' : _output),
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  color: _error.isNotEmpty
                      ? Colors.red
                      : (_output.isEmpty ? AppColors.textSecondary : AppColors.textPrimary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
