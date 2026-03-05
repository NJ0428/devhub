import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class PasswordGeneratorScreen extends StatefulWidget {
  const PasswordGeneratorScreen({super.key});

  @override
  State<PasswordGeneratorScreen> createState() => _PasswordGeneratorScreenState();
}

class _PasswordGeneratorScreenState extends State<PasswordGeneratorScreen> {
  final DatabaseHelper _db = DatabaseHelper();
  final Random _random = Random.secure();

  String _generatedPassword = '';
  int _length = 16;
  bool _includeLowercase = true;
  bool _includeUppercase = true;
  bool _includeNumbers = true;
  bool _includeSymbols = true;
  bool _excludeAmbiguous = false;
  bool _excludeSimilar = false;
  int _passwordCount = 1;
  List<String> _generatedPasswords = [];

  static const String _lowercase = 'abcdefghijklmnopqrstuvwxyz';
  static const String _uppercase = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static const String _numbers = '0123456789';
  static const String _symbols = '!@#\$%^&*()_+-=[]{}|;:,.<>?';
  static const String _ambiguous = 'l1IO0';
  static const String _similar = 'il1Lo0O';

  @override
  void initState() {
    super.initState();
    _generate();
  }

  void _generate() {
    String charset = '';

    if (_includeLowercase) charset += _lowercase;
    if (_includeUppercase) charset += _uppercase;
    if (_includeNumbers) charset += _numbers;
    if (_includeSymbols) charset += _symbols;

    if (_excludeAmbiguous) {
      for (final char in _ambiguous.split('')) {
        charset = charset.replaceAll(char, '');
      }
    }

    if (_excludeSimilar) {
      for (final char in _similar.split('')) {
        charset = charset.replaceAll(char, '');
      }
    }

    if (charset.isEmpty) {
      setState(() {
        _generatedPassword = '';
        _generatedPasswords = [];
      });
      return;
    }

    List<String> passwords = [];
    for (int i = 0; i < _passwordCount; i++) {
      final password = _generatePassword(charset);
      passwords.add(password);
    }

    setState(() {
      _generatedPassword = passwords.first;
      _generatedPasswords = passwords;
    });

    _db.insertHistory(
      toolType: '보안도구',
      toolName: '비밀번호 생성기',
      inputData: '길이: $_length, 개수: $_passwordCount',
      outputData: '생성됨 (${passwords.first.substring(0, min(4, passwords.first.length))}...)',
    );
  }

  String _generatePassword(String charset) {
    final buffer = StringBuffer();

    // Ensure at least one character from each selected type
    List<String> required = [];
    if (_includeLowercase) required.add(_lowercase[_random.nextInt(_lowercase.length)]);
    if (_includeUppercase) required.add(_uppercase[_random.nextInt(_uppercase.length)]);
    if (_includeNumbers) required.add(_numbers[_random.nextInt(_numbers.length)]);
    if (_includeSymbols) required.add(_symbols[_random.nextInt(_symbols.length)]);

    // Fill the rest randomly
    for (int i = 0; i < _length - required.length; i++) {
      buffer.write(charset[_random.nextInt(charset.length)]);
    }

    // Add required characters at random positions
    final chars = buffer.toString().split('');
    for (final req in required) {
      chars.insert(_random.nextInt(chars.length + 1), req);
    }

    // Shuffle the result
    chars.shuffle(_random);

    return chars.take(_length).join();
  }

  int _calculateStrength() {
    int score = 0;
    if (_includeLowercase) score += 20;
    if (_includeUppercase) score += 20;
    if (_includeNumbers) score += 20;
    if (_includeSymbols) score += 25;
    if (_length >= 12) score += 10;
    if (_length >= 16) score += 5;
    return min(score, 100);
  }

  Color _getStrengthColor() {
    final strength = _calculateStrength();
    if (strength < 40) return AppColors.danger;
    if (strength < 60) return AppColors.warning;
    if (strength < 80) return AppColors.info;
    return AppColors.success;
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('클립보드에 복사되었습니다'), duration: Duration(seconds: 2)),
    );
  }

  void _copyAll() {
    Clipboard.setData(ClipboardData(text: _generatedPasswords.join('\n')));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('모든 비밀번호가 복사되었습니다'), duration: Duration(seconds: 2)),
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
                        SizedBox(width: 380, child: _buildOptionsPanel()),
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
            color: AppColors.danger.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const FaIcon(FontAwesomeIcons.userShield, color: AppColors.danger, size: 24),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('비밀번호 생성기', style: AppTextStyles.heading3),
            Text(
              '안전한 랜덤 비밀번호를 생성합니다',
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
                // Length slider
                Row(
                  children: [
                    const Text('길이: ', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    Text('$_length', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.primary)),
                  ],
                ),
                Slider(
                  value: _length.toDouble(),
                  min: 4,
                  max: 64,
                  divisions: 60,
                  label: _length.toString(),
                  activeColor: AppColors.danger,
                  onChanged: (value) {
                    setState(() => _length = value.toInt());
                  },
                ),
                const SizedBox(height: 12),

                // Character options
                const Text('문자 포함', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                _buildOption('소문자 (a-z)', _includeLowercase, (v) => setState(() => _includeLowercase = v)),
                _buildOption('대문자 (A-Z)', _includeUppercase, (v) => setState(() => _includeUppercase = v)),
                _buildOption('숫자 (0-9)', _includeNumbers, (v) => setState(() => _includeNumbers = v)),
                _buildOption('특수문자 (!@#\$%...)', _includeSymbols, (v) => setState(() => _includeSymbols = v)),
                const SizedBox(height: 12),

                // Exclusion options
                const Text('제외 옵션', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                _buildOption('모호한 문자 제외 (l, 1, I, O, 0)', _excludeAmbiguous, (v) => setState(() => _excludeAmbiguous = v)),
                _buildOption('유사 문자 제외 (i, l, 1, L, o, 0, O)', _excludeSimilar, (v) => setState(() => _excludeSimilar = v)),
                const SizedBox(height: 12),

                // Count
                Row(
                  children: [
                    const Text('생성 개수: ', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(width: 8),
                    DropdownButton<int>(
                      value: _passwordCount,
                      items: [1, 5, 10, 20].map((v) => DropdownMenuItem(value: v, child: Text('$v개'))).toList(),
                      onChanged: (v) => setState(() => _passwordCount = v ?? 1),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Strength indicator
                Row(
                  children: [
                    const Text('예상 강도: ', style: TextStyle(fontSize: 13)),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: _calculateStrength() / 100,
                          minHeight: 6,
                          backgroundColor: AppColors.border,
                          valueColor: AlwaysStoppedAnimation<Color>(_getStrengthColor()),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('${_calculateStrength()}%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _getStrengthColor())),
                  ],
                ),
                const SizedBox(height: 16),

                // Generate button
                ElevatedButton.icon(
                  onPressed: _generate,
                  icon: const FaIcon(FontAwesomeIcons.rotate, size: 14),
                  label: const Text('생성'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.danger,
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

  Widget _buildOption(String label, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            height: 28,
            width: 28,
            child: Checkbox(
              value: value,
              onChanged: (v) => onChanged(v ?? false),
              activeColor: AppColors.danger,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
        ],
      ),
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
                const Text('생성된 비밀번호', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${_generatedPasswords.length}개',
                    style: const TextStyle(color: AppColors.danger, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
                const Spacer(),
                if (_generatedPasswords.length > 1)
                  TextButton.icon(
                    onPressed: _copyAll,
                    icon: const FaIcon(FontAwesomeIcons.copy, size: 12),
                    label: const Text('전체 복사'),
                    style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                  ),
              ],
            ),
          ),
          Expanded(
            child: _generatedPasswords.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(FontAwesomeIcons.key, size: 48, color: AppColors.textMuted.withValues(alpha: 0.3)),
                        const SizedBox(height: 16),
                        Text('문자 옵션을 선택하세요', style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _generatedPasswords.length,
                    itemBuilder: (context, index) {
                      final password = _generatedPasswords[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            if (_generatedPasswords.length > 1) ...[
                              Text(
                                '${index + 1}',
                                style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(width: 16),
                            ],
                            Expanded(
                              child: SelectableText(
                                password,
                                style: const TextStyle(fontFamily: 'monospace', fontSize: 14, letterSpacing: 1),
                              ),
                            ),
                            IconButton(
                              icon: const FaIcon(FontAwesomeIcons.copy, size: 14),
                              onPressed: () => _copyToClipboard(password),
                              color: AppColors.textMuted,
                              splashRadius: 18,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
