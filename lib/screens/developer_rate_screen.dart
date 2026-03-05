import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class DeveloperRateScreen extends StatefulWidget {
  const DeveloperRateScreen({super.key});

  @override
  State<DeveloperRateScreen> createState() => _DeveloperRateScreenState();
}

class _DeveloperRateScreenState extends State<DeveloperRateScreen> {
  final DatabaseHelper _db = DatabaseHelper();

  double _experience = 3;
  String _selectedStack = '백엔드';
  String _selectedEmployment = '프리랜서';
  String _selectedRegion = '서울';
  List<String> _selectedSkills = [];

  bool _hasResult = false;
  _RateResult? _result;

  final Map<String, IconData> _stacks = {
    '프론트엔드': FontAwesomeIcons.desktop,
    '백엔드': FontAwesomeIcons.server,
    '모바일': FontAwesomeIcons.mobileScreen,
    '풀스택': FontAwesomeIcons.layerGroup,
    'DevOps': FontAwesomeIcons.gears,
    '데이터/AI': FontAwesomeIcons.brain,
  };

  final Map<String, List<String>> _stackSkills = {
    '프론트엔드': ['React', 'Vue', 'Angular', 'TypeScript', 'Next.js', 'Svelte'],
    '백엔드': ['Java/Spring', 'Node.js', 'Python/Django', 'Go', 'Kotlin', '.NET'],
    '모바일': ['Flutter', 'React Native', 'Swift', 'Kotlin', 'iOS', 'Android'],
    '풀스택': ['React+Node', 'Vue+Spring', 'Next.js', 'Django', 'Ruby on Rails', 'Laravel'],
    'DevOps': ['AWS', 'Docker', 'Kubernetes', 'CI/CD', 'Terraform', 'GCP'],
    '데이터/AI': ['Python', 'TensorFlow', 'PyTorch', 'SQL', 'Spark', 'MLOps'],
  };

  void _calculate() {
    // 기본 월 단가 (만원, 경력별)
    double baseMonthly;
    if (_experience <= 1) {
      baseMonthly = 400;
    } else if (_experience <= 3) {
      baseMonthly = 500;
    } else if (_experience <= 5) {
      baseMonthly = 600;
    } else if (_experience <= 7) {
      baseMonthly = 700;
    } else if (_experience <= 10) {
      baseMonthly = 850;
    } else if (_experience <= 15) {
      baseMonthly = 1000;
    } else {
      baseMonthly = 1150;
    }

    // 스택별 가산율
    final stackMultiplier = {
      '프론트엔드': 1.0,
      '백엔드': 1.05,
      '모바일': 1.08,
      '풀스택': 1.10,
      'DevOps': 1.15,
      '데이터/AI': 1.20,
    };

    // 지역 가산율
    final regionMultiplier = {
      '서울': 1.0,
      '경기': 0.95,
      '기타 지역': 0.88,
      '원격': 0.97,
    };

    // 고용형태 가산율
    final employmentMultiplier = {
      '프리랜서': 1.0,
      '정규직': 0.85,
      '계약직': 0.92,
    };

    double monthly = baseMonthly;
    monthly *= stackMultiplier[_selectedStack] ?? 1.0;
    monthly *= regionMultiplier[_selectedRegion] ?? 1.0;
    monthly *= employmentMultiplier[_selectedEmployment] ?? 1.0;

    // 스킬 추가 가산 (선택된 스킬당 2%)
    monthly *= 1.0 + (_selectedSkills.length * 0.02);

    // 소수점 반올림
    monthly = (monthly / 10).round() * 10;

    final daily = (monthly / 22).round();
    final hourly = (daily / 8).round();
    final annual = (monthly * 12).round();

    // 범위 계산 (±10%)
    final monthlyLow = (monthly * 0.9).round();
    final monthlyHigh = (monthly * 1.1).round();

    String level;
    if (_experience <= 2) {
      level = '주니어';
    } else if (_experience <= 5) {
      level = '미드레벨';
    } else if (_experience <= 10) {
      level = '시니어';
    } else {
      level = '리드/아키텍트';
    }

    setState(() {
      _hasResult = true;
      _result = _RateResult(
        level: level,
        monthlyRate: monthly.round(),
        monthlyLow: monthlyLow,
        monthlyHigh: monthlyHigh,
        dailyRate: daily,
        hourlyRate: hourly,
        annualRate: annual,
      );
    });

    // 히스토리 저장
    _db.insertHistory(
      toolType: '유틸리티',
      toolName: '개발자 단가',
      inputData: '$_selectedStack / ${_experience.round()}년 / $_selectedEmployment / $_selectedRegion',
      outputData: '월 ${monthly.round()}만원 ($monthlyLow~${monthlyHigh}만원)',
    );
  }

  void _reset() {
    setState(() {
      _experience = 3;
      _selectedStack = '백엔드';
      _selectedEmployment = '프리랜서';
      _selectedRegion = '서울';
      _selectedSkills = [];
      _hasResult = false;
      _result = null;
    });
  }

  void _copyResult() {
    if (_result == null) return;

    final text = '''개발자 단가 산출 결과
━━━━━━━━━━━━━━━━━━
분야: $_selectedStack
경력: ${_experience.round()}년 (${_result!.level})
고용형태: $_selectedEmployment
지역: $_selectedRegion
스킬: ${_selectedSkills.isEmpty ? '없음' : _selectedSkills.join(', ')}
━━━━━━━━━━━━━━━━━━
월 단가: ${_result!.monthlyRate}만원
단가 범위: ${_result!.monthlyLow}~${_result!.monthlyHigh}만원
일 단가: ${_result!.dailyRate}만원
시급: ${_result!.hourlyRate}만원
연봉 환산: ${_result!.annualRate}만원
''';

    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('결과가 클립보드에 복사되었습니다'),
        duration: Duration(seconds: 2),
      ),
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
                          SizedBox(height: 500, child: _buildOutputPanel()),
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
          child: const FaIcon(
            FontAwesomeIcons.calculator,
            color: AppColors.warning,
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('개발자 단가', style: AppTextStyles.heading3),
            Text(
              '경력과 기술 스택에 따른 예상 단가를 산출합니다',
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
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  const Text(
                    '조건 입력',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  const Spacer(),
                  _buildToolButton(
                    icon: FontAwesomeIcons.rotateLeft,
                    tooltip: '초기화',
                    onPressed: _reset,
                  ),
                ],
              ),
            ),

            // 경력
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        '경력',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${_experience.round()}년',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SliderTheme(
                    data: SliderThemeData(
                      activeTrackColor: AppColors.primary,
                      inactiveTrackColor: AppColors.primary.withValues(alpha: 0.2),
                      thumbColor: AppColors.primary,
                      overlayColor: AppColors.primary.withValues(alpha: 0.1),
                    ),
                    child: Slider(
                      value: _experience,
                      min: 0,
                      max: 20,
                      divisions: 20,
                      onChanged: (value) => setState(() => _experience = value),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('신입', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                      Text('20년+', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 기술 스택
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '기술 분야',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _stacks.entries.map((entry) {
                      final isSelected = _selectedStack == entry.key;
                      return ChoiceChip(
                        avatar: FaIcon(
                          entry.value,
                          size: 12,
                          color: isSelected ? Colors.white : AppColors.textMuted,
                        ),
                        label: Text(
                          entry.key,
                          style: TextStyle(
                            fontSize: 12,
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.background,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _selectedStack = entry.key;
                              _selectedSkills = [];
                            });
                          }
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 보유 스킬
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '보유 스킬 (선택)',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: (_stackSkills[_selectedStack] ?? []).map((skill) {
                      final isSelected = _selectedSkills.contains(skill);
                      return FilterChip(
                        label: Text(
                          skill,
                          style: TextStyle(
                            fontSize: 11,
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.info,
                        backgroundColor: AppColors.background,
                        checkmarkColor: Colors.white,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedSkills.add(skill);
                            } else {
                              _selectedSkills.remove(skill);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 고용 형태 & 지역
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '고용 형태',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        const SizedBox(height: 8),
                        ...['프리랜서', '정규직', '계약직'].map((type) {
                          return RadioListTile<String>(
                            title: Text(type, style: const TextStyle(fontSize: 13)),
                            value: type,
                            groupValue: _selectedEmployment,
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            activeColor: AppColors.primary,
                            onChanged: (value) =>
                                setState(() => _selectedEmployment = value!),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '근무 지역',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        const SizedBox(height: 8),
                        ...['서울', '경기', '기타 지역', '원격'].map((region) {
                          return RadioListTile<String>(
                            title: Text(region, style: const TextStyle(fontSize: 13)),
                            value: region,
                            groupValue: _selectedRegion,
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            activeColor: AppColors.primary,
                            onChanged: (value) =>
                                setState(() => _selectedRegion = value!),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 계산 버튼
            Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: _calculate,
                icon: const FaIcon(FontAwesomeIcons.calculator, size: 14),
                label: const Text('단가 산출'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.warning,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  minimumSize: const Size(double.infinity, 44),
                ),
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
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                const Text(
                  '산출 결과',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const Spacer(),
                if (_hasResult)
                  _buildToolButton(
                    icon: FontAwesomeIcons.copy,
                    tooltip: '결과 복사',
                    onPressed: _copyResult,
                  ),
              ],
            ),
          ),
          Expanded(
            child: !_hasResult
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
                          '조건을 입력하고 단가 산출을 누르세요',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 14),
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // 레벨 배지
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.primary.withValues(alpha: 0.1),
                                AppColors.info.withValues(alpha: 0.1),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Text(
                                _result!.level,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$_selectedStack · ${_experience.round()}년차',
                                style: TextStyle(
                                    fontSize: 12, color: AppColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // 월 단가 (메인)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                '예상 월 단가',
                                style: TextStyle(
                                    fontSize: 13, color: AppColors.textMuted),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${_result!.monthlyRate}만원',
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_result!.monthlyLow} ~ ${_result!.monthlyHigh}만원',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // 상세 단가
                        Row(
                          children: [
                            Expanded(
                              child: _buildRateCard(
                                '시급',
                                '${_result!.hourlyRate}만원',
                                FontAwesomeIcons.clock,
                                AppColors.info,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildRateCard(
                                '일 단가',
                                '${_result!.dailyRate}만원',
                                FontAwesomeIcons.calendarDay,
                                AppColors.success,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildRateCard(
                          '연봉 환산',
                          '${_result!.annualRate}만원 (약 ${(_result!.annualRate / 10000).toStringAsFixed(1)}억원)',
                          FontAwesomeIcons.calendarCheck,
                          AppColors.warning,
                        ),
                        const SizedBox(height: 16),

                        // 조건 요약
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '산출 조건',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _buildConditionRow('분야', _selectedStack),
                              _buildConditionRow('경력', '${_experience.round()}년'),
                              _buildConditionRow('고용형태', _selectedEmployment),
                              _buildConditionRow('지역', _selectedRegion),
                              if (_selectedSkills.isNotEmpty)
                                _buildConditionRow('스킬', _selectedSkills.join(', ')),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // 안내 문구
                        Text(
                          '※ 본 단가는 2025년 한국 IT 시장 기준 참고용이며,\n실제 단가는 프로젝트, 기업, 협상에 따라 달라질 수 있습니다.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildRateCard(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          FaIcon(icon, size: 16, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConditionRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolButton({
    required IconData icon,
    required String tooltip,
    VoidCallback? onPressed,
  }) {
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

class _RateResult {
  final String level;
  final int monthlyRate;
  final int monthlyLow;
  final int monthlyHigh;
  final int dailyRate;
  final int hourlyRate;
  final int annualRate;

  _RateResult({
    required this.level,
    required this.monthlyRate,
    required this.monthlyLow,
    required this.monthlyHigh,
    required this.dailyRate,
    required this.hourlyRate,
    required this.annualRate,
  });
}
