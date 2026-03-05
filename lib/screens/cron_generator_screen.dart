import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class CronGeneratorScreen extends StatefulWidget {
  const CronGeneratorScreen({super.key});

  @override
  State<CronGeneratorScreen> createState() => _CronGeneratorScreenState();
}

class _CronGeneratorScreenState extends State<CronGeneratorScreen> {
  // Cron fields
  String _minute = '*';
  String _hour = '*';
  String _dayOfMonth = '*';
  String _month = '*';
  String _dayOfWeek = '*';

  // Field types
  String _minuteType = 'every';
  String _hourType = 'every';
  String _dayOfMonthType = 'every';
  String _monthType = 'every';
  String _dayOfWeekType = 'every';

  // Specific values
  int _specificMinute = 0;
  int _specificHour = 0;
  int _specificDayOfMonth = 1;
  int _specificMonth = 1;
  int _specificDayOfWeek = 0;

  // Range values
  int _rangeMinuteStart = 0;
  int _rangeMinuteEnd = 30;
  int _rangeHourStart = 9;
  int _rangeHourEnd = 17;

  // Interval values
  int _intervalMinute = 5;
  int _intervalHour = 2;

  final List<Map<String, dynamic>> _presets = [
    {'name': '매분', 'cron': '* * * * *'},
    {'name': '매시간', 'cron': '0 * * * *'},
    {'name': '매일 자정', 'cron': '0 0 * * *'},
    {'name': '매일 오전 9시', 'cron': '0 9 * * *'},
    {'name': '매일 오후 6시', 'cron': '0 18 * * *'},
    {'name': '매주 월요일', 'cron': '0 0 * * 1'},
    {'name': '매월 1일', 'cron': '0 0 1 * *'},
    {'name': '평일 오전 9시', 'cron': '0 9 * * 1-5'},
    {'name': '주말 정오', 'cron': '0 12 * * 0,6'},
    {'name': '매 5분', 'cron': '*/5 * * * *'},
    {'name': '매 30분', 'cron': '*/30 * * * *'},
    {'name': '매 시간 30분', 'cron': '30 * * * *'},
  ];

  final List<String> _monthNames = [
    '1월', '2월', '3월', '4월', '5월', '6월',
    '7월', '8월', '9월', '10월', '11월', '12월'
  ];

  final List<String> _dayNames = [
    '일', '월', '화', '수', '목', '금', '토'
  ];

  @override
  void initState() {
    super.initState();
    _updateCronExpression();
  }

  void _updateCronExpression() {
    setState(() {
      _minute = _buildField(_minuteType, _specificMinute, _rangeMinuteStart, _rangeMinuteEnd, _intervalMinute);
      _hour = _buildField(_hourType, _specificHour, _rangeHourStart, _rangeHourEnd, _intervalHour);
      _dayOfMonth = _buildField(_dayOfMonthType, _specificDayOfMonth, 1, 31, 1);
      _month = _buildField(_monthType, _specificMonth, 1, 12, 1);
      _dayOfWeek = _buildField(_dayOfWeekType, _specificDayOfWeek, 0, 6, 1);
    });
  }

  String _buildField(String type, int specific, int rangeStart, int rangeEnd, int interval) {
    switch (type) {
      case 'every':
        return '*';
      case 'specific':
        return specific.toString();
      case 'range':
        return '$rangeStart-$rangeEnd';
      case 'interval':
        return '*/$interval';
      default:
        return '*';
    }
  }

  String get _cronExpression => '$_minute $_hour $_dayOfMonth $_month $_dayOfWeek';

  String _getHumanReadable() {
    final parts = <String>[];

    // Minute
    if (_minute == '*') {
      parts.add('매분');
    } else if (_minute.startsWith('*/')) {
      parts.add('${_minute.substring(2)}분마다');
    } else if (_minute.contains('-')) {
      final range = _minute.split('-');
      parts.add('${range[0]}분부터 ${range[1]}분까지');
    } else {
      parts.add('$_minute분에');
    }

    // Hour
    if (_hour == '*') {
      parts.add('매시간');
    } else if (_hour.startsWith('*/')) {
      parts.add('${_hour.substring(2)}시간마다');
    } else if (_hour.contains('-')) {
      final range = _hour.split('-');
      parts.add('${range[0]}시부터 ${range[1]}시까지');
    } else {
      final h = int.tryParse(_hour) ?? 0;
      parts.add('${h}시에');
    }

    // Day of month
    if (_dayOfMonth != '*') {
      if (_dayOfMonth.contains('-')) {
        final range = _dayOfMonth.split('-');
        parts.add('${range[0]}일부터 ${range[1]}일까지');
      } else {
        parts.add('$_dayOfMonth일에');
      }
    }

    // Month
    if (_month != '*') {
      if (_month.contains('-')) {
        final range = _month.split('-');
        final start = int.tryParse(range[0]) ?? 1;
        final end = int.tryParse(range[1]) ?? 12;
        parts.add('${_monthNames[start - 1]}부터 ${_monthNames[end - 1]}까지');
      } else {
        final m = int.tryParse(_month) ?? 1;
        parts.add('${_monthNames[m - 1]}에');
      }
    }

    // Day of week
    if (_dayOfWeek != '*') {
      if (_dayOfWeek.contains('-')) {
        final range = _dayOfWeek.split('-');
        final start = int.tryParse(range[0]) ?? 0;
        final end = int.tryParse(range[1]) ?? 6;
        parts.add('${_dayNames[start]}요일부터 ${_dayNames[end]}요일까지');
      } else if (_dayOfWeek.contains(',')) {
        final days = _dayOfWeek.split(',').map((d) {
          final idx = int.tryParse(d) ?? 0;
          return '${_dayNames[idx]}요일';
        }).join(', ');
        parts.add(days);
      } else {
        final d = int.tryParse(_dayOfWeek) ?? 0;
        parts.add('${_dayNames[d]}요일에');
      }
    }

    return parts.join(' ');
  }

  List<DateTime> _getNextExecutions(int count) {
    final now = DateTime.now();
    final executions = <DateTime>[];
    var current = DateTime(now.year, now.month, now.day, now.hour, now.minute);

    int iterations = 0;
    const maxIterations = 10000;

    while (executions.length < count && iterations < maxIterations) {
      iterations++;
      current = current.add(const Duration(minutes: 1));

      if (_matchesCron(current)) {
        executions.add(current);
      }
    }

    return executions;
  }

  bool _matchesCron(DateTime dt) {
    return _matchesField(_minute, dt.minute, 0, 59) &&
        _matchesField(_hour, dt.hour, 0, 23) &&
        _matchesField(_dayOfMonth, dt.day, 1, 31) &&
        _matchesField(_month, dt.month, 1, 12) &&
        _matchesField(_dayOfWeek, dt.weekday % 7, 0, 6);
  }

  bool _matchesField(String field, int value, int min, int max) {
    if (field == '*') return true;

    if (field.startsWith('*/')) {
      final interval = int.tryParse(field.substring(2)) ?? 1;
      return value % interval == 0;
    }

    if (field.contains('-')) {
      final parts = field.split('-');
      final start = int.tryParse(parts[0]) ?? min;
      final end = int.tryParse(parts[1]) ?? max;
      return value >= start && value <= end;
    }

    if (field.contains(',')) {
      final values = field.split(',').map((v) => int.tryParse(v)).toList();
      return values.contains(value);
    }

    return int.tryParse(field) == value;
  }

  void _applyPreset(String cron) {
    final parts = cron.split(' ');
    if (parts.length != 5) return;

    setState(() {
      _minute = parts[0];
      _hour = parts[1];
      _dayOfMonth = parts[2];
      _month = parts[3];
      _dayOfWeek = parts[4];

      _minuteType = _detectFieldType(parts[0]);
      _hourType = _detectFieldType(parts[1]);
      _dayOfMonthType = _detectFieldType(parts[2]);
      _monthType = _detectFieldType(parts[3]);
      _dayOfWeekType = _detectFieldType(parts[4]);

      if (_minuteType == 'specific') _specificMinute = int.tryParse(parts[0]) ?? 0;
      if (_hourType == 'specific') _specificHour = int.tryParse(parts[1]) ?? 0;
      if (_dayOfMonthType == 'specific') _specificDayOfMonth = int.tryParse(parts[2]) ?? 1;
      if (_monthType == 'specific') _specificMonth = int.tryParse(parts[3]) ?? 1;
      if (_dayOfWeekType == 'specific') _specificDayOfWeek = int.tryParse(parts[4]) ?? 0;

      if (_minuteType == 'interval') _intervalMinute = int.tryParse(parts[0].substring(2)) ?? 5;
      if (_hourType == 'interval') _intervalHour = int.tryParse(parts[1].substring(2)) ?? 2;
    });
  }

  String _detectFieldType(String field) {
    if (field == '*') return 'every';
    if (field.startsWith('*/')) return 'interval';
    if (field.contains('-')) return 'range';
    return 'specific';
  }

  void _copyToClipboard() {
    Clipboard.setData(ClipboardData(text: _cronExpression));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('클립보드에 복사되었습니다'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nextExecutions = _getNextExecutions(5);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.schedule,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cron 표현식 생성기',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Cron 표현식을 시각적으로 생성하고 테스트합니다',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Result Expression
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary, width: 2),
              ),
              child: Column(
                children: [
                  const Text(
                    'Cron 표현식',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    _cronExpression,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                      color: AppColors.primary,
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _getHumanReadable(),
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _copyToClipboard,
                    icon: const Icon(Icons.copy, size: 18),
                    label: const Text('복사'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Presets
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '빠른 선택',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _presets.map((preset) {
                      final isSelected = preset['cron'] == _cronExpression;
                      return InkWell(
                        onTap: () => _applyPreset(preset['cron']),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected ? AppColors.primary : AppColors.border,
                            ),
                          ),
                          child: Text(
                            preset['name'],
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Field Editors
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '상세 설정',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildFieldEditor(
                    '분 (Minute)',
                    _minute,
                    _minuteType,
                    (type) {
                      _minuteType = type;
                      _updateCronExpression();
                    },
                    0, 59,
                    _specificMinute,
                    (v) {
                      _specificMinute = v;
                      _updateCronExpression();
                    },
                    _intervalMinute,
                    (v) {
                      _intervalMinute = v;
                      _updateCronExpression();
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildFieldEditor(
                    '시 (Hour)',
                    _hour,
                    _hourType,
                    (type) {
                      _hourType = type;
                      _updateCronExpression();
                    },
                    0, 23,
                    _specificHour,
                    (v) {
                      _specificHour = v;
                      _updateCronExpression();
                    },
                    _intervalHour,
                    (v) {
                      _intervalHour = v;
                      _updateCronExpression();
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildFieldEditor(
                    '일 (Day of Month)',
                    _dayOfMonth,
                    _dayOfMonthType,
                    (type) {
                      _dayOfMonthType = type;
                      _updateCronExpression();
                    },
                    1, 31,
                    _specificDayOfMonth,
                    (v) {
                      _specificDayOfMonth = v;
                      _updateCronExpression();
                    },
                    1,
                    null,
                  ),
                  const SizedBox(height: 16),
                  _buildMonthEditor(),
                  const SizedBox(height: 16),
                  _buildDayOfWeekEditor(),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Next Executions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '다음 실행 시간',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (nextExecutions.isEmpty)
                    const Text(
                      '다음 실행 시간을 계산할 수 없습니다',
                      style: TextStyle(color: AppColors.textSecondary),
                    )
                  else
                    ...nextExecutions.asMap().entries.map((entry) {
                      final dt = entry.value;
                      final dayName = _dayNames[dt.weekday % 7];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  '${entry.key + 1}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
                              '($dayName) '
                              '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}',
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Cron Format Reference
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Cron 형식 참고',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '┌──────────── 분 (0-59)\n'
                    '│ ┌────────── 시 (0-23)\n'
                    '│ │ ┌──────── 일 (1-31)\n'
                    '│ │ │ ┌────── 월 (1-12)\n'
                    '│ │ │ │ ┌──── 요일 (0-6, 일요일=0)\n'
                    '│ │ │ │ │\n'
                    '* * * * *',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: const [
                      _CronSymbol(symbol: '*', meaning: '모든 값'),
                      _CronSymbol(symbol: ',', meaning: '값 목록'),
                      _CronSymbol(symbol: '-', meaning: '범위'),
                      _CronSymbol(symbol: '/', meaning: '간격'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldEditor(
    String label,
    String currentValue,
    String type,
    void Function(String) onTypeChanged,
    int min,
    int max,
    int specificValue,
    void Function(int) onSpecificChanged,
    int intervalValue,
    void Function(int)? onIntervalChanged,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  currentValue,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildTypeChip('매번', 'every', type, onTypeChanged),
              _buildTypeChip('특정 값', 'specific', type, onTypeChanged),
              if (onIntervalChanged != null)
                _buildTypeChip('간격', 'interval', type, onTypeChanged),
            ],
          ),
          if (type == 'specific') ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('값: ', style: TextStyle(color: AppColors.textSecondary)),
                SizedBox(
                  width: 80,
                  child: _buildNumberInput(specificValue, min, max, onSpecificChanged),
                ),
              ],
            ),
          ],
          if (type == 'interval' && onIntervalChanged != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('매 ', style: TextStyle(color: AppColors.textSecondary)),
                SizedBox(
                  width: 60,
                  child: _buildNumberInput(intervalValue, 1, max, onIntervalChanged),
                ),
                Text(
                  label.contains('분') ? '분마다' : label.contains('시') ? '시간마다' : '마다',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMonthEditor() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '월 (Month)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _month,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildTypeChip('매월', 'every', _monthType, (type) {
                _monthType = type;
                _updateCronExpression();
              }),
              _buildTypeChip('특정 월', 'specific', _monthType, (type) {
                _monthType = type;
                _updateCronExpression();
              }),
            ],
          ),
          if (_monthType == 'specific') ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(12, (index) {
                final isSelected = _specificMonth == index + 1;
                return InkWell(
                  onTap: () {
                    _specificMonth = index + 1;
                    _updateCronExpression();
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Text(
                      _monthNames[index],
                      style: TextStyle(
                        fontSize: 12,
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDayOfWeekEditor() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '요일 (Day of Week)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _dayOfWeek,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildTypeChip('매일', 'every', _dayOfWeekType, (type) {
                _dayOfWeekType = type;
                _updateCronExpression();
              }),
              _buildTypeChip('특정 요일', 'specific', _dayOfWeekType, (type) {
                _dayOfWeekType = type;
                _updateCronExpression();
              }),
            ],
          ),
          if (_dayOfWeekType == 'specific') ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(7, (index) {
                final isSelected = _specificDayOfWeek == index;
                return InkWell(
                  onTap: () {
                    _specificDayOfWeek = index;
                    _updateCronExpression();
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 44,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        _dayNames[index],
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTypeChip(String label, String value, String current, void Function(String) onTap) {
    final isSelected = current == value;
    return InkWell(
      onTap: () => onTap(value),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isSelected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildNumberInput(int value, int min, int max, void Function(int) onChanged) {
    return TextField(
      controller: TextEditingController(text: value.toString()),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 14,
      ),
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        isDense: true,
      ),
      onChanged: (text) {
        final val = int.tryParse(text);
        if (val != null && val >= min && val <= max) {
          onChanged(val);
        }
      },
    );
  }
}

class _CronSymbol extends StatelessWidget {
  final String symbol;
  final String meaning;

  const _CronSymbol({required this.symbol, required this.meaning});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            symbol,
            style: TextStyle(
              fontFamily: 'monospace',
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          meaning,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
