import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';

class JsonSchemaScreen extends StatefulWidget {
  const JsonSchemaScreen({super.key});

  @override
  State<JsonSchemaScreen> createState() => _JsonSchemaScreenState();
}

class _JsonSchemaScreenState extends State<JsonSchemaScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _jsonInputController = TextEditingController();
  String _generatedSchema = '';
  String _errorMessage = '';

  // 스키마 옵션
  String _schemaVersion = 'draft-07';
  bool _includeExamples = true;
  bool _includeDescriptions = false;
  bool _markAllRequired = false;
  bool _includeAdditionalProperties = true;

  final List<String> _schemaVersions = [
    'draft-04',
    'draft-06',
    'draft-07',
    '2019-09',
    '2020-12',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _jsonInputController.dispose();
    super.dispose();
  }

  void _generateSchema() {
    if (_jsonInputController.text.trim().isEmpty) {
      setState(() {
        _errorMessage = 'JSON을 입력하세요';
        _generatedSchema = '';
      });
      return;
    }

    try {
      final json = jsonDecode(_jsonInputController.text);
      final schema = _buildSchema(json);

      setState(() {
        _generatedSchema = const JsonEncoder.withIndent('  ').convert(schema);
        _errorMessage = '';
      });
    } catch (e) {
      setState(() {
        _errorMessage = '유효하지 않은 JSON: $e';
        _generatedSchema = '';
      });
    }
  }

  Map<String, dynamic> _buildSchema(dynamic value, {String? key}) {
    Map<String, dynamic> schema = {};

    // 스키마 버전 (루트에만)
    if (key == null) {
      schema['\$schema'] = _getSchemaUri();
    }

    if (value == null) {
      schema['type'] = 'null';
    } else if (value is bool) {
      schema['type'] = 'boolean';
      if (_includeExamples) {
        schema['examples'] = [value];
      }
    } else if (value is int) {
      schema['type'] = 'integer';
      if (_includeExamples) {
        schema['examples'] = [value];
      }
    } else if (value is double) {
      schema['type'] = 'number';
      if (_includeExamples) {
        schema['examples'] = [value];
      }
    } else if (value is String) {
      schema['type'] = 'string';
      if (_includeExamples) {
        schema['examples'] = [value];
      }
      // 특수 포맷 감지
      final format = _detectFormat(value);
      if (format != null) {
        schema['format'] = format;
      }
    } else if (value is List) {
      schema['type'] = 'array';
      if (value.isNotEmpty) {
        // 첫 번째 요소로 items 스키마 생성
        schema['items'] = _buildSchema(value.first, key: 'item');
      }
      if (_includeExamples && value.isNotEmpty) {
        schema['examples'] = [value];
      }
    } else if (value is Map) {
      schema['type'] = 'object';

      Map<String, dynamic> properties = {};
      List<String> required = [];

      value.forEach((k, v) {
        properties[k] = _buildSchema(v, key: k);
        if (_markAllRequired || v != null) {
          required.add(k);
        }
      });

      schema['properties'] = properties;

      if (_markAllRequired && required.isNotEmpty) {
        schema['required'] = required;
      }

      if (!_includeAdditionalProperties) {
        schema['additionalProperties'] = false;
      }
    }

    if (_includeDescriptions && key != null) {
      schema['description'] = 'Description for $key';
    }

    return schema;
  }

  String _getSchemaUri() {
    switch (_schemaVersion) {
      case 'draft-04':
        return 'http://json-schema.org/draft-04/schema#';
      case 'draft-06':
        return 'http://json-schema.org/draft-06/schema#';
      case 'draft-07':
        return 'http://json-schema.org/draft-07/schema#';
      case '2019-09':
        return 'https://json-schema.org/draft/2019-09/schema';
      case '2020-12':
        return 'https://json-schema.org/draft/2020-12/schema';
      default:
        return 'http://json-schema.org/draft-07/schema#';
    }
  }

  String? _detectFormat(String value) {
    // 이메일
    if (RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$').hasMatch(value)) {
      return 'email';
    }
    // URI
    if (RegExp(r'^https?://').hasMatch(value)) {
      return 'uri';
    }
    // UUID
    if (RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$', caseSensitive: false).hasMatch(value)) {
      return 'uuid';
    }
    // ISO 날짜-시간
    if (RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}').hasMatch(value)) {
      return 'date-time';
    }
    // ISO 날짜
    if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
      return 'date';
    }
    // 시간
    if (RegExp(r'^\d{2}:\d{2}:\d{2}$').hasMatch(value)) {
      return 'time';
    }
    // IPv4
    if (RegExp(r'^\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}$').hasMatch(value)) {
      return 'ipv4';
    }
    return null;
  }

  void _loadSampleJson() {
    const sample = '''{
  "id": 1,
  "name": "John Doe",
  "email": "john@example.com",
  "age": 30,
  "isActive": true,
  "balance": 1500.50,
  "createdAt": "2024-01-15T10:30:00Z",
  "tags": ["developer", "flutter"],
  "address": {
    "street": "123 Main St",
    "city": "Seoul",
    "zipCode": "12345"
  },
  "orders": [
    {
      "orderId": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
      "total": 99.99,
      "items": ["item1", "item2"]
    }
  ]
}''';

    setState(() {
      _jsonInputController.text = sample;
    });
  }

  void _copySchema() {
    if (_generatedSchema.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: _generatedSchema));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('스키마가 클립보드에 복사되었습니다')),
      );
    }
  }

  void _clearAll() {
    setState(() {
      _jsonInputController.clear();
      _generatedSchema = '';
      _errorMessage = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1024;

    return Container(
      color: AppColors.background,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 헤더
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const FaIcon(
                    FontAwesomeIcons.fileCode,
                    color: Colors.orange,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'JSON Schema 생성기',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'JSON 데이터에서 JSON Schema를 자동 생성합니다',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 옵션 패널
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '스키마 옵션',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 24,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      // 스키마 버전
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('스키마 버전:', style: TextStyle(color: AppColors.textSecondary)),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 120,
                            child: DropdownButtonFormField<String>(
                              value: _schemaVersion,
                              decoration: InputDecoration(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                filled: true,
                                fillColor: AppColors.background,
                              ),
                              items: _schemaVersions.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                              onChanged: (v) => setState(() => _schemaVersion = v!),
                            ),
                          ),
                        ],
                      ),
                      _buildCheckbox('예시 포함', _includeExamples, (v) => setState(() => _includeExamples = v ?? false)),
                      _buildCheckbox('설명 포함', _includeDescriptions, (v) => setState(() => _includeDescriptions = v ?? false)),
                      _buildCheckbox('모든 필드 필수', _markAllRequired, (v) => setState(() => _markAllRequired = v ?? false)),
                      _buildCheckbox('추가 속성 허용', _includeAdditionalProperties, (v) => setState(() => _includeAdditionalProperties = v ?? false)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 메인 콘텐츠
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildInputSection()),
                  const SizedBox(width: 24),
                  Expanded(child: _buildOutputSection()),
                ],
              )
            else
              Column(
                children: [
                  _buildInputSection(),
                  const SizedBox(height: 24),
                  _buildOutputSection(),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckbox(String label, bool value, ValueChanged<bool?> onChanged) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Checkbox(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.orange,
        ),
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildInputSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'JSON 입력',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: _loadSampleJson,
                    icon: const FaIcon(FontAwesomeIcons.flask, size: 14),
                    label: const Text('샘플'),
                    style: TextButton.styleFrom(foregroundColor: Colors.orange),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: _clearAll,
                    icon: const FaIcon(FontAwesomeIcons.trash, size: 14),
                    label: const Text('초기화'),
                    style: TextButton.styleFrom(foregroundColor: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _jsonInputController,
            maxLines: 18,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: '{\n  "key": "value"\n}',
              hintStyle: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.5)),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
          if (_errorMessage.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const FaIcon(FontAwesomeIcons.circleExclamation, size: 14, color: Colors.red),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage,
                      style: const TextStyle(color: Colors.red, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _generateSchema,
              icon: const FaIcon(FontAwesomeIcons.wandMagicSparkles, size: 16),
              label: const Text('스키마 생성'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutputSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'JSON Schema',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              if (_generatedSchema.isNotEmpty)
                TextButton.icon(
                  onPressed: _copySchema,
                  icon: const FaIcon(FontAwesomeIcons.copy, size: 14),
                  label: const Text('복사'),
                  style: TextButton.styleFrom(foregroundColor: Colors.orange),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 400),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(8),
            ),
            child: _generatedSchema.isEmpty
                ? Text(
                    '// 생성된 JSON Schema가 여기에 표시됩니다',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  )
                : SelectableText(
                    _generatedSchema,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 14,
                      color: Color(0xFFD4D4D4),
                      height: 1.5,
                    ),
                  ),
          ),
          if (_generatedSchema.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                _buildStatBadge('버전', _schemaVersion),
                const SizedBox(width: 12),
                _buildStatBadge('줄 수', '${_generatedSchema.split('\n').length}'),
                const SizedBox(width: 12),
                _buildStatBadge('크기', '${(_generatedSchema.length / 1024).toStringAsFixed(2)} KB'),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatBadge(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          const SizedBox(width: 6),
          Text(value, style: const TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
