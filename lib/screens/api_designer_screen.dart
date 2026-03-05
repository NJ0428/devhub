import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';

class ApiEndpoint {
  String method;
  String path;
  String summary;
  String? description;
  String tag;
  List<ApiParameter> parameters;
  ApiRequestBody? requestBody;
  Map<String, ApiResponse> responses;

  ApiEndpoint({
    required this.method,
    required this.path,
    this.summary = '',
    this.description,
    this.tag = 'default',
    this.parameters = const [],
    this.requestBody,
    Map<String, ApiResponse>? responses,
  }) : responses = responses ?? {'200': ApiResponse(description: 'Successful response')};
}

class ApiParameter {
  String name;
  String location; // path, query, header
  String type;
  bool required;
  String? description;
  String? example;

  ApiParameter({
    required this.name,
    this.location = 'query',
    this.type = 'string',
    this.required = false,
    this.description,
    this.example,
  });
}

class ApiRequestBody {
  String contentType;
  Map<String, dynamic> schema;
  String? example;

  ApiRequestBody({
    this.contentType = 'application/json',
    this.schema = const {},
    this.example,
  });
}

class ApiResponse {
  String description;
  String? contentType;
  Map<String, dynamic>? schema;

  ApiResponse({
    required this.description,
    this.contentType,
    this.schema,
  });
}

class ApiDesignerScreen extends StatefulWidget {
  const ApiDesignerScreen({super.key});

  @override
  State<ApiDesignerScreen> createState() => _ApiDesignerScreenState();
}

class _ApiDesignerScreenState extends State<ApiDesignerScreen> {
  // API 정보
  final _titleController = TextEditingController(text: 'My API');
  final _versionController = TextEditingController(text: '1.0.0');
  final _baseUrlController = TextEditingController(text: 'https://api.example.com/v1');
  final _descriptionController = TextEditingController(text: 'API description');

  final List<ApiEndpoint> _endpoints = [];
  String _generatedSpec = '';
  String _outputFormat = 'OpenAPI 3.0 (YAML)';
  int? _selectedEndpointIndex;

  final List<String> _outputFormats = ['OpenAPI 3.0 (YAML)', 'OpenAPI 3.0 (JSON)'];
  final List<String> _httpMethods = ['GET', 'POST', 'PUT', 'PATCH', 'DELETE'];
  final List<String> _paramTypes = ['string', 'integer', 'number', 'boolean', 'array'];

  final Map<String, Color> _methodColors = {
    'GET': Colors.green,
    'POST': Colors.blue,
    'PUT': Colors.orange,
    'PATCH': Colors.purple,
    'DELETE': Colors.red,
  };

  @override
  void initState() {
    super.initState();
    _loadSampleEndpoints();
  }

  void _loadSampleEndpoints() {
    _endpoints.addAll([
      ApiEndpoint(
        method: 'GET',
        path: '/users',
        summary: '사용자 목록 조회',
        description: '모든 사용자 목록을 페이지네이션으로 조회합니다.',
        tag: 'Users',
        parameters: [
          ApiParameter(name: 'page', location: 'query', type: 'integer', description: '페이지 번호', example: '1'),
          ApiParameter(name: 'limit', location: 'query', type: 'integer', description: '페이지당 항목 수', example: '10'),
        ],
        responses: {
          '200': ApiResponse(description: '성공', contentType: 'application/json'),
          '401': ApiResponse(description: '인증 실패'),
        },
      ),
      ApiEndpoint(
        method: 'GET',
        path: '/users/{id}',
        summary: '사용자 상세 조회',
        tag: 'Users',
        parameters: [
          ApiParameter(name: 'id', location: 'path', type: 'integer', required: true, description: '사용자 ID'),
        ],
        responses: {
          '200': ApiResponse(description: '성공'),
          '404': ApiResponse(description: '사용자를 찾을 수 없음'),
        },
      ),
      ApiEndpoint(
        method: 'POST',
        path: '/users',
        summary: '사용자 생성',
        tag: 'Users',
        requestBody: ApiRequestBody(
          contentType: 'application/json',
          example: '{\n  "name": "홍길동",\n  "email": "hong@example.com"\n}',
        ),
        responses: {
          '201': ApiResponse(description: '생성됨'),
          '400': ApiResponse(description: '잘못된 요청'),
        },
      ),
      ApiEndpoint(
        method: 'PUT',
        path: '/users/{id}',
        summary: '사용자 수정',
        tag: 'Users',
        parameters: [
          ApiParameter(name: 'id', location: 'path', type: 'integer', required: true, description: '사용자 ID'),
        ],
        requestBody: ApiRequestBody(contentType: 'application/json'),
        responses: {
          '200': ApiResponse(description: '성공'),
          '404': ApiResponse(description: '사용자를 찾을 수 없음'),
        },
      ),
      ApiEndpoint(
        method: 'DELETE',
        path: '/users/{id}',
        summary: '사용자 삭제',
        tag: 'Users',
        parameters: [
          ApiParameter(name: 'id', location: 'path', type: 'integer', required: true, description: '사용자 ID'),
        ],
        responses: {
          '204': ApiResponse(description: '삭제됨'),
          '404': ApiResponse(description: '사용자를 찾을 수 없음'),
        },
      ),
    ]);
  }

  void _addEndpoint() {
    showDialog(
      context: context,
      builder: (context) => _EndpointDialog(
        httpMethods: _httpMethods,
        paramTypes: _paramTypes,
        onSave: (endpoint) {
          setState(() {
            _endpoints.add(endpoint);
          });
        },
      ),
    );
  }

  void _editEndpoint(int index) {
    showDialog(
      context: context,
      builder: (context) => _EndpointDialog(
        endpoint: _endpoints[index],
        httpMethods: _httpMethods,
        paramTypes: _paramTypes,
        onSave: (endpoint) {
          setState(() {
            _endpoints[index] = endpoint;
          });
        },
      ),
    );
  }

  void _deleteEndpoint(int index) {
    setState(() {
      _endpoints.removeAt(index);
      if (_selectedEndpointIndex == index) {
        _selectedEndpointIndex = null;
      } else if (_selectedEndpointIndex != null && _selectedEndpointIndex! > index) {
        _selectedEndpointIndex = _selectedEndpointIndex! - 1;
      }
    });
  }

  void _generateSpec() {
    if (_endpoints.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('최소 하나의 엔드포인트를 추가하세요')),
      );
      return;
    }

    if (_outputFormat.contains('JSON')) {
      _generateOpenApiJson();
    } else {
      _generateOpenApiYaml();
    }
  }

  void _generateOpenApiYaml() {
    StringBuffer sb = StringBuffer();

    sb.writeln('openapi: 3.0.3');
    sb.writeln('info:');
    sb.writeln('  title: ${_titleController.text}');
    sb.writeln('  version: ${_versionController.text}');
    if (_descriptionController.text.isNotEmpty) {
      sb.writeln('  description: ${_descriptionController.text}');
    }
    sb.writeln();

    sb.writeln('servers:');
    sb.writeln('  - url: ${_baseUrlController.text}');
    sb.writeln();

    // Tags
    final tags = _endpoints.map((e) => e.tag).toSet();
    sb.writeln('tags:');
    for (var tag in tags) {
      sb.writeln('  - name: $tag');
    }
    sb.writeln();

    // Paths
    sb.writeln('paths:');
    final pathGroups = <String, List<ApiEndpoint>>{};
    for (var endpoint in _endpoints) {
      pathGroups.putIfAbsent(endpoint.path, () => []).add(endpoint);
    }

    for (var entry in pathGroups.entries) {
      sb.writeln('  ${entry.key}:');
      for (var endpoint in entry.value) {
        sb.writeln('    ${endpoint.method.toLowerCase()}:');
        sb.writeln('      summary: ${endpoint.summary}');
        if (endpoint.description != null && endpoint.description!.isNotEmpty) {
          sb.writeln('      description: ${endpoint.description}');
        }
        sb.writeln('      tags:');
        sb.writeln('        - ${endpoint.tag}');

        if (endpoint.parameters.isNotEmpty) {
          sb.writeln('      parameters:');
          for (var param in endpoint.parameters) {
            sb.writeln('        - name: ${param.name}');
            sb.writeln('          in: ${param.location}');
            sb.writeln('          required: ${param.required}');
            if (param.description != null) {
              sb.writeln('          description: ${param.description}');
            }
            sb.writeln('          schema:');
            sb.writeln('            type: ${param.type}');
            if (param.example != null) {
              sb.writeln('          example: ${param.example}');
            }
          }
        }

        if (endpoint.requestBody != null) {
          sb.writeln('      requestBody:');
          sb.writeln('        required: true');
          sb.writeln('        content:');
          sb.writeln('          ${endpoint.requestBody!.contentType}:');
          sb.writeln('            schema:');
          sb.writeln('              type: object');
          if (endpoint.requestBody!.example != null) {
            sb.writeln('            example: |');
            for (var line in endpoint.requestBody!.example!.split('\n')) {
              sb.writeln('              $line');
            }
          }
        }

        sb.writeln('      responses:');
        for (var respEntry in endpoint.responses.entries) {
          sb.writeln('        \'${respEntry.key}\':');
          sb.writeln('          description: ${respEntry.value.description}');
          if (respEntry.value.contentType != null) {
            sb.writeln('          content:');
            sb.writeln('            ${respEntry.value.contentType}:');
            sb.writeln('              schema:');
            sb.writeln('                type: object');
          }
        }
      }
    }

    setState(() {
      _generatedSpec = sb.toString();
    });
  }

  void _generateOpenApiJson() {
    final spec = {
      'openapi': '3.0.3',
      'info': {
        'title': _titleController.text,
        'version': _versionController.text,
        if (_descriptionController.text.isNotEmpty) 'description': _descriptionController.text,
      },
      'servers': [
        {'url': _baseUrlController.text}
      ],
      'tags': _endpoints.map((e) => e.tag).toSet().map((t) => {'name': t}).toList(),
      'paths': _buildPathsJson(),
    };

    setState(() {
      _generatedSpec = const JsonEncoder.withIndent('  ').convert(spec);
    });
  }

  Map<String, dynamic> _buildPathsJson() {
    final paths = <String, dynamic>{};
    final pathGroups = <String, List<ApiEndpoint>>{};

    for (var endpoint in _endpoints) {
      pathGroups.putIfAbsent(endpoint.path, () => []).add(endpoint);
    }

    for (var entry in pathGroups.entries) {
      final methods = <String, dynamic>{};
      for (var endpoint in entry.value) {
        final methodSpec = <String, dynamic>{
          'summary': endpoint.summary,
          'tags': [endpoint.tag],
        };

        if (endpoint.description != null && endpoint.description!.isNotEmpty) {
          methodSpec['description'] = endpoint.description;
        }

        if (endpoint.parameters.isNotEmpty) {
          methodSpec['parameters'] = endpoint.parameters.map((p) => {
            'name': p.name,
            'in': p.location,
            'required': p.required,
            if (p.description != null) 'description': p.description,
            'schema': {'type': p.type},
            if (p.example != null) 'example': p.example,
          }).toList();
        }

        if (endpoint.requestBody != null) {
          methodSpec['requestBody'] = {
            'required': true,
            'content': {
              endpoint.requestBody!.contentType: {
                'schema': {'type': 'object'},
              }
            }
          };
        }

        methodSpec['responses'] = Map.fromEntries(
          endpoint.responses.entries.map((e) => MapEntry(e.key, {
            'description': e.value.description,
            if (e.value.contentType != null) 'content': {
              e.value.contentType!: {'schema': {'type': 'object'}}
            }
          })),
        );

        methods[endpoint.method.toLowerCase()] = methodSpec;
      }
      paths[entry.key] = methods;
    }

    return paths;
  }

  void _copySpec() {
    if (_generatedSpec.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: _generatedSpec));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('API 스펙이 클립보드에 복사되었습니다')),
      );
    }
  }

  void _clearAll() {
    setState(() {
      _endpoints.clear();
      _generatedSpec = '';
      _selectedEndpointIndex = null;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _versionController.dispose();
    _baseUrlController.dispose();
    _descriptionController.dispose();
    super.dispose();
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
                    color: Colors.purple.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const FaIcon(
                    FontAwesomeIcons.sitemap,
                    color: Colors.purple,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'API 설계기',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'REST API 엔드포인트를 설계하고 OpenAPI 스펙을 생성합니다',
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

            // API 정보
            _buildApiInfo(),
            const SizedBox(height: 24),

            // 메인 콘텐츠
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: _buildEndpointList()),
                  const SizedBox(width: 24),
                  Expanded(flex: 1, child: _buildOutputSection()),
                ],
              )
            else
              Column(
                children: [
                  _buildEndpointList(),
                  const SizedBox(height: 24),
                  _buildOutputSection(),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildApiInfo() {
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
          const Text(
            'API 정보',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              SizedBox(
                width: 200,
                child: TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'API 이름',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              SizedBox(
                width: 120,
                child: TextField(
                  controller: _versionController,
                  decoration: const InputDecoration(
                    labelText: '버전',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              SizedBox(
                width: 300,
                child: TextField(
                  controller: _baseUrlController,
                  decoration: const InputDecoration(
                    labelText: 'Base URL',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              SizedBox(
                width: 300,
                child: TextField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: '설명',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEndpointList() {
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
              Text(
                '엔드포인트 (${_endpoints.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: _addEndpoint,
                    icon: const FaIcon(FontAwesomeIcons.plus, size: 14),
                    label: const Text('추가'),
                    style: TextButton.styleFrom(foregroundColor: Colors.purple),
                  ),
                  if (_endpoints.isNotEmpty)
                    TextButton.icon(
                      onPressed: _clearAll,
                      icon: const FaIcon(FontAwesomeIcons.trash, size: 14),
                      label: const Text('초기화'),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_endpoints.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: Text(
                  '엔드포인트를 추가하여 API를 설계하세요',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          else
            ...List.generate(_endpoints.length, (index) => _buildEndpointItem(index)),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text('출력 형식:', style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(width: 8),
              SizedBox(
                width: 180,
                child: DropdownButtonFormField<String>(
                  value: _outputFormat,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: AppColors.background,
                  ),
                  items: _outputFormats.map((f) => DropdownMenuItem(value: f, child: Text(f, style: const TextStyle(fontSize: 13)))).toList(),
                  onChanged: (v) => setState(() => _outputFormat = v!),
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: _endpoints.isEmpty ? null : _generateSpec,
                icon: const FaIcon(FontAwesomeIcons.fileCode, size: 16),
                label: const Text('스펙 생성'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade300,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEndpointItem(int index) {
    final endpoint = _endpoints[index];
    final methodColor = _methodColors[endpoint.method] ?? Colors.grey;
    final isSelected = _selectedEndpointIndex == index;

    return GestureDetector(
      onTap: () => setState(() => _selectedEndpointIndex = isSelected ? null : index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.purple.withValues(alpha: 0.05) : AppColors.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? Colors.purple.withValues(alpha: 0.3) : AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: methodColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      endpoint.method,
                      style: TextStyle(
                        color: methodColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          endpoint.path,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (endpoint.summary.isNotEmpty)
                          Text(
                            endpoint.summary,
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      endpoint.tag,
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ),
                  IconButton(
                    icon: const FaIcon(FontAwesomeIcons.pen, size: 14),
                    onPressed: () => _editEndpoint(index),
                    color: Colors.grey,
                  ),
                  IconButton(
                    icon: const FaIcon(FontAwesomeIcons.trash, size: 14),
                    onPressed: () => _deleteEndpoint(index),
                    color: Colors.red,
                  ),
                ],
              ),
            ),
            if (isSelected) _buildEndpointDetails(endpoint),
          ],
        ),
      ),
    );
  }

  Widget _buildEndpointDetails(ApiEndpoint endpoint) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          if (endpoint.parameters.isNotEmpty) ...[
            const Text('파라미터', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 8),
            ...endpoint.parameters.map((p) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(p.location, style: const TextStyle(fontSize: 10, color: Colors.blue)),
                  ),
                  const SizedBox(width: 8),
                  Text(p.name, style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
                  if (p.required) ...[
                    const SizedBox(width: 4),
                    const Text('*', style: TextStyle(color: Colors.red)),
                  ],
                  const SizedBox(width: 8),
                  Text('(${p.type})', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            )),
            const SizedBox(height: 8),
          ],
          if (endpoint.requestBody != null) ...[
            const Text('Request Body', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 4),
            Text(endpoint.requestBody!.contentType, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
          ],
          const Text('응답 코드', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            children: endpoint.responses.entries.map((e) => Chip(
              label: Text(e.key, style: const TextStyle(fontSize: 11)),
              backgroundColor: e.key.startsWith('2') ? Colors.green.withValues(alpha: 0.1) :
                              e.key.startsWith('4') ? Colors.orange.withValues(alpha: 0.1) :
                              Colors.red.withValues(alpha: 0.1),
              visualDensity: VisualDensity.compact,
            )).toList(),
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
                'OpenAPI Spec',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              if (_generatedSpec.isNotEmpty)
                TextButton.icon(
                  onPressed: _copySpec,
                  icon: const FaIcon(FontAwesomeIcons.copy, size: 14),
                  label: const Text('복사'),
                  style: TextButton.styleFrom(foregroundColor: Colors.purple),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 500),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(8),
            ),
            child: SingleChildScrollView(
              child: SelectableText(
                _generatedSpec.isEmpty
                    ? '# 엔드포인트를 추가하고 스펙 생성 버튼을 클릭하세요'
                    : _generatedSpec,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: _generatedSpec.isEmpty ? Colors.grey[600] : const Color(0xFFD4D4D4),
                  height: 1.5,
                ),
              ),
            ),
          ),
          if (_generatedSpec.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                _buildStatBadge('엔드포인트', '${_endpoints.length}'),
                const SizedBox(width: 12),
                _buildStatBadge('태그', '${_endpoints.map((e) => e.tag).toSet().length}'),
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
        color: Colors.purple.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          const SizedBox(width: 6),
          Text(value, style: const TextStyle(color: Colors.purple, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// 엔드포인트 편집 다이얼로그
class _EndpointDialog extends StatefulWidget {
  final ApiEndpoint? endpoint;
  final List<String> httpMethods;
  final List<String> paramTypes;
  final Function(ApiEndpoint) onSave;

  const _EndpointDialog({
    this.endpoint,
    required this.httpMethods,
    required this.paramTypes,
    required this.onSave,
  });

  @override
  State<_EndpointDialog> createState() => _EndpointDialogState();
}

class _EndpointDialogState extends State<_EndpointDialog> {
  late String _method;
  late TextEditingController _pathController;
  late TextEditingController _summaryController;
  late TextEditingController _descriptionController;
  late TextEditingController _tagController;
  late List<ApiParameter> _parameters;
  bool _hasRequestBody = false;
  late TextEditingController _requestBodyExampleController;
  late Map<String, bool> _responseCodes;

  @override
  void initState() {
    super.initState();
    _method = widget.endpoint?.method ?? 'GET';
    _pathController = TextEditingController(text: widget.endpoint?.path ?? '/');
    _summaryController = TextEditingController(text: widget.endpoint?.summary ?? '');
    _descriptionController = TextEditingController(text: widget.endpoint?.description ?? '');
    _tagController = TextEditingController(text: widget.endpoint?.tag ?? 'default');
    _parameters = widget.endpoint?.parameters.map((p) => ApiParameter(
      name: p.name,
      location: p.location,
      type: p.type,
      required: p.required,
      description: p.description,
      example: p.example,
    )).toList() ?? [];
    _hasRequestBody = widget.endpoint?.requestBody != null;
    _requestBodyExampleController = TextEditingController(
      text: widget.endpoint?.requestBody?.example ?? '',
    );
    _responseCodes = {
      '200': widget.endpoint?.responses.containsKey('200') ?? true,
      '201': widget.endpoint?.responses.containsKey('201') ?? false,
      '204': widget.endpoint?.responses.containsKey('204') ?? false,
      '400': widget.endpoint?.responses.containsKey('400') ?? false,
      '401': widget.endpoint?.responses.containsKey('401') ?? false,
      '404': widget.endpoint?.responses.containsKey('404') ?? false,
      '500': widget.endpoint?.responses.containsKey('500') ?? false,
    };
  }

  void _addParameter() {
    setState(() {
      _parameters.add(ApiParameter(name: 'param${_parameters.length + 1}'));
    });
  }

  void _removeParameter(int index) {
    setState(() {
      _parameters.removeAt(index);
    });
  }

  void _save() {
    if (_pathController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('경로를 입력하세요')),
      );
      return;
    }

    final responses = <String, ApiResponse>{};
    for (var entry in _responseCodes.entries) {
      if (entry.value) {
        responses[entry.key] = ApiResponse(
          description: _getResponseDescription(entry.key),
          contentType: entry.key.startsWith('2') ? 'application/json' : null,
        );
      }
    }

    widget.onSave(ApiEndpoint(
      method: _method,
      path: _pathController.text.trim(),
      summary: _summaryController.text.trim(),
      description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
      tag: _tagController.text.trim().isEmpty ? 'default' : _tagController.text.trim(),
      parameters: _parameters,
      requestBody: _hasRequestBody ? ApiRequestBody(
        example: _requestBodyExampleController.text.isEmpty ? null : _requestBodyExampleController.text,
      ) : null,
      responses: responses.isEmpty ? {'200': ApiResponse(description: 'Success')} : responses,
    ));
    Navigator.pop(context);
  }

  String _getResponseDescription(String code) {
    switch (code) {
      case '200': return 'Success';
      case '201': return 'Created';
      case '204': return 'No Content';
      case '400': return 'Bad Request';
      case '401': return 'Unauthorized';
      case '404': return 'Not Found';
      case '500': return 'Internal Server Error';
      default: return 'Response';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 600,
        constraints: const BoxConstraints(maxHeight: 700),
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.endpoint == null ? '엔드포인트 추가' : '엔드포인트 편집',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // Method & Path
              Row(
                children: [
                  SizedBox(
                    width: 120,
                    child: DropdownButtonFormField<String>(
                      value: _method,
                      decoration: const InputDecoration(labelText: 'Method', border: OutlineInputBorder()),
                      items: widget.httpMethods.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                      onChanged: (v) => setState(() => _method = v!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _pathController,
                      decoration: const InputDecoration(
                        labelText: '경로',
                        hintText: '/users/{id}',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Summary & Tag
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _summaryController,
                      decoration: const InputDecoration(labelText: '요약', border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _tagController,
                      decoration: const InputDecoration(labelText: '태그', border: OutlineInputBorder()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: '설명 (선택)', border: OutlineInputBorder()),
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              // Parameters
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('파라미터', style: TextStyle(fontWeight: FontWeight.bold)),
                  TextButton.icon(
                    onPressed: _addParameter,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('추가'),
                  ),
                ],
              ),
              ...List.generate(_parameters.length, (index) {
                final param = _parameters[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 80,
                          child: DropdownButtonFormField<String>(
                            value: param.location,
                            decoration: const InputDecoration(isDense: true, border: OutlineInputBorder()),
                            items: ['path', 'query', 'header'].map((l) => DropdownMenuItem(value: l, child: Text(l, style: const TextStyle(fontSize: 12)))).toList(),
                            onChanged: (v) => setState(() => param.location = v!),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            decoration: const InputDecoration(hintText: '이름', isDense: true, border: OutlineInputBorder()),
                            controller: TextEditingController(text: param.name),
                            onChanged: (v) => param.name = v,
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 80,
                          child: DropdownButtonFormField<String>(
                            value: param.type,
                            decoration: const InputDecoration(isDense: true, border: OutlineInputBorder()),
                            items: widget.paramTypes.map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 12)))).toList(),
                            onChanged: (v) => setState(() => param.type = v!),
                          ),
                        ),
                        Checkbox(
                          value: param.required,
                          onChanged: (v) => setState(() => param.required = v ?? false),
                        ),
                        const Text('필수', style: TextStyle(fontSize: 12)),
                        IconButton(
                          icon: const Icon(Icons.delete, size: 18),
                          onPressed: () => _removeParameter(index),
                          color: Colors.red,
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),

              // Request Body
              Row(
                children: [
                  Checkbox(
                    value: _hasRequestBody,
                    onChanged: (v) => setState(() => _hasRequestBody = v ?? false),
                  ),
                  const Text('Request Body'),
                ],
              ),
              if (_hasRequestBody)
                TextField(
                  controller: _requestBodyExampleController,
                  decoration: const InputDecoration(
                    labelText: 'Body 예시 (JSON)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 4,
                ),
              const SizedBox(height: 16),

              // Response Codes
              const Text('응답 코드', style: TextStyle(fontWeight: FontWeight.bold)),
              Wrap(
                spacing: 8,
                children: _responseCodes.entries.map((entry) => FilterChip(
                  label: Text(entry.key),
                  selected: entry.value,
                  onSelected: (v) => setState(() => _responseCodes[entry.key] = v),
                  selectedColor: entry.key.startsWith('2') ? Colors.green.withValues(alpha: 0.2) :
                                entry.key.startsWith('4') ? Colors.orange.withValues(alpha: 0.2) :
                                Colors.red.withValues(alpha: 0.2),
                )).toList(),
              ),
              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('취소')),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
                    child: const Text('저장', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
