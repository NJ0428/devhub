import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class LoremIpsumScreen extends StatefulWidget {
  const LoremIpsumScreen({super.key});

  @override
  State<LoremIpsumScreen> createState() => _LoremIpsumScreenState();
}

class _LoremIpsumScreenState extends State<LoremIpsumScreen> {
  final DatabaseHelper _db = DatabaseHelper();
  final Random _random = Random();

  String _generatedText = '';
  int _count = 3;
  String _type = 'paragraphs';
  bool _startWithLorem = true;

  static const List<String> _words = [
    'lorem', 'ipsum', 'dolor', 'sit', 'amet', 'consectetur', 'adipiscing', 'elit',
    'sed', 'do', 'eiusmod', 'tempor', 'incididunt', 'ut', 'labore', 'et', 'dolore',
    'magna', 'aliqua', 'enim', 'ad', 'minim', 'veniam', 'quis', 'nostrud',
    'exercitation', 'ullamco', 'laboris', 'nisi', 'aliquip', 'ex', 'ea', 'commodo',
    'consequat', 'duis', 'aute', 'irure', 'in', 'reprehenderit', 'voluptate',
    'velit', 'esse', 'cillum', 'fugiat', 'nulla', 'pariatur', 'excepteur', 'sint',
    'occaecat', 'cupidatat', 'non', 'proident', 'sunt', 'culpa', 'qui', 'officia',
    'deserunt', 'mollit', 'anim', 'id', 'est', 'laborum', 'perspiciatis', 'unde',
    'omnis', 'iste', 'natus', 'error', 'voluptatem', 'accusantium', 'doloremque',
    'laudantium', 'totam', 'rem', 'aperiam', 'eaque', 'ipsa', 'quae', 'ab', 'illo',
    'inventore', 'veritatis', 'quasi', 'architecto', 'beatae', 'vitae', 'dicta',
  ];

  @override
  void initState() {
    super.initState();
    _generate();
  }

  void _generate() {
    String result;

    switch (_type) {
      case 'words':
        result = _generateWords(_count);
        break;
      case 'sentences':
        result = _generateSentences(_count);
        break;
      case 'paragraphs':
      default:
        result = _generateParagraphs(_count);
        break;
    }

    setState(() {
      _generatedText = result;
    });

    _db.insertHistory(
      toolType: '유틸리티',
      toolName: 'Lorem Ipsum 생성기',
      inputData: 'Type: $_type, Count: $_count',
      outputData: result.substring(0, min(100, result.length)),
    );
  }

  String _generateWords(int count) {
    List<String> words = [];
    for (int i = 0; i < count; i++) {
      if (i == 0 && _startWithLorem) {
        words.add('Lorem');
      } else {
        words.add(_words[_random.nextInt(_words.length)]);
      }
    }
    return words.join(' ');
  }

  String _generateSentences(int count) {
    List<String> sentences = [];
    for (int i = 0; i < count; i++) {
      final wordCount = _random.nextInt(10) + 8;
      List<String> words = [];
      for (int j = 0; j < wordCount; j++) {
        if (i == 0 && j == 0 && _startWithLorem) {
          words.add('Lorem');
        } else if (j == 0) {
          words.add(_capitalize(_words[_random.nextInt(_words.length)]));
        } else {
          words.add(_words[_random.nextInt(_words.length)]);
        }
      }
      sentences.add('${words.join(' ')}.');
    }
    return sentences.join(' ');
  }

  String _generateParagraphs(int count) {
    List<String> paragraphs = [];
    for (int i = 0; i < count; i++) {
      final sentenceCount = _random.nextInt(4) + 4;
      List<String> sentences = [];
      for (int j = 0; j < sentenceCount; j++) {
        final wordCount = _random.nextInt(10) + 8;
        List<String> words = [];
        for (int k = 0; k < wordCount; k++) {
          if (i == 0 && j == 0 && k == 0 && _startWithLorem) {
            words.add('Lorem');
          } else if (k == 0) {
            words.add(_capitalize(_words[_random.nextInt(_words.length)]));
          } else {
            words.add(_words[_random.nextInt(_words.length)]);
          }
        }
        sentences.add('${words.join(' ')}.');
      }
      paragraphs.add(sentences.join(' '));
    }
    return paragraphs.join('\n\n');
  }

  String _capitalize(String word) {
    return word[0].toUpperCase() + word.substring(1);
  }

  void _copyToClipboard() {
    Clipboard.setData(ClipboardData(text: _generatedText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('클립보드에 복사되었습니다'), duration: Duration(seconds: 2)),
    );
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
                        SizedBox(width: 350, child: _buildOptionsPanel()),
                        const SizedBox(width: 20),
                        Expanded(child: _buildResultPanel()),
                      ],
                    );
                  } else {
                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildOptionsPanel(),
                          const SizedBox(height: 20),
                          SizedBox(height: 400, child: _buildResultPanel()),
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
            color: AppColors.warning.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const FaIcon(FontAwesomeIcons.paragraph, color: AppColors.warning, size: 24),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Lorem Ipsum 생성기', style: AppTextStyles.heading3),
            Text(
              '더미 텍스트 Lorem Ipsum을 생성합니다',
              style: TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOptionsPanel() {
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
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
            child: const Text('옵션', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Type selection
                const Text('생성 단위', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    _buildTypeChip('words', '단어'),
                    _buildTypeChip('sentences', '문장'),
                    _buildTypeChip('paragraphs', '문단'),
                  ],
                ),
                const SizedBox(height: 20),

                // Count
                Text('개수: $_count', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                Slider(
                  value: _count.toDouble(),
                  min: 1,
                  max: _type == 'words' ? 100 : (_type == 'sentences' ? 20 : 10),
                  divisions: _type == 'words' ? 99 : (_type == 'sentences' ? 19 : 9),
                  label: _count.toString(),
                  activeColor: AppColors.warning,
                  onChanged: (value) {
                    setState(() => _count = value.toInt());
                  },
                ),
                const SizedBox(height: 16),

                // Options
                Row(
                  children: [
                    Checkbox(
                      value: _startWithLorem,
                      onChanged: (v) => setState(() => _startWithLorem = v ?? true),
                      activeColor: AppColors.warning,
                    ),
                    const Text('"Lorem ipsum..."으로 시작', style: TextStyle(fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 16),

                // Generate button
                ElevatedButton.icon(
                  onPressed: _generate,
                  icon: const FaIcon(FontAwesomeIcons.rotate, size: 14),
                  label: const Text('생성'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.warning,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeChip(String value, String label) {
    final isSelected = _type == value;
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : AppColors.textPrimary)),
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          _type = value;
          // Reset count based on type
          if (value == 'words') {
            _count = min(_count, 100);
          } else if (value == 'sentences') {
            _count = min(_count, 20);
          } else {
            _count = min(_count, 10);
          }
        });
      },
      selectedColor: AppColors.warning,
      backgroundColor: AppColors.background,
    );
  }

  Widget _buildResultPanel() {
    final wordCount = _generatedText.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    final charCount = _generatedText.length;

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
                const Text('생성된 텍스트', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(width: 8),
                _buildStatChip('$wordCount 단어'),
                const SizedBox(width: 4),
                _buildStatChip('$charCount 자'),
                const Spacer(),
                TextButton.icon(
                  onPressed: _copyToClipboard,
                  icon: const FaIcon(FontAwesomeIcons.copy, size: 12),
                  label: const Text('복사'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: SelectableText(
                _generatedText,
                style: const TextStyle(fontSize: 14, height: 1.6),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: const TextStyle(color: AppColors.info, fontSize: 11, fontWeight: FontWeight.w500),
      ),
    );
  }
}
