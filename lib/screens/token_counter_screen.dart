import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class _ModelPricing {
  final String name;
  final String provider;
  final double inputPricePer1M;
  final double outputPricePer1M;
  final int maxContext;
  final Color color;

  const _ModelPricing({
    required this.name,
    required this.provider,
    required this.inputPricePer1M,
    required this.outputPricePer1M,
    required this.maxContext,
    required this.color,
  });

  double get inputPricePer1K => inputPricePer1M / 1000;
  double get outputPricePer1K => outputPricePer1M / 1000;
}

class TokenCounterScreen extends StatefulWidget {
  const TokenCounterScreen({super.key});

  @override
  State<TokenCounterScreen> createState() => _TokenCounterScreenState();
}

class _TokenCounterScreenState extends State<TokenCounterScreen> {
  final TextEditingController _textController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();

  final List<_ModelPricing> _models = [
    // OpenAI
    _ModelPricing(
      name: 'GPT-4o',
      provider: 'OpenAI',
      inputPricePer1M: 2.50,
      outputPricePer1M: 10.00,
      maxContext: 128000,
      color: const Color(0xFF10A37F),
    ),
    _ModelPricing(
      name: 'GPT-4o mini',
      provider: 'OpenAI',
      inputPricePer1M: 0.15,
      outputPricePer1M: 0.60,
      maxContext: 128000,
      color: const Color(0xFF10A37F),
    ),
    _ModelPricing(
      name: 'GPT-4 Turbo',
      provider: 'OpenAI',
      inputPricePer1M: 10.00,
      outputPricePer1M: 30.00,
      maxContext: 128000,
      color: const Color(0xFF10A37F),
    ),
    // Anthropic
    _ModelPricing(
      name: 'Claude Sonnet 4',
      provider: 'Anthropic',
      inputPricePer1M: 3.00,
      outputPricePer1M: 15.00,
      maxContext: 200000,
      color: const Color(0xFFD97706),
    ),
    _ModelPricing(
      name: 'Claude 3.5 Sonnet',
      provider: 'Anthropic',
      inputPricePer1M: 3.00,
      outputPricePer1M: 15.00,
      maxContext: 200000,
      color: const Color(0xFFD97706),
    ),
    _ModelPricing(
      name: 'Claude 3.5 Haiku',
      provider: 'Anthropic',
      inputPricePer1M: 0.80,
      outputPricePer1M: 4.00,
      maxContext: 200000,
      color: const Color(0xFFD97706),
    ),
    _ModelPricing(
      name: 'Claude 3 Opus',
      provider: 'Anthropic',
      inputPricePer1M: 15.00,
      outputPricePer1M: 75.00,
      maxContext: 200000,
      color: const Color(0xFFD97706),
    ),
    // Google
    _ModelPricing(
      name: 'Gemini 1.5 Pro',
      provider: 'Google',
      inputPricePer1M: 1.25,
      outputPricePer1M: 5.00,
      maxContext: 2000000,
      color: const Color(0xFF4285F4),
    ),
    _ModelPricing(
      name: 'Gemini 1.5 Flash',
      provider: 'Google',
      inputPricePer1M: 0.075,
      outputPricePer1M: 0.30,
      maxContext: 1000000,
      color: const Color(0xFF4285F4),
    ),
    // Groq
    _ModelPricing(
      name: 'Llama 3.3 70B',
      provider: 'Groq',
      inputPricePer1M: 0.59,
      outputPricePer1M: 0.79,
      maxContext: 131072,
      color: const Color(0xFFF55036),
    ),
  ];

  int _tokenCount = 0;
  int _charCount = 0;
  int _wordCount = 0;
  int _lineCount = 0;

  @override
  void initState() {
    super.initState();
    _textController.addListener(_analyzeText);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _analyzeText() {
    final text = _textController.text;
    setState(() {
      _charCount = text.length;
      _wordCount = text.trim().isEmpty ? 0 : text.trim().split(RegExp(r'\s+')).length;
      _lineCount = text.isEmpty ? 0 : text.split('\n').length;
      _tokenCount = _estimateTokens(text);
    });
  }

  // Token estimation algorithm (approximation)
  int _estimateTokens(String text) {
    if (text.isEmpty) return 0;

    // GPT/Claude tokenization approximation
    // Average: 1 token ≈ 4 characters for English, 1-2 characters for Korean/CJK

    int tokens = 0;

    // Count CJK characters (Korean, Chinese, Japanese)
    final cjkRegex = RegExp(r'[\u3131-\u318E\uAC00-\uD7A3\u4E00-\u9FFF\u3040-\u30FF]');
    final cjkMatches = cjkRegex.allMatches(text).length;

    // CJK characters: roughly 1-2 tokens per character
    tokens += (cjkMatches * 1.5).round();

    // Remove CJK for remaining calculation
    final nonCjkText = text.replaceAll(cjkRegex, ' ');

    // Split by whitespace and punctuation
    final words = nonCjkText.split(RegExp(r'[\s\n\r\t]+'));

    for (final word in words) {
      if (word.isEmpty) continue;

      // Numbers and punctuation
      if (RegExp(r'^[\d\W]+$').hasMatch(word)) {
        tokens += (word.length / 2).ceil();
        continue;
      }

      // English words: roughly 1 token per 4 characters, minimum 1
      tokens += (word.length / 4).ceil().clamp(1, word.length);
    }

    // Add tokens for special characters and formatting
    final specialChars = RegExp(r'[{}()\[\]<>:;,."`~!@#$%^&*+=|\\/?-]');
    tokens += (specialChars.allMatches(text).length / 3).round();

    return tokens.clamp(0, text.length);
  }

  void _clearText() {
    _textController.clear();
    _db.insertHistory(
      toolType: 'AI 도구',
      toolName: '토큰 카운터',
      inputData: '$_tokenCount tokens',
    );
  }

  void _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) {
      _textController.text = data!.text!;
    }
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }

  String _formatPrice(double price) {
    if (price < 0.0001) {
      return '\$0.0000';
    } else if (price < 0.01) {
      return '\$${price.toStringAsFixed(4)}';
    } else if (price < 1) {
      return '\$${price.toStringAsFixed(3)}';
    }
    return '\$${price.toStringAsFixed(2)}';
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
                        Expanded(flex: 1, child: _buildInputPanel()),
                        const SizedBox(width: 20),
                        Expanded(flex: 1, child: _buildResultPanel()),
                      ],
                    );
                  } else {
                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildInputPanel(),
                          const SizedBox(height: 20),
                          _buildResultPanel(),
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
          child: const FaIcon(FontAwesomeIcons.calculator, color: Color(0xFF8B5CF6), size: 24),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('토큰 카운터', style: AppTextStyles.heading3),
            Text(
              '텍스트의 AI 모델별 토큰 수와 예상 비용을 계산합니다',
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
            child: Row(
              children: [
                const Text('텍스트 입력', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const Spacer(),
                _buildToolButton(icon: FontAwesomeIcons.paste, tooltip: '붙여넣기', onPressed: _pasteFromClipboard),
                _buildToolButton(icon: FontAwesomeIcons.trashCan, tooltip: '지우기', onPressed: _clearText),
              ],
            ),
          ),
          // Stats bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.background,
              border: const Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Wrap(
              spacing: 20,
              runSpacing: 8,
              children: [
                _buildStatItem(FontAwesomeIcons.coins, '$_tokenCount', '토큰'),
                _buildStatItem(FontAwesomeIcons.font, '$_charCount', '문자'),
                _buildStatItem(FontAwesomeIcons.paragraph, '$_wordCount', '단어'),
                _buildStatItem(FontAwesomeIcons.alignLeft, '$_lineCount', '줄'),
              ],
            ),
          ),
          Expanded(
            child: TextField(
              controller: _textController,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              style: const TextStyle(fontSize: 14, height: 1.6),
              decoration: const InputDecoration(
                hintText: '토큰을 계산할 텍스트를 입력하세요...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FaIcon(icon, size: 12, color: AppColors.textMuted),
        const SizedBox(width: 6),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
      ],
    );
  }

  Widget _buildResultPanel() {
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
                const Text('모델별 비용 예측', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B5CF6).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '~$_tokenCount 토큰',
                    style: const TextStyle(
                      color: Color(0xFF8B5CF6),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _tokenCount == 0
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(
                          FontAwesomeIcons.calculator,
                          size: 48,
                          color: AppColors.textMuted.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '텍스트를 입력하면 비용이 계산됩니다',
                          style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _models.length,
                    itemBuilder: (context, index) => _buildModelCard(_models[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildModelCard(_ModelPricing model) {
    final inputCost = (_tokenCount / 1000000) * model.inputPricePer1M;
    final outputCost = (_tokenCount / 1000000) * model.outputPricePer1M;
    final contextPercent = (_tokenCount / model.maxContext * 100).clamp(0, 100);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: model.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      model.name,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    Text(
                      model.provider,
                      style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      Text(
                        '입력 ',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                      ),
                      Text(
                        _formatPrice(inputCost),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: model.color,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        '출력 ',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                      ),
                      Text(
                        _formatPrice(outputCost),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Context usage bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '컨텍스트 사용량',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 10),
                  ),
                  Text(
                    '${_formatNumber(_tokenCount)} / ${_formatNumber(model.maxContext)}',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 10),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: contextPercent / 100,
                  backgroundColor: AppColors.border,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    contextPercent > 90
                        ? AppColors.danger
                        : contextPercent > 70
                            ? AppColors.warning
                            : model.color,
                  ),
                  minHeight: 4,
                ),
              ),
            ],
          ),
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
