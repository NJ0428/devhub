import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class PasswordStrengthScreen extends StatefulWidget {
  const PasswordStrengthScreen({super.key});

  @override
  State<PasswordStrengthScreen> createState() => _PasswordStrengthScreenState();
}

class _PasswordStrengthScreenState extends State<PasswordStrengthScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();

  bool _obscureText = true;
  int _strength = 0;
  String _strengthLabel = '';
  Color _strengthColor = AppColors.textMuted;
  List<_PasswordCheck> _checks = [];
  String _crackTime = '';

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void _analyzePassword() {
    final password = _passwordController.text;

    if (password.isEmpty) {
      setState(() {
        _strength = 0;
        _strengthLabel = '';
        _strengthColor = AppColors.textMuted;
        _checks = [];
        _crackTime = '';
      });
      return;
    }

    // Check criteria
    final hasLowercase = RegExp(r'[a-z]').hasMatch(password);
    final hasUppercase = RegExp(r'[A-Z]').hasMatch(password);
    final hasDigit = RegExp(r'\d').hasMatch(password);
    final hasSpecial = RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password);
    final hasMinLength = password.length >= 8;
    final hasGoodLength = password.length >= 12;
    final hasExcellentLength = password.length >= 16;
    final noRepeating = !RegExp(r'(.)\1{2,}').hasMatch(password);
    final noSequential = !_hasSequentialChars(password);
    final noCommonPatterns = !_hasCommonPatterns(password);

    _checks = [
      _PasswordCheck('최소 8자 이상', hasMinLength),
      _PasswordCheck('소문자 포함 (a-z)', hasLowercase),
      _PasswordCheck('대문자 포함 (A-Z)', hasUppercase),
      _PasswordCheck('숫자 포함 (0-9)', hasDigit),
      _PasswordCheck('특수문자 포함 (!@#\$%...)', hasSpecial),
      _PasswordCheck('12자 이상 권장', hasGoodLength),
      _PasswordCheck('연속 문자 없음 (aaa, 111)', noRepeating),
      _PasswordCheck('순차 문자 없음 (abc, 123)', noSequential),
      _PasswordCheck('일반적인 패턴 없음', noCommonPatterns),
    ];

    // Calculate strength score
    int score = 0;
    if (hasMinLength) score += 10;
    if (hasGoodLength) score += 10;
    if (hasExcellentLength) score += 10;
    if (hasLowercase) score += 10;
    if (hasUppercase) score += 15;
    if (hasDigit) score += 15;
    if (hasSpecial) score += 15;
    if (noRepeating) score += 5;
    if (noSequential) score += 5;
    if (noCommonPatterns) score += 5;

    // Determine strength level
    String label;
    Color color;
    if (score < 30) {
      label = '매우 약함';
      color = AppColors.danger;
    } else if (score < 50) {
      label = '약함';
      color = Colors.orange;
    } else if (score < 70) {
      label = '보통';
      color = AppColors.warning;
    } else if (score < 90) {
      label = '강함';
      color = AppColors.info;
    } else {
      label = '매우 강함';
      color = AppColors.success;
    }

    // Estimate crack time
    _crackTime = _estimateCrackTime(password);

    setState(() {
      _strength = score;
      _strengthLabel = label;
      _strengthColor = color;
    });

    _db.insertHistory(
      toolType: '보안도구',
      toolName: '비밀번호 강도 체커',
      inputData: '****** (${password.length}자)',
      outputData: '$label ($score점)',
    );
  }

  bool _hasSequentialChars(String password) {
    const sequences = [
      'abcdefghijklmnopqrstuvwxyz',
      'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
      '0123456789',
      'qwertyuiop',
      'asdfghjkl',
      'zxcvbnm',
    ];

    final lower = password.toLowerCase();
    for (final seq in sequences) {
      for (int i = 0; i <= seq.length - 3; i++) {
        if (lower.contains(seq.substring(i, i + 3))) {
          return true;
        }
      }
    }
    return false;
  }

  bool _hasCommonPatterns(String password) {
    final commonPatterns = [
      'password', 'qwerty', '123456', 'admin', 'letmein',
      'welcome', 'monkey', 'dragon', 'master', 'login',
      'passw0rd', 'p@ssword', 'admin123', 'root', 'user',
    ];

    final lower = password.toLowerCase();
    for (final pattern in commonPatterns) {
      if (lower.contains(pattern)) {
        return true;
      }
    }
    return false;
  }

  String _estimateCrackTime(String password) {
    // Simple entropy-based estimation
    int charsetSize = 0;
    if (RegExp(r'[a-z]').hasMatch(password)) charsetSize += 26;
    if (RegExp(r'[A-Z]').hasMatch(password)) charsetSize += 26;
    if (RegExp(r'\d').hasMatch(password)) charsetSize += 10;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) charsetSize += 32;

    if (charsetSize == 0) return '즉시';

    // Combinations = charsetSize ^ length
    final combinations = BigInt.from(charsetSize).pow(password.length);

    // Assume 10 billion guesses per second (modern GPU)
    final guessesPerSecond = BigInt.from(10000000000);
    final seconds = combinations ~/ guessesPerSecond;

    if (seconds < BigInt.from(1)) return '즉시';
    if (seconds < BigInt.from(60)) return '${seconds}초';
    if (seconds < BigInt.from(3600)) return '${seconds ~/ BigInt.from(60)}분';
    if (seconds < BigInt.from(86400)) return '${seconds ~/ BigInt.from(3600)}시간';
    if (seconds < BigInt.from(2592000)) return '${seconds ~/ BigInt.from(86400)}일';
    if (seconds < BigInt.from(31536000)) return '${seconds ~/ BigInt.from(2592000)}개월';
    if (seconds < BigInt.from(31536000000)) return '${seconds ~/ BigInt.from(31536000)}년';
    if (seconds < BigInt.from(31536000000000)) return '${seconds ~/ BigInt.from(31536000000)}천년';
    return '수조 년 이상';
  }

  void _clearAll() {
    setState(() {
      _passwordController.clear();
      _strength = 0;
      _strengthLabel = '';
      _strengthColor = AppColors.textMuted;
      _checks = [];
      _crackTime = '';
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
                  if (constraints.maxWidth >= 900) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildInputPanel()),
                        const SizedBox(width: 20),
                        Expanded(child: _buildResultPanel()),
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
            color: AppColors.danger.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const FaIcon(FontAwesomeIcons.shieldHalved, color: AppColors.danger, size: 24),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('비밀번호 강도 체커', style: AppTextStyles.heading3),
            Text(
              '비밀번호의 보안 강도를 분석하고 평가합니다',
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
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
            child: Row(
              children: [
                const Text('비밀번호 입력', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const Spacer(),
                IconButton(
                  icon: const FaIcon(FontAwesomeIcons.trashCan, size: 14),
                  onPressed: _clearAll,
                  color: AppColors.textMuted,
                  splashRadius: 18,
                  tooltip: '지우기',
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _passwordController,
                  obscureText: _obscureText,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 16),
                  decoration: InputDecoration(
                    hintText: '비밀번호를 입력하세요...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.all(16),
                    suffixIcon: IconButton(
                      icon: FaIcon(
                        _obscureText ? FontAwesomeIcons.eye : FontAwesomeIcons.eyeSlash,
                        size: 16,
                      ),
                      onPressed: () => setState(() => _obscureText = !_obscureText),
                      color: AppColors.textMuted,
                    ),
                  ),
                  onChanged: (_) => _analyzePassword(),
                ),
                const SizedBox(height: 20),

                // Strength meter
                if (_passwordController.text.isNotEmpty) ...[
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: _strength / 100,
                            minHeight: 8,
                            backgroundColor: AppColors.border,
                            valueColor: AlwaysStoppedAnimation<Color>(_strengthColor),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '$_strength점',
                        style: TextStyle(fontWeight: FontWeight.w600, color: _strengthColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: _strengthColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(
                          _strength >= 70 ? FontAwesomeIcons.shieldHalved : FontAwesomeIcons.triangleExclamation,
                          color: _strengthColor,
                          size: 18,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _strengthLabel,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _strengthColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_crackTime.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const FaIcon(FontAwesomeIcons.clock, size: 14, color: AppColors.textMuted),
                          const SizedBox(width: 8),
                          const Text('예상 크랙 시간: ', style: TextStyle(fontSize: 13)),
                          Text(
                            _crackTime,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _strengthColor),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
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
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
            child: const Text('보안 체크리스트', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          ),
          if (_checks.isEmpty)
            Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FaIcon(FontAwesomeIcons.listCheck, size: 48, color: AppColors.textMuted.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  Text('비밀번호를 입력하면\n체크리스트가 표시됩니다', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: _checks.map((check) => _buildCheckItem(check)).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCheckItem(_PasswordCheck check) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: check.passed ? AppColors.success.withValues(alpha: 0.1) : AppColors.danger.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              check.passed ? Icons.check : Icons.close,
              size: 14,
              color: check.passed ? AppColors.success : AppColors.danger,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              check.label,
              style: TextStyle(
                fontSize: 13,
                color: check.passed ? AppColors.textPrimary : AppColors.textMuted,
                decoration: check.passed ? null : TextDecoration.lineThrough,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PasswordCheck {
  final String label;
  final bool passed;

  _PasswordCheck(this.label, this.passed);
}
