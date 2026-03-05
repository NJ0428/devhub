import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class JsonToXmlScreen extends StatefulWidget {
  const JsonToXmlScreen({super.key});

  @override
  State<JsonToXmlScreen> createState() => _JsonToXmlScreenState();
}

class _JsonToXmlScreenState extends State<JsonToXmlScreen> {
  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _rootNameController = TextEditingController(text: 'root');
  final DatabaseHelper _db = DatabaseHelper();

  String _outputText = '';
  String? _errorMessage;

  @override
  void dispose() {
    _inputController.dispose();
    _rootNameController.dispose();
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
      final json = jsonDecode(input);
      final rootName = _rootNameController.text.trim().isNotEmpty
          ? _rootNameController.text.trim()
          : 'root';

      final buffer = StringBuffer();
      buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
      _jsonToXml(json, rootName, buffer, 0);

      setState(() {
        _outputText = buffer.toString();
        _errorMessage = null;
      });

      // 히스토리 저장
      _db.insertHistory(
        toolType: '변환도구',
        toolName: 'JSON → XML 변환기',
        inputData: input,
        outputData: _outputText,
      );
    } catch (e) {
      setState(() {
        _outputText = '';
        _errorMessage = 'JSON 파싱 오류: ${e.toString()}';
      });
    }
  }

  void _jsonToXml(dynamic json, String tagName, StringBuffer buffer, int indent) {
    final indentStr = '  ' * indent;

    if (json is Map) {
      // @attributes 처리
      final attributes = json['@attributes'];
      final attrStr = attributes != null
          ? (attributes as Map).entries.map((e) => '${e.key}="${e.value}"').join(' ')
          : '';

      final hasAttr = attrStr.isNotEmpty;
      final openTag = hasAttr ? '<$tagName $attrStr>' : '<$tagName>';

      // 텍스트 콘텐츠 처리
      final textContent = json['#text'];

      // 자식 요소 처리 (@attributes, #text 제외)
      final children = Map.from(json)
        ..remove('@attributes')
        ..remove('#text');

      if (children.isEmpty && textContent != null) {
        buffer.writeln('$indentStr$openTag$textContent</$tagName>');
      } else if (children.isEmpty && textContent == null) {
        buffer.writeln('$indentStr$openTag</$tagName>');
      } else {
        buffer.writeln('$indentStr$openTag');
        if (textContent != null) {
          buffer.writeln('$indentStr  $textContent');
        }
        for (final entry in children.entries) {
          _jsonToXml(entry.value, entry.key, buffer, indent + 1);
        }
        buffer.writeln('$indentStr</$tagName>');
      }
    } else if (json is List) {
      for (final item in json) {
        _jsonToXml(item, tagName, buffer, indent);
      }
    } else {
      // 원시 값
      final value = json?.toString() ?? '';
      buffer.writeln('$indentStr<$tagName>$value</$tagName>');
    }
  }

  void _copyToClipboard() {
    if (_outputText.isEmpty) return;

    Clipboard.setData(ClipboardData(text: _outputText));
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
      _outputText = '';
      _errorMessage = null;
    });
  }

  void _loadSampleJson() {
    const sample = '''{
  "bookstore": {
    "book": [
      {
        "@attributes": {
          "category": "fiction"
        },
        "title": {
          "@attributes": {
            "lang": "ko"
          },
          "#text": "해리 포터"
        },
        "author": "J.K. 롤링",
        "year": 1997,
        "price": 29.99
      },
      {
        "@attributes": {
          "category": "children"
        },
        "title": {
          "@attributes": {
            "lang": "ko"
          },
          "#text": "어린 왕자"
        },
        "author": "생텍쥐페리",
        "year": 1943,
        "price": 19.99
      }
    ]
  }
}''';
    _inputController.text = sample;
    _rootNameController.text = 'root';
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
            color: AppColors.info.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const FaIcon(
            FontAwesomeIcons.arrowRightArrowLeft,
            color: AppColors.info,
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'JSON → XML 변환기',
              style: AppTextStyles.heading3,
            ),
            Text(
              'JSON 데이터를 XML 형식으로 변환합니다',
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
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'JSON',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  '입력',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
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
          Expanded(
            child: TextField(
              controller: _inputController,
              maxLines: null,
              expands: true,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
              decoration: const InputDecoration(
                hintText: 'JSON 데이터를 입력하세요...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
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
            child: Column(
              children: [
                Row(
                  children: [
                    const Text(
                      '루트 태그명:',
                      style: TextStyle(fontSize: 13),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _rootNameController,
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'root',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _convert,
                  icon: const FaIcon(FontAwesomeIcons.arrowRight, size: 14),
                  label: const Text('XML로 변환'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.info,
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
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'XML',
                    style: TextStyle(
                      color: AppColors.warning,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  '출력',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const Spacer(),
                _buildToolButton(
                  icon: FontAwesomeIcons.copy,
                  tooltip: '복사',
                  onPressed: _outputText.isNotEmpty ? _copyToClipboard : null,
                ),
              ],
            ),
          ),
          Expanded(
            child: _outputText.isEmpty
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
                          'JSON을 입력하고 변환 버튼을 누르세요',
                          style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: SelectableText(
                      _outputText,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                    ),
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
}
