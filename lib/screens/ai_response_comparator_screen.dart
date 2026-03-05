import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class _AIModel {
  final String id;
  final String name;
  final String provider;
  final String baseUrl;
  final Color color;
  final IconData icon;
  bool enabled;
  String apiKey;

  _AIModel({
    required this.id,
    required this.name,
    required this.provider,
    required this.baseUrl,
    required this.color,
    required this.icon,
    this.enabled = false,
    this.apiKey = '',
  });
}

class _ModelResponse {
  final String modelId;
  final String modelName;
  final Color color;
  String response;
  String error;
  int responseTime;
  int inputTokens;
  int outputTokens;
  bool isLoading;

  _ModelResponse({
    required this.modelId,
    required this.modelName,
    required this.color,
    this.response = '',
    this.error = '',
    this.responseTime = 0,
    this.inputTokens = 0,
    this.outputTokens = 0,
    this.isLoading = false,
  });
}

class AiResponseComparatorScreen extends StatefulWidget {
  const AiResponseComparatorScreen({super.key});

  @override
  State<AiResponseComparatorScreen> createState() => _AiResponseComparatorScreenState();
}

class _AiResponseComparatorScreenState extends State<AiResponseComparatorScreen> {
  final TextEditingController _promptController = TextEditingController();
  final TextEditingController _systemPromptController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();
  final Map<String, TextEditingController> _apiKeyControllers = {};

  final List<_AIModel> _models = [
    _AIModel(
      id: 'gpt-4o',
      name: 'GPT-4o',
      provider: 'OpenAI',
      baseUrl: 'https://api.openai.com/v1/chat/completions',
      color: const Color(0xFF10A37F),
      icon: FontAwesomeIcons.brain,
    ),
    _AIModel(
      id: 'gpt-4o-mini',
      name: 'GPT-4o mini',
      provider: 'OpenAI',
      baseUrl: 'https://api.openai.com/v1/chat/completions',
      color: const Color(0xFF10A37F),
      icon: FontAwesomeIcons.brain,
    ),
    _AIModel(
      id: 'claude-sonnet-4-20250514',
      name: 'Claude Sonnet 4',
      provider: 'Anthropic',
      baseUrl: 'https://api.anthropic.com/v1/messages',
      color: const Color(0xFFD97706),
      icon: FontAwesomeIcons.a,
    ),
    _AIModel(
      id: 'claude-3-5-haiku-20241022',
      name: 'Claude 3.5 Haiku',
      provider: 'Anthropic',
      baseUrl: 'https://api.anthropic.com/v1/messages',
      color: const Color(0xFFD97706),
      icon: FontAwesomeIcons.a,
    ),
    _AIModel(
      id: 'gemini-1.5-flash',
      name: 'Gemini 1.5 Flash',
      provider: 'Google',
      baseUrl: 'https://generativelanguage.googleapis.com/v1beta/models',
      color: const Color(0xFF4285F4),
      icon: FontAwesomeIcons.google,
    ),
    _AIModel(
      id: 'gemini-1.5-pro',
      name: 'Gemini 1.5 Pro',
      provider: 'Google',
      baseUrl: 'https://generativelanguage.googleapis.com/v1beta/models',
      color: const Color(0xFF4285F4),
      icon: FontAwesomeIcons.google,
    ),
    _AIModel(
      id: 'llama-3.3-70b-versatile',
      name: 'Llama 3.3 70B',
      provider: 'Groq',
      baseUrl: 'https://api.groq.com/openai/v1/chat/completions',
      color: const Color(0xFFF55036),
      icon: FontAwesomeIcons.bolt,
    ),
  ];

  final List<_ModelResponse> _responses = [];
  bool _isComparing = false;
  bool _showApiKeys = false;

  @override
  void initState() {
    super.initState();
    _systemPromptController.text = 'You are a helpful assistant.';
    _promptController.text = '한국의 수도는 어디인가요? 간단히 답변해주세요.';

    // Initialize API key controllers
    for (final provider in ['OpenAI', 'Anthropic', 'Google', 'Groq']) {
      _apiKeyControllers[provider] = TextEditingController();
    }
  }

  @override
  void dispose() {
    _promptController.dispose();
    _systemPromptController.dispose();
    for (final controller in _apiKeyControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  List<_AIModel> get _enabledModels => _models.where((m) => m.enabled).toList();

  Future<void> _compareAll() async {
    if (_promptController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('프롬프트를 입력해주세요')),
      );
      return;
    }

    final enabledModels = _enabledModels;
    if (enabledModels.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('최소 1개 이상의 모델을 선택해주세요')),
      );
      return;
    }

    // Check API keys
    for (final model in enabledModels) {
      final apiKey = _apiKeyControllers[model.provider]?.text ?? '';
      if (apiKey.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${model.provider} API 키를 입력해주세요')),
        );
        return;
      }
    }

    setState(() {
      _isComparing = true;
      _responses.clear();
      for (final model in enabledModels) {
        _responses.add(_ModelResponse(
          modelId: model.id,
          modelName: model.name,
          color: model.color,
          isLoading: true,
        ));
      }
    });

    // Send requests in parallel
    final futures = <Future>[];
    for (int i = 0; i < enabledModels.length; i++) {
      futures.add(_sendRequest(enabledModels[i], i));
    }

    await Future.wait(futures);

    setState(() => _isComparing = false);

    _db.insertHistory(
      toolType: 'AI 도구',
      toolName: 'AI 응답 비교기',
      inputData: '${enabledModels.length} models compared',
      outputData: _responses.where((r) => r.error.isEmpty).length.toString() + ' succeeded',
    );
  }

  Future<void> _sendRequest(_AIModel model, int responseIndex) async {
    final stopwatch = Stopwatch()..start();
    final apiKey = _apiKeyControllers[model.provider]?.text ?? '';

    try {
      late http.Response response;

      switch (model.provider) {
        case 'OpenAI':
        case 'Groq':
          response = await http.post(
            Uri.parse(model.baseUrl),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: jsonEncode({
              'model': model.id,
              'messages': [
                if (_systemPromptController.text.isNotEmpty)
                  {'role': 'system', 'content': _systemPromptController.text},
                {'role': 'user', 'content': _promptController.text},
              ],
              'max_tokens': 1024,
            }),
          );
          break;
        case 'Anthropic':
          response = await http.post(
            Uri.parse(model.baseUrl),
            headers: {
              'Content-Type': 'application/json',
              'x-api-key': apiKey,
              'anthropic-version': '2023-06-01',
            },
            body: jsonEncode({
              'model': model.id,
              'max_tokens': 1024,
              'system': _systemPromptController.text,
              'messages': [
                {'role': 'user', 'content': _promptController.text},
              ],
            }),
          );
          break;
        case 'Google':
          final url = '${model.baseUrl}/${model.id}:generateContent?key=$apiKey';
          response = await http.post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': _promptController.text}
                  ]
                }
              ],
              'generationConfig': {'maxOutputTokens': 1024},
              if (_systemPromptController.text.isNotEmpty)
                'systemInstruction': {
                  'parts': [
                    {'text': _systemPromptController.text}
                  ]
                },
            }),
          );
          break;
      }

      stopwatch.stop();

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        String content = '';
        int inputTokens = 0;
        int outputTokens = 0;

        switch (model.provider) {
          case 'OpenAI':
          case 'Groq':
            content = json['choices']?[0]?['message']?['content'] ?? '';
            inputTokens = json['usage']?['prompt_tokens'] ?? 0;
            outputTokens = json['usage']?['completion_tokens'] ?? 0;
            break;
          case 'Anthropic':
            final contentList = json['content'] as List?;
            if (contentList != null && contentList.isNotEmpty) {
              content = contentList[0]['text'] ?? '';
            }
            inputTokens = json['usage']?['input_tokens'] ?? 0;
            outputTokens = json['usage']?['output_tokens'] ?? 0;
            break;
          case 'Google':
            content = json['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '';
            inputTokens = json['usageMetadata']?['promptTokenCount'] ?? 0;
            outputTokens = json['usageMetadata']?['candidatesTokenCount'] ?? 0;
            break;
        }

        setState(() {
          _responses[responseIndex].response = content;
          _responses[responseIndex].responseTime = stopwatch.elapsedMilliseconds;
          _responses[responseIndex].inputTokens = inputTokens;
          _responses[responseIndex].outputTokens = outputTokens;
          _responses[responseIndex].isLoading = false;
        });
      } else {
        final errorBody = jsonDecode(response.body);
        String errorMsg = 'Error ${response.statusCode}';
        if (errorBody['error'] != null) {
          errorMsg = errorBody['error']['message'] ?? errorBody['error'].toString();
        }
        setState(() {
          _responses[responseIndex].error = errorMsg;
          _responses[responseIndex].responseTime = stopwatch.elapsedMilliseconds;
          _responses[responseIndex].isLoading = false;
        });
      }
    } catch (e) {
      stopwatch.stop();
      setState(() {
        _responses[responseIndex].error = e.toString();
        _responses[responseIndex].responseTime = stopwatch.elapsedMilliseconds;
        _responses[responseIndex].isLoading = false;
      });
    }
  }

  void _clearAll() {
    setState(() {
      _responses.clear();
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
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth <= 0) return const SizedBox.shrink();
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: constraints.maxWidth >= 1200 ? 360 : 300,
                        child: _buildSettingsPanel(),
                      ),
                      const SizedBox(width: 20),
                      Expanded(child: _buildResultsPanel()),
                    ],
                  );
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
          child: const FaIcon(FontAwesomeIcons.codeBranch, color: Color(0xFF8B5CF6), size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('AI 응답 비교기', style: AppTextStyles.heading3),
              Text(
                '같은 프롬프트로 여러 AI 모델의 응답을 비교합니다',
                style: TextStyle(color: AppColors.textMuted, fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsPanel() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
              child: const Text('설정', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Model Selection
                  Row(
                    children: [
                      const Text('모델 선택', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      const Spacer(),
                      Text(
                        '${_enabledModels.length}개 선택됨',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ..._buildModelGroups(),
                  const SizedBox(height: 16),

                  // API Keys
                  Row(
                    children: [
                      const Text('API 키', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      const Spacer(),
                      IconButton(
                        icon: FaIcon(
                          _showApiKeys ? FontAwesomeIcons.eyeSlash : FontAwesomeIcons.eye,
                          size: 12,
                        ),
                        onPressed: () => setState(() => _showApiKeys = !_showApiKeys),
                        color: AppColors.textMuted,
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ..._buildApiKeyFields(),
                  const SizedBox(height: 16),

                  // System Prompt
                  const Text('시스템 프롬프트', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _systemPromptController,
                    maxLines: 2,
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'AI의 역할을 정의하세요...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // User Prompt
                  const Text('프롬프트', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _promptController,
                    maxLines: 4,
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: '비교할 프롬프트를 입력하세요...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Compare Button
                  ElevatedButton.icon(
                    onPressed: _isComparing ? null : _compareAll,
                    icon: _isComparing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const FaIcon(FontAwesomeIcons.scaleBalanced, size: 14),
                    label: Text(_isComparing ? '비교 중...' : '비교 시작'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B5CF6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildModelGroups() {
    final providers = <String, List<_AIModel>>{};
    for (final model in _models) {
      providers.putIfAbsent(model.provider, () => []).add(model);
    }

    return providers.entries.map((entry) {
      final provider = entry.key;
      final models = entry.value;
      final color = models.first.color;

      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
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
                FaIcon(models.first.icon, size: 12, color: color),
                const SizedBox(width: 8),
                Text(provider, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: color)),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: models.map((model) {
                return FilterChip(
                  label: Text(model.name.replaceAll(provider, '').trim(), style: const TextStyle(fontSize: 11)),
                  selected: model.enabled,
                  onSelected: (selected) => setState(() => model.enabled = selected),
                  selectedColor: color.withValues(alpha: 0.2),
                  checkmarkColor: color,
                  visualDensity: VisualDensity.compact,
                );
              }).toList(),
            ),
          ],
        ),
      );
    }).toList();
  }

  List<Widget> _buildApiKeyFields() {
    final providers = ['OpenAI', 'Anthropic', 'Google', 'Groq'];
    return providers.map((provider) {
      final hasEnabledModel = _models.any((m) => m.provider == provider && m.enabled);
      if (!hasEnabledModel) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TextField(
          controller: _apiKeyControllers[provider],
          obscureText: !_showApiKeys,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          decoration: InputDecoration(
            labelText: provider,
            labelStyle: const TextStyle(fontSize: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            isDense: true,
          ),
        ),
      );
    }).toList();
  }

  Widget _buildResultsPanel() {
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
                const Text('응답 비교', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const Spacer(),
                if (_responses.isNotEmpty)
                  TextButton.icon(
                    onPressed: _clearAll,
                    icon: const FaIcon(FontAwesomeIcons.trashCan, size: 12),
                    label: const Text('초기화', style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
          ),
          Expanded(
            child: _responses.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(FontAwesomeIcons.scaleBalanced, size: 48, color: AppColors.textMuted.withValues(alpha: 0.3)),
                        const SizedBox(height: 16),
                        Text('모델을 선택하고 비교를 시작하세요', style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
                      ],
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount = constraints.maxWidth >= 800 ? 2 : 1;
                      return GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: constraints.maxWidth >= 800 ? 1.2 : 1.5,
                        ),
                        itemCount: _responses.length,
                        itemBuilder: (context, index) => _buildResponseCard(_responses[index]),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildResponseCard(_ModelResponse response) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: response.color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: response.color.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(9)),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: response.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  response.modelName,
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: response.color),
                ),
                const Spacer(),
                if (!response.isLoading && response.error.isEmpty)
                  IconButton(
                    icon: const FaIcon(FontAwesomeIcons.copy, size: 12),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: response.response));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('복사되었습니다'), duration: Duration(seconds: 1)),
                      );
                    },
                    color: AppColors.textMuted,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    padding: EdgeInsets.zero,
                  ),
              ],
            ),
          ),
          // Stats
          if (!response.isLoading && response.error.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
              child: Wrap(
                spacing: 12,
                children: [
                  _buildStatChip(FontAwesomeIcons.clock, '${response.responseTime}ms'),
                  _buildStatChip(FontAwesomeIcons.arrowUp, '${response.inputTokens}'),
                  _buildStatChip(FontAwesomeIcons.arrowDown, '${response.outputTokens}'),
                ],
              ),
            ),
          // Content
          Expanded(
            child: response.isLoading
                ? const Center(child: CircularProgressIndicator())
                : response.error.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(12),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.danger.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const FaIcon(FontAwesomeIcons.circleExclamation, size: 12, color: AppColors.danger),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  response.error,
                                  style: const TextStyle(color: AppColors.danger, fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(12),
                        child: SelectableText(
                          response.response,
                          style: const TextStyle(fontSize: 13, height: 1.5),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FaIcon(icon, size: 10, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
