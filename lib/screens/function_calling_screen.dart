import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class _Parameter {
  String name;
  String type;
  String description;
  bool required;
  String enumValues;
  final TextEditingController nameController;
  final TextEditingController descController;
  final TextEditingController enumController;

  _Parameter({
    this.name = '',
    this.type = 'string',
    this.description = '',
    this.required = false,
    this.enumValues = '',
  })  : nameController = TextEditingController(text: name),
        descController = TextEditingController(text: description),
        enumController = TextEditingController(text: enumValues);

  void dispose() {
    nameController.dispose();
    descController.dispose();
    enumController.dispose();
  }
}

class _Function {
  String name;
  String description;
  List<_Parameter> parameters;
  final TextEditingController nameController;
  final TextEditingController descController;

  _Function({
    this.name = '',
    this.description = '',
    List<_Parameter>? parameters,
  })  : parameters = parameters ?? [],
        nameController = TextEditingController(text: name),
        descController = TextEditingController(text: description);

  void dispose() {
    nameController.dispose();
    descController.dispose();
    for (final p in parameters) {
      p.dispose();
    }
  }
}

class FunctionCallingScreen extends StatefulWidget {
  const FunctionCallingScreen({super.key});

  @override
  State<FunctionCallingScreen> createState() => _FunctionCallingScreenState();
}

class _FunctionCallingScreenState extends State<FunctionCallingScreen> {
  final DatabaseHelper _db = DatabaseHelper();
  final List<_Function> _functions = [];
  String _outputFormat = 'OpenAI';
  String _generatedOutput = '';
  int _selectedFunctionIndex = 0;

  final List<String> _outputFormats = ['OpenAI', 'Anthropic', 'Google AI'];
  final List<String> _paramTypes = ['string', 'number', 'integer', 'boolean', 'array', 'object'];

  final List<Map<String, dynamic>> _templates = [
    {
      'name': '날씨 조회',
      'function': {
        'name': 'get_weather',
        'description': '특정 위치의 현재 날씨 정보를 가져옵니다',
        'parameters': [
          {'name': 'location', 'type': 'string', 'description': '도시 이름 (예: 서울, 부산)', 'required': true},
          {'name': 'unit', 'type': 'string', 'description': '온도 단위', 'required': false, 'enum': 'celsius,fahrenheit'},
        ],
      },
    },
    {
      'name': '이메일 전송',
      'function': {
        'name': 'send_email',
        'description': '이메일을 작성하고 전송합니다',
        'parameters': [
          {'name': 'to', 'type': 'string', 'description': '수신자 이메일 주소', 'required': true},
          {'name': 'subject', 'type': 'string', 'description': '이메일 제목', 'required': true},
          {'name': 'body', 'type': 'string', 'description': '이메일 본문', 'required': true},
          {'name': 'cc', 'type': 'string', 'description': '참조 이메일 주소', 'required': false},
        ],
      },
    },
    {
      'name': '데이터베이스 검색',
      'function': {
        'name': 'search_database',
        'description': '데이터베이스에서 조건에 맞는 레코드를 검색합니다',
        'parameters': [
          {'name': 'table', 'type': 'string', 'description': '테이블 이름', 'required': true},
          {'name': 'query', 'type': 'string', 'description': '검색 쿼리', 'required': true},
          {'name': 'limit', 'type': 'integer', 'description': '최대 결과 수', 'required': false},
          {'name': 'offset', 'type': 'integer', 'description': '시작 위치', 'required': false},
        ],
      },
    },
    {
      'name': '일정 생성',
      'function': {
        'name': 'create_event',
        'description': '캘린더에 새 일정을 생성합니다',
        'parameters': [
          {'name': 'title', 'type': 'string', 'description': '일정 제목', 'required': true},
          {'name': 'start_time', 'type': 'string', 'description': '시작 시간 (ISO 8601)', 'required': true},
          {'name': 'end_time', 'type': 'string', 'description': '종료 시간 (ISO 8601)', 'required': true},
          {'name': 'description', 'type': 'string', 'description': '일정 설명', 'required': false},
          {'name': 'attendees', 'type': 'array', 'description': '참석자 이메일 목록', 'required': false},
        ],
      },
    },
  ];

  @override
  void initState() {
    super.initState();
    _addFunction();
  }

  @override
  void dispose() {
    for (final f in _functions) {
      f.dispose();
    }
    super.dispose();
  }

  void _addFunction() {
    setState(() {
      _functions.add(_Function());
      _selectedFunctionIndex = _functions.length - 1;
    });
  }

  void _removeFunction(int index) {
    setState(() {
      _functions[index].dispose();
      _functions.removeAt(index);
      if (_selectedFunctionIndex >= _functions.length) {
        _selectedFunctionIndex = _functions.length - 1;
      }
      if (_functions.isEmpty) {
        _addFunction();
      }
    });
  }

  void _addParameter(int funcIndex) {
    setState(() {
      _functions[funcIndex].parameters.add(_Parameter());
    });
  }

  void _removeParameter(int funcIndex, int paramIndex) {
    setState(() {
      _functions[funcIndex].parameters[paramIndex].dispose();
      _functions[funcIndex].parameters.removeAt(paramIndex);
    });
  }

  void _loadTemplate(Map<String, dynamic> template) {
    final funcData = template['function'];
    final func = _Function(
      name: funcData['name'],
      description: funcData['description'],
    );

    for (final p in funcData['parameters']) {
      func.parameters.add(_Parameter(
        name: p['name'],
        type: p['type'],
        description: p['description'],
        required: p['required'] ?? false,
        enumValues: p['enum'] ?? '',
      ));
    }

    setState(() {
      _functions.add(func);
      _selectedFunctionIndex = _functions.length - 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('템플릿 "${template['name']}" 추가됨'), duration: const Duration(seconds: 2)),
    );
  }

  void _generateOutput() {
    final functions = <Map<String, dynamic>>[];

    for (final func in _functions) {
      final name = func.nameController.text.trim();
      if (name.isEmpty) continue;

      final properties = <String, dynamic>{};
      final required = <String>[];

      for (final param in func.parameters) {
        final paramName = param.nameController.text.trim();
        if (paramName.isEmpty) continue;

        final paramDef = <String, dynamic>{
          'type': param.type,
          'description': param.descController.text,
        };

        if (param.enumController.text.isNotEmpty) {
          paramDef['enum'] = param.enumController.text.split(',').map((e) => e.trim()).toList();
        }

        properties[paramName] = paramDef;
        if (param.required) {
          required.add(paramName);
        }
      }

      functions.add({
        'name': name,
        'description': func.descController.text,
        'parameters': {
          'type': 'object',
          'properties': properties,
          if (required.isNotEmpty) 'required': required,
        },
      });
    }

    if (functions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('함수를 정의해주세요')),
      );
      return;
    }

    String output = '';

    switch (_outputFormat) {
      case 'OpenAI':
        final tools = functions.map((f) => {
          'type': 'function',
          'function': f,
        }).toList();
        output = const JsonEncoder.withIndent('  ').convert({'tools': tools});
        break;
      case 'Anthropic':
        final tools = functions.map((f) => {
          'name': f['name'],
          'description': f['description'],
          'input_schema': f['parameters'],
        }).toList();
        output = const JsonEncoder.withIndent('  ').convert({'tools': tools});
        break;
      case 'Google AI':
        final declarations = functions.map((f) => {
          'name': f['name'],
          'description': f['description'],
          'parameters': f['parameters'],
        }).toList();
        output = const JsonEncoder.withIndent('  ').convert({
          'tools': [
            {'function_declarations': declarations}
          ]
        });
        break;
    }

    setState(() => _generatedOutput = output);

    _db.insertHistory(
      toolType: 'AI 도구',
      toolName: 'Function Calling 생성기',
      inputData: '${functions.length} functions',
      outputData: _outputFormat,
    );
  }

  void _copyOutput() {
    Clipboard.setData(ClipboardData(text: _generatedOutput));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('복사되었습니다'), duration: Duration(seconds: 2)),
    );
  }

  void _clearAll() {
    setState(() {
      for (final f in _functions) {
        f.dispose();
      }
      _functions.clear();
      _generatedOutput = '';
      _addFunction();
    });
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
            const SizedBox(height: 16),
            _buildTemplateBar(),
            const SizedBox(height: 16),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth <= 0) return const SizedBox.shrink();
                  if (constraints.maxWidth >= 1000) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 1, child: _buildEditorPanel()),
                        const SizedBox(width: 20),
                        Expanded(flex: 1, child: _buildOutputPanel()),
                      ],
                    );
                  } else {
                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildEditorPanel(),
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
            color: const Color(0xFF8B5CF6).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const FaIcon(FontAwesomeIcons.gears, color: Color(0xFF8B5CF6), size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Function Calling 생성기', style: AppTextStyles.heading3),
              Text(
                'AI 함수 호출용 JSON Schema를 생성합니다',
                style: TextStyle(color: AppColors.textMuted, fontSize: 14),
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          onPressed: _generateOutput,
          icon: const FaIcon(FontAwesomeIcons.code, size: 14),
          label: const Text('생성'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF8B5CF6),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildTemplateBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const FaIcon(FontAwesomeIcons.bookmark, size: 12, color: AppColors.textMuted),
          const SizedBox(width: 10),
          Text('템플릿:', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
          const SizedBox(width: 12),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _templates.map((template) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(template['name'], style: const TextStyle(fontSize: 12)),
                      onPressed: () => _loadTemplate(template),
                      backgroundColor: AppColors.background,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          IconButton(
            icon: const FaIcon(FontAwesomeIcons.trashCan, size: 14),
            onPressed: _clearAll,
            color: AppColors.textMuted,
            tooltip: '초기화',
          ),
        ],
      ),
    );
  }

  Widget _buildEditorPanel() {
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
          // Function tabs
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ..._functions.asMap().entries.map((entry) {
                          final index = entry.key;
                          final func = entry.value;
                          final isSelected = index == _selectedFunctionIndex;
                          final name = func.nameController.text.isEmpty ? 'function_${index + 1}' : func.nameController.text;

                          return Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: InkWell(
                              onTap: () => setState(() => _selectedFunctionIndex = index),
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: isSelected ? const Color(0xFF8B5CF6).withValues(alpha: 0.1) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: isSelected ? const Color(0xFF8B5CF6) : AppColors.border,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      name,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isSelected ? const Color(0xFF8B5CF6) : AppColors.textPrimary,
                                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                      ),
                                    ),
                                    if (_functions.length > 1) ...[
                                      const SizedBox(width: 6),
                                      InkWell(
                                        onTap: () => _removeFunction(index),
                                        child: const FaIcon(FontAwesomeIcons.xmark, size: 10, color: AppColors.textMuted),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  icon: const FaIcon(FontAwesomeIcons.plus, size: 12),
                  onPressed: _addFunction,
                  color: const Color(0xFF8B5CF6),
                  tooltip: '함수 추가',
                ),
              ],
            ),
          ),
          // Function editor
          Expanded(
            child: _functions.isEmpty
                ? const SizedBox.shrink()
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: _buildFunctionEditor(_functions[_selectedFunctionIndex]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFunctionEditor(_Function func) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Function name
        const Text('함수 이름', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 8),
        TextField(
          controller: func.nameController,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
          decoration: InputDecoration(
            hintText: 'get_weather, send_email, ...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),

        // Description
        const Text('설명', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 8),
        TextField(
          controller: func.descController,
          maxLines: 2,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: '이 함수의 기능을 설명하세요...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
        const SizedBox(height: 20),

        // Parameters
        Row(
          children: [
            const Text('파라미터', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const Spacer(),
            TextButton.icon(
              onPressed: () => _addParameter(_selectedFunctionIndex),
              icon: const FaIcon(FontAwesomeIcons.plus, size: 10),
              label: const Text('추가', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (func.parameters.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border, style: BorderStyle.solid),
            ),
            child: Column(
              children: [
                FaIcon(FontAwesomeIcons.cubes, size: 24, color: AppColors.textMuted.withValues(alpha: 0.4)),
                const SizedBox(height: 8),
                Text('파라미터 없음', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
              ],
            ),
          )
        else
          ...func.parameters.asMap().entries.map((entry) {
            return _buildParameterCard(entry.key, entry.value);
          }),
      ],
    );
  }

  Widget _buildParameterCard(int index, _Parameter param) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text('#${index + 1}', style: const TextStyle(fontSize: 10, color: AppColors.info)),
              ),
              const Spacer(),
              Row(
                children: [
                  Checkbox(
                    value: param.required,
                    onChanged: (v) => setState(() => param.required = v ?? false),
                    visualDensity: VisualDensity.compact,
                  ),
                  const Text('필수', style: TextStyle(fontSize: 12)),
                ],
              ),
              IconButton(
                icon: const FaIcon(FontAwesomeIcons.xmark, size: 12),
                onPressed: () => _removeParameter(_selectedFunctionIndex, index),
                color: AppColors.textMuted,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: param.nameController,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  decoration: const InputDecoration(
                    labelText: '이름',
                    labelStyle: TextStyle(fontSize: 11),
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 1,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: '타입',
                    labelStyle: TextStyle(fontSize: 11),
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    isDense: true,
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: param.type,
                      isDense: true,
                      isExpanded: true,
                      style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
                      items: _paramTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                      onChanged: (v) => setState(() => param.type = v ?? 'string'),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: param.descController,
            style: const TextStyle(fontSize: 12),
            decoration: const InputDecoration(
              labelText: '설명',
              labelStyle: TextStyle(fontSize: 11),
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: param.enumController,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            decoration: const InputDecoration(
              labelText: 'Enum (쉼표 구분)',
              labelStyle: TextStyle(fontSize: 11),
              hintText: 'value1, value2, value3',
              hintStyle: TextStyle(fontSize: 11),
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              isDense: true,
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
                const Text('출력', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const Spacer(),
                ..._outputFormats.map((format) {
                  final isSelected = _outputFormat == format;
                  return Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: ChoiceChip(
                      label: Text(format, style: const TextStyle(fontSize: 11)),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _outputFormat = format);
                          if (_generatedOutput.isNotEmpty) {
                            _generateOutput();
                          }
                        }
                      },
                      selectedColor: const Color(0xFF8B5CF6).withValues(alpha: 0.2),
                      visualDensity: VisualDensity.compact,
                    ),
                  );
                }),
                if (_generatedOutput.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const FaIcon(FontAwesomeIcons.copy, size: 14),
                    onPressed: _copyOutput,
                    color: AppColors.textMuted,
                    tooltip: '복사',
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: _generatedOutput.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(FontAwesomeIcons.code, size: 48, color: AppColors.textMuted.withValues(alpha: 0.3)),
                        const SizedBox(height: 16),
                        Text('생성된 스키마가 여기에 표시됩니다', style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
                        const SizedBox(height: 8),
                        Text(
                          '함수를 정의하고 "생성" 버튼을 클릭하세요',
                          style: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.7), fontSize: 12),
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E1E),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: SelectableText(
                        _generatedOutput,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          color: Color(0xFFD4D4D4),
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
