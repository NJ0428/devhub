import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class _AIProvider {
  final String name;
  final String baseUrl;
  final List<String> models;
  final IconData icon;
  final Color color;

  const _AIProvider({
    required this.name,
    required this.baseUrl,
    required this.models,
    required this.icon,
    required this.color,
  });
}

class AiApiTesterScreen extends StatefulWidget {
  const AiApiTesterScreen({super.key});

  @override
  State<AiApiTesterScreen> createState() => _AiApiTesterScreenState();
}

class _AiApiTesterScreenState extends State<AiApiTesterScreen> {
  final TextEditingController _apiKeyController = TextEditingController();
  final TextEditingController _systemPromptController = TextEditingController();
  final TextEditingController _userPromptController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();

  final List<_AIProvider> _providers = [
    _AIProvider(
      name: 'OpenAI',
      baseUrl: 'https://api.openai.com/v1/chat/completions',
      models: ['gpt-4o', 'gpt-4o-mini', 'gpt-4-turbo', 'gpt-4', 'gpt-3.5-turbo'],
      icon: FontAwesomeIcons.brain,
      color: const Color(0xFF10A37F),
    ),
    _AIProvider(
      name: 'Anthropic',
      baseUrl: 'https://api.anthropic.com/v1/messages',
      models: ['claude-sonnet-4-20250514', 'claude-3-5-sonnet-20241022', 'claude-3-5-haiku-20241022', 'claude-3-opus-20240229'],
      icon: FontAwesomeIcons.a,
      color: const Color(0xFFD97706),
    ),
    _AIProvider(
      name: 'Google AI',
      baseUrl: 'https://generativelanguage.googleapis.com/v1beta/models',
      models: ['gemini-1.5-pro', 'gemini-1.5-flash', 'gemini-1.0-pro'],
      icon: FontAwesomeIcons.google,
      color: const Color(0xFF4285F4),
    ),
    _AIProvider(
      name: 'Groq',
      baseUrl: 'https://api.groq.com/openai/v1/chat/completions',
      models: ['llama-3.3-70b-versatile', 'llama-3.1-8b-instant', 'mixtral-8x7b-32768'],
      icon: FontAwesomeIcons.bolt,
      color: const Color(0xFFF55036),
    ),
  ];

  int _selectedProviderIndex = 0;
  String? _selectedModel;
  bool _isLoading = false;
  String _response = '';
  String _errorMessage = '';
  int _responseTime = 0;
  int _inputTokens = 0;
  int _outputTokens = 0;
  double _temperature = 0.7;
  int _maxTokens = 1024;
  bool _showApiKey = false;

  @override
  void initState() {
    super.initState();
    _selectedModel = _providers[0].models[0];
    _systemPromptController.text = 'You are a helpful assistant.';
    _userPromptController.text = 'Hello! How are you today?';
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _systemPromptController.dispose();
    _userPromptController.dispose();
    super.dispose();
  }

  _AIProvider get _currentProvider => _providers[_selectedProviderIndex];

  Future<void> _sendRequest() async {
    if (_apiKeyController.text.trim().isEmpty) {
      setState(() => _errorMessage = 'API 키를 입력해주세요.');
      return;
    }
    if (_userPromptController.text.trim().isEmpty) {
      setState(() => _errorMessage = '프롬프트를 입력해주세요.');
      return;
    }

    setState(() {
      _isLoading = true;
      _response = '';
      _errorMessage = '';
      _inputTokens = 0;
      _outputTokens = 0;
    });

    final stopwatch = Stopwatch()..start();

    try {
      late http.Response response;
      final apiKey = _apiKeyController.text.trim();

      switch (_currentProvider.name) {
        case 'OpenAI':
        case 'Groq':
          response = await _sendOpenAIRequest(apiKey);
          break;
        case 'Anthropic':
          response = await _sendAnthropicRequest(apiKey);
          break;
        case 'Google AI':
          response = await _sendGoogleRequest(apiKey);
          break;
        default:
          throw Exception('지원하지 않는 제공자입니다.');
      }

      stopwatch.stop();
      _responseTime = stopwatch.elapsedMilliseconds;

      if (response.statusCode == 200) {
        _parseResponse(response.body);
        _db.insertHistory(
          toolType: 'AI 도구',
          toolName: 'AI API 테스터',
          inputData: '${_currentProvider.name} - $_selectedModel',
          outputData: '성공 (${_responseTime}ms)',
        );
      } else {
        final errorBody = jsonDecode(response.body);
        setState(() {
          _errorMessage = 'Error ${response.statusCode}: ${_extractErrorMessage(errorBody)}';
        });
      }
    } catch (e) {
      stopwatch.stop();
      setState(() {
        _errorMessage = '요청 실패: $e';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<http.Response> _sendOpenAIRequest(String apiKey) async {
    return await http.post(
      Uri.parse(_currentProvider.baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': _selectedModel,
        'messages': [
          if (_systemPromptController.text.isNotEmpty)
            {'role': 'system', 'content': _systemPromptController.text},
          {'role': 'user', 'content': _userPromptController.text},
        ],
        'temperature': _temperature,
        'max_tokens': _maxTokens,
      }),
    );
  }

  Future<http.Response> _sendAnthropicRequest(String apiKey) async {
    return await http.post(
      Uri.parse(_currentProvider.baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': apiKey,
        'anthropic-version': '2023-06-01',
      },
      body: jsonEncode({
        'model': _selectedModel,
        'max_tokens': _maxTokens,
        'system': _systemPromptController.text,
        'messages': [
          {'role': 'user', 'content': _userPromptController.text},
        ],
      }),
    );
  }

  Future<http.Response> _sendGoogleRequest(String apiKey) async {
    final url = '${_currentProvider.baseUrl}/$_selectedModel:generateContent?key=$apiKey';
    return await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': _userPromptController.text}
            ]
          }
        ],
        'generationConfig': {
          'temperature': _temperature,
          'maxOutputTokens': _maxTokens,
        },
        if (_systemPromptController.text.isNotEmpty)
          'systemInstruction': {
            'parts': [
              {'text': _systemPromptController.text}
            ]
          },
      }),
    );
  }

  void _parseResponse(String body) {
    final json = jsonDecode(body);
    String content = '';

    switch (_currentProvider.name) {
      case 'OpenAI':
      case 'Groq':
        content = json['choices']?[0]?['message']?['content'] ?? '';
        _inputTokens = json['usage']?['prompt_tokens'] ?? 0;
        _outputTokens = json['usage']?['completion_tokens'] ?? 0;
        break;
      case 'Anthropic':
        final contentList = json['content'] as List?;
        if (contentList != null && contentList.isNotEmpty) {
          content = contentList[0]['text'] ?? '';
        }
        _inputTokens = json['usage']?['input_tokens'] ?? 0;
        _outputTokens = json['usage']?['output_tokens'] ?? 0;
        break;
      case 'Google AI':
        content = json['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '';
        _inputTokens = json['usageMetadata']?['promptTokenCount'] ?? 0;
        _outputTokens = json['usageMetadata']?['candidatesTokenCount'] ?? 0;
        break;
    }

    setState(() {
      _response = content;
    });
  }

  String _extractErrorMessage(Map<String, dynamic> errorBody) {
    if (errorBody.containsKey('error')) {
      final error = errorBody['error'];
      if (error is Map) {
        return error['message'] ?? error.toString();
      }
      return error.toString();
    }
    return errorBody.toString();
  }

  void _clearAll() {
    setState(() {
      _userPromptController.clear();
      _response = '';
      _errorMessage = '';
      _inputTokens = 0;
      _outputTokens = 0;
      _responseTime = 0;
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
            const SizedBox(height: 20),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth <= 0) return const SizedBox.shrink();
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
                          _buildInputPanel(),
                          const SizedBox(height: 20),
                          _buildOutputPanel(),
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
          child: const FaIcon(FontAwesomeIcons.flask, color: Color(0xFF8B5CF6), size: 24),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('AI API 테스터', style: AppTextStyles.heading3),
            Text(
              'OpenAI, Anthropic, Google AI 등 다양한 AI API를 테스트합니다',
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
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
              child: Row(
                children: [
                  const Text('설정', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  const Spacer(),
                  _buildToolButton(icon: FontAwesomeIcons.trashCan, tooltip: '초기화', onPressed: _clearAll),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Provider Selection
                  const Text('AI 제공자', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _providers.asMap().entries.map((entry) {
                      final index = entry.key;
                      final provider = entry.value;
                      final isSelected = index == _selectedProviderIndex;
                      return InkWell(
                        onTap: () {
                          setState(() {
                            _selectedProviderIndex = index;
                            _selectedModel = provider.models[0];
                          });
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? provider.color.withValues(alpha: 0.1) : AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected ? provider.color : AppColors.border,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FaIcon(provider.icon, size: 14, color: isSelected ? provider.color : AppColors.textMuted),
                              const SizedBox(width: 8),
                              Text(
                                provider.name,
                                style: TextStyle(
                                  color: isSelected ? provider.color : AppColors.textPrimary,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Model Selection
                  const Text('모델', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 8),
                  InputDecorator(
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedModel,
                        isExpanded: true,
                        items: _currentProvider.models.map((model) {
                          return DropdownMenuItem(value: model, child: Text(model, style: const TextStyle(fontSize: 13)));
                        }).toList(),
                        onChanged: (value) => setState(() => _selectedModel = value),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // API Key
                  const Text('API 키', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _apiKeyController,
                    obscureText: !_showApiKey,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                    decoration: InputDecoration(
                      hintText: '${_currentProvider.name} API 키를 입력하세요',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      suffixIcon: IconButton(
                        icon: FaIcon(_showApiKey ? FontAwesomeIcons.eyeSlash : FontAwesomeIcons.eye, size: 14),
                        onPressed: () => setState(() => _showApiKey = !_showApiKey),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Parameters
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Temperature: ${_temperature.toStringAsFixed(1)}', style: const TextStyle(fontSize: 12)),
                            Slider(
                              value: _temperature,
                              min: 0,
                              max: 2,
                              divisions: 20,
                              onChanged: (value) => setState(() => _temperature = value),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Max Tokens: $_maxTokens', style: const TextStyle(fontSize: 12)),
                            Slider(
                              value: _maxTokens.toDouble(),
                              min: 100,
                              max: 4096,
                              divisions: 40,
                              onChanged: (value) => setState(() => _maxTokens = value.toInt()),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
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
                  const Text('사용자 프롬프트', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _userPromptController,
                    maxLines: 4,
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: '질문이나 요청을 입력하세요...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Send Button
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _sendRequest,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const FaIcon(FontAwesomeIcons.paperPlane, size: 14),
                    label: Text(_isLoading ? '요청 중...' : '요청 보내기'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _currentProvider.color,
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
                const Text('응답', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const Spacer(),
                if (_response.isNotEmpty)
                  _buildToolButton(
                    icon: FontAwesomeIcons.copy,
                    tooltip: '복사',
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: _response));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('복사되었습니다'), duration: Duration(seconds: 2)),
                      );
                    },
                  ),
              ],
            ),
          ),
          // Stats
          if (_responseTime > 0 || _inputTokens > 0 || _outputTokens > 0)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                border: const Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  _buildStatChip(FontAwesomeIcons.clock, '${_responseTime}ms', '응답시간'),
                  _buildStatChip(FontAwesomeIcons.arrowUp, '$_inputTokens', '입력 토큰'),
                  _buildStatChip(FontAwesomeIcons.arrowDown, '$_outputTokens', '출력 토큰'),
                  _buildStatChip(FontAwesomeIcons.calculator, '${_inputTokens + _outputTokens}', '총 토큰'),
                ],
              ),
            ),
          // Response Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _errorMessage.isNotEmpty
                  ? Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const FaIcon(FontAwesomeIcons.circleExclamation, size: 14, color: AppColors.danger),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _errorMessage,
                              style: const TextStyle(color: AppColors.danger, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    )
                  : _response.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              FaIcon(
                                FontAwesomeIcons.robot,
                                size: 48,
                                color: AppColors.textMuted.withValues(alpha: 0.3),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'AI 응답이 여기에 표시됩니다',
                                style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                              ),
                            ],
                          ),
                        )
                      : SelectableText(
                          _response,
                          style: const TextStyle(fontSize: 14, height: 1.6),
                        ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FaIcon(icon, size: 10, color: AppColors.textMuted),
          const SizedBox(width: 6),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildToolButton({required IconData icon, required String tooltip, VoidCallback? onPressed}) {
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
