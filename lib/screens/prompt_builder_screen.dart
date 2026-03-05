import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

enum MessageRole { system, user, assistant }

class _Message {
  MessageRole role;
  String content;
  final TextEditingController controller;

  _Message({
    required this.role,
    required this.content,
  }) : controller = TextEditingController(text: content);

  void dispose() {
    controller.dispose();
  }
}

class _Variable {
  String name;
  String value;
  final TextEditingController nameController;
  final TextEditingController valueController;

  _Variable({
    required this.name,
    required this.value,
  })  : nameController = TextEditingController(text: name),
        valueController = TextEditingController(text: value);

  void dispose() {
    nameController.dispose();
    valueController.dispose();
  }
}

class PromptBuilderScreen extends StatefulWidget {
  const PromptBuilderScreen({super.key});

  @override
  State<PromptBuilderScreen> createState() => _PromptBuilderScreenState();
}

class _PromptBuilderScreenState extends State<PromptBuilderScreen> with SingleTickerProviderStateMixin {
  final DatabaseHelper _db = DatabaseHelper();
  late TabController _tabController;

  final List<_Message> _messages = [];
  final List<_Variable> _variables = [];
  String _outputFormat = 'OpenAI';
  String _generatedOutput = '';

  final List<String> _outputFormats = ['OpenAI', 'Anthropic', 'Google AI', 'Raw Text'];

  final List<Map<String, dynamic>> _templates = [
    {
      'name': '번역가',
      'messages': [
        {'role': 'system', 'content': '당신은 전문 번역가입니다. {{source_lang}}를 {{target_lang}}로 정확하게 번역해주세요.'},
        {'role': 'user', 'content': '{{text}}'},
      ],
      'variables': [
        {'name': 'source_lang', 'value': '영어'},
        {'name': 'target_lang', 'value': '한국어'},
        {'name': 'text', 'value': 'Hello, how are you?'},
      ],
    },
    {
      'name': '코드 리뷰어',
      'messages': [
        {'role': 'system', 'content': '당신은 시니어 {{language}} 개발자입니다. 코드를 리뷰하고 개선점을 제안해주세요.'},
        {'role': 'user', 'content': '다음 코드를 리뷰해주세요:\n\n```{{language}}\n{{code}}\n```'},
      ],
      'variables': [
        {'name': 'language', 'value': 'Python'},
        {'name': 'code', 'value': 'def hello():\n    print("Hello")'},
      ],
    },
    {
      'name': '요약 도우미',
      'messages': [
        {'role': 'system', 'content': '당신은 텍스트 요약 전문가입니다. 주어진 텍스트를 {{length}}로 요약해주세요.'},
        {'role': 'user', 'content': '{{text}}'},
      ],
      'variables': [
        {'name': 'length', 'value': '3문장 이내'},
        {'name': 'text', 'value': '요약할 텍스트를 입력하세요...'},
      ],
    },
    {
      'name': 'Few-shot 예시',
      'messages': [
        {'role': 'system', 'content': '당신은 감정 분석 AI입니다. 텍스트의 감정을 분석해주세요.'},
        {'role': 'user', 'content': '오늘 정말 기분이 좋아요!'},
        {'role': 'assistant', 'content': '감정: 긍정적 (기쁨)\n확신도: 95%'},
        {'role': 'user', 'content': '{{text}}'},
      ],
      'variables': [
        {'name': 'text', 'value': '분석할 텍스트를 입력하세요'},
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _addDefaultMessage();
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (final msg in _messages) {
      msg.dispose();
    }
    for (final v in _variables) {
      v.dispose();
    }
    super.dispose();
  }

  void _addDefaultMessage() {
    _messages.add(_Message(role: MessageRole.system, content: ''));
    _messages.add(_Message(role: MessageRole.user, content: ''));
  }

  void _addMessage(MessageRole role) {
    setState(() {
      _messages.add(_Message(role: role, content: ''));
    });
  }

  void _removeMessage(int index) {
    setState(() {
      _messages[index].dispose();
      _messages.removeAt(index);
    });
  }

  void _addVariable() {
    setState(() {
      _variables.add(_Variable(name: '', value: ''));
    });
  }

  void _removeVariable(int index) {
    setState(() {
      _variables[index].dispose();
      _variables.removeAt(index);
    });
  }

  void _loadTemplate(Map<String, dynamic> template) {
    setState(() {
      // Clear existing
      for (final msg in _messages) {
        msg.dispose();
      }
      for (final v in _variables) {
        v.dispose();
      }
      _messages.clear();
      _variables.clear();

      // Load messages
      for (final msg in template['messages']) {
        final role = MessageRole.values.firstWhere(
          (r) => r.name == msg['role'],
          orElse: () => MessageRole.user,
        );
        _messages.add(_Message(role: role, content: msg['content']));
      }

      // Load variables
      for (final v in template['variables']) {
        _variables.add(_Variable(name: v['name'], value: v['value']));
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('템플릿 "${template['name']}" 로드됨'), duration: const Duration(seconds: 2)),
    );
  }

  void _generateOutput() {
    final messages = <Map<String, dynamic>>[];

    for (final msg in _messages) {
      String content = msg.controller.text;

      // Replace variables
      for (final v in _variables) {
        final name = v.nameController.text;
        final value = v.valueController.text;
        if (name.isNotEmpty) {
          content = content.replaceAll('{{$name}}', value);
        }
      }

      if (content.trim().isNotEmpty) {
        messages.add({
          'role': msg.role.name,
          'content': content,
        });
      }
    }

    String output = '';

    switch (_outputFormat) {
      case 'OpenAI':
        output = const JsonEncoder.withIndent('  ').convert({
          'model': 'gpt-4o',
          'messages': messages,
        });
        break;
      case 'Anthropic':
        final systemMsg = messages.where((m) => m['role'] == 'system').map((m) => m['content']).join('\n');
        final otherMsgs = messages.where((m) => m['role'] != 'system').toList();
        output = const JsonEncoder.withIndent('  ').convert({
          'model': 'claude-sonnet-4-20250514',
          'max_tokens': 1024,
          if (systemMsg.isNotEmpty) 'system': systemMsg,
          'messages': otherMsgs,
        });
        break;
      case 'Google AI':
        final contents = <Map<String, dynamic>>[];
        for (final msg in messages) {
          if (msg['role'] == 'system') continue;
          contents.add({
            'role': msg['role'] == 'assistant' ? 'model' : 'user',
            'parts': [
              {'text': msg['content']}
            ],
          });
        }
        final systemMsg = messages.where((m) => m['role'] == 'system').map((m) => m['content']).join('\n');
        output = const JsonEncoder.withIndent('  ').convert({
          'contents': contents,
          if (systemMsg.isNotEmpty)
            'systemInstruction': {
              'parts': [
                {'text': systemMsg}
              ]
            },
        });
        break;
      case 'Raw Text':
        final buffer = StringBuffer();
        for (final msg in messages) {
          buffer.writeln('[${msg['role'].toUpperCase()}]');
          buffer.writeln(msg['content']);
          buffer.writeln();
        }
        output = buffer.toString();
        break;
    }

    setState(() {
      _generatedOutput = output;
    });

    _tabController.animateTo(2);

    _db.insertHistory(
      toolType: 'AI 도구',
      toolName: '프롬프트 빌더',
      inputData: '${_messages.length} messages, ${_variables.length} variables',
      outputData: _outputFormat,
    );
  }

  void _clearAll() {
    setState(() {
      for (final msg in _messages) {
        msg.dispose();
      }
      for (final v in _variables) {
        v.dispose();
      }
      _messages.clear();
      _variables.clear();
      _generatedOutput = '';
      _addDefaultMessage();
    });
  }

  void _copyOutput() {
    Clipboard.setData(ClipboardData(text: _generatedOutput));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('복사되었습니다'), duration: Duration(seconds: 2)),
    );
  }

  Color _getRoleColor(MessageRole role) {
    switch (role) {
      case MessageRole.system:
        return const Color(0xFF8B5CF6);
      case MessageRole.user:
        return AppColors.primary;
      case MessageRole.assistant:
        return AppColors.success;
    }
  }

  IconData _getRoleIcon(MessageRole role) {
    switch (role) {
      case MessageRole.system:
        return FontAwesomeIcons.gear;
      case MessageRole.user:
        return FontAwesomeIcons.user;
      case MessageRole.assistant:
        return FontAwesomeIcons.robot;
    }
  }

  String _getRoleLabel(MessageRole role) {
    switch (role) {
      case MessageRole.system:
        return 'System';
      case MessageRole.user:
        return 'User';
      case MessageRole.assistant:
        return 'Assistant';
    }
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
              child: _buildMainContent(),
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
          child: const FaIcon(FontAwesomeIcons.pencil, color: Color(0xFF8B5CF6), size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('프롬프트 빌더', style: AppTextStyles.heading3),
              Text(
                'AI 프롬프트를 구조화하고 변수를 사용하여 템플릿을 만듭니다',
                style: TextStyle(color: AppColors.textMuted, fontSize: 14),
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          onPressed: _generateOutput,
          icon: const FaIcon(FontAwesomeIcons.wandMagicSparkles, size: 14),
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

  Widget _buildMainContent() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          TabBar(
            controller: _tabController,
            labelColor: const Color(0xFF8B5CF6),
            unselectedLabelColor: AppColors.textMuted,
            indicatorColor: const Color(0xFF8B5CF6),
            tabs: [
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const FaIcon(FontAwesomeIcons.comments, size: 14),
                    const SizedBox(width: 8),
                    Text('메시지 (${_messages.length})'),
                  ],
                ),
              ),
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const FaIcon(FontAwesomeIcons.code, size: 14),
                    const SizedBox(width: 8),
                    Text('변수 (${_variables.length})'),
                  ],
                ),
              ),
              const Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FaIcon(FontAwesomeIcons.fileCode, size: 14),
                    SizedBox(width: 8),
                    Text('출력'),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 1),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildMessagesTab(),
                _buildVariablesTab(),
                _buildOutputTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesTab() {
    return Column(
      children: [
        Expanded(
          child: ReorderableListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _messages.length,
            onReorder: (oldIndex, newIndex) {
              setState(() {
                if (newIndex > oldIndex) newIndex--;
                final item = _messages.removeAt(oldIndex);
                _messages.insert(newIndex, item);
              });
            },
            itemBuilder: (context, index) {
              return _buildMessageCard(index, key: ValueKey(_messages[index]));
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildAddButton('System', MessageRole.system, FontAwesomeIcons.gear),
              const SizedBox(width: 8),
              _buildAddButton('User', MessageRole.user, FontAwesomeIcons.user),
              const SizedBox(width: 8),
              _buildAddButton('Assistant', MessageRole.assistant, FontAwesomeIcons.robot),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMessageCard(int index, {Key? key}) {
    final message = _messages[index];
    final color = _getRoleColor(message.role);

    return Container(
      key: key,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(9)),
            ),
            child: Row(
              children: [
                FaIcon(_getRoleIcon(message.role), size: 12, color: color),
                const SizedBox(width: 8),
                DropdownButton<MessageRole>(
                  value: message.role,
                  underline: const SizedBox(),
                  isDense: true,
                  style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13),
                  items: MessageRole.values.map((role) {
                    return DropdownMenuItem(
                      value: role,
                      child: Text(_getRoleLabel(role)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => message.role = value);
                    }
                  },
                ),
                const Spacer(),
                Text('#${index + 1}', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                const SizedBox(width: 8),
                IconButton(
                  icon: const FaIcon(FontAwesomeIcons.gripVertical, size: 12),
                  onPressed: null,
                  color: AppColors.textMuted,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  padding: EdgeInsets.zero,
                ),
                IconButton(
                  icon: const FaIcon(FontAwesomeIcons.xmark, size: 12),
                  onPressed: () => _removeMessage(index),
                  color: AppColors.textMuted,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
          TextField(
            controller: message.controller,
            maxLines: 4,
            minLines: 2,
            style: const TextStyle(fontSize: 13, height: 1.5),
            decoration: InputDecoration(
              hintText: '${_getRoleLabel(message.role)} 메시지를 입력하세요... (변수: {{variable_name}})',
              hintStyle: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.6)),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddButton(String label, MessageRole role, IconData icon) {
    final color = _getRoleColor(role);
    return OutlinedButton.icon(
      onPressed: () => _addMessage(role),
      icon: FaIcon(icon, size: 12, color: color),
      label: Text(label, style: TextStyle(color: color, fontSize: 12)),
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: color.withValues(alpha: 0.5)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  Widget _buildVariablesTab() {
    return Column(
      children: [
        Expanded(
          child: _variables.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FaIcon(FontAwesomeIcons.code, size: 48, color: AppColors.textMuted.withValues(alpha: 0.3)),
                      const SizedBox(height: 16),
                      Text('변수가 없습니다', style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
                      const SizedBox(height: 8),
                      Text(
                        '변수를 추가하고 메시지에서 {{변수명}}으로 사용하세요',
                        style: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.7), fontSize: 12),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _variables.length,
                  itemBuilder: (context, index) => _buildVariableCard(index),
                ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: OutlinedButton.icon(
            onPressed: _addVariable,
            icon: const FaIcon(FontAwesomeIcons.plus, size: 12),
            label: const Text('변수 추가'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVariableCard(int index) {
    final variable = _variables[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const FaIcon(FontAwesomeIcons.code, size: 12, color: AppColors.info),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: variable.nameController,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    hintText: '변수명',
                    hintStyle: TextStyle(color: AppColors.textMuted),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    border: InputBorder.none,
                    prefixText: '{{',
                    suffixText: '}}',
                    prefixStyle: TextStyle(color: AppColors.textMuted, fontSize: 13),
                    suffixStyle: TextStyle(color: AppColors.textMuted, fontSize: 13),
                  ),
                ),
                const Divider(height: 8),
                TextField(
                  controller: variable.valueController,
                  maxLines: 2,
                  minLines: 1,
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: '값을 입력하세요',
                    hintStyle: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.6)),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    border: InputBorder.none,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const FaIcon(FontAwesomeIcons.xmark, size: 12),
            onPressed: () => _removeVariable(index),
            color: AppColors.textMuted,
          ),
        ],
      ),
    );
  }

  Widget _buildOutputTab() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              const Text('출력 형식:', style: TextStyle(fontSize: 13)),
              const SizedBox(width: 12),
              ..._outputFormats.map((format) {
                final isSelected = _outputFormat == format;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(format, style: const TextStyle(fontSize: 12)),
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
                  ),
                );
              }),
              const Spacer(),
              if (_generatedOutput.isNotEmpty)
                IconButton(
                  icon: const FaIcon(FontAwesomeIcons.copy, size: 14),
                  onPressed: _copyOutput,
                  color: AppColors.textMuted,
                  tooltip: '복사',
                ),
            ],
          ),
        ),
        Expanded(
          child: _generatedOutput.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FaIcon(FontAwesomeIcons.fileCode, size: 48, color: AppColors.textMuted.withValues(alpha: 0.3)),
                      const SizedBox(height: 16),
                      Text('생성된 출력이 없습니다', style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
                      const SizedBox(height: 8),
                      Text(
                        '메시지를 작성하고 "생성" 버튼을 클릭하세요',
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
                        fontSize: 13,
                        color: Color(0xFFD4D4D4),
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
