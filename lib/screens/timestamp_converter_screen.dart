import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class TimestampConverterScreen extends StatefulWidget {
  const TimestampConverterScreen({super.key});

  @override
  State<TimestampConverterScreen> createState() => _TimestampConverterScreenState();
}

class _TimestampConverterScreenState extends State<TimestampConverterScreen> {
  final TextEditingController _timestampController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();

  DateTime? _selectedDateTime;
  String? _errorMessage;
  bool _isMilliseconds = true;

  @override
  void initState() {
    super.initState();
    _selectedDateTime = DateTime.now();
    _updateTimestampFromDateTime();
  }

  @override
  void dispose() {
    _timestampController.dispose();
    super.dispose();
  }

  void _updateTimestampFromDateTime() {
    if (_selectedDateTime == null) return;

    final timestamp = _isMilliseconds
        ? _selectedDateTime!.millisecondsSinceEpoch
        : _selectedDateTime!.millisecondsSinceEpoch ~/ 1000;

    _timestampController.text = timestamp.toString();
  }

  void _updateDateTimeFromTimestamp() {
    final input = _timestampController.text.trim();
    if (input.isEmpty) {
      setState(() {
        _selectedDateTime = null;
        _errorMessage = null;
      });
      return;
    }

    try {
      final timestamp = int.parse(input);
      final dateTime = _isMilliseconds
          ? DateTime.fromMillisecondsSinceEpoch(timestamp)
          : DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);

      setState(() {
        _selectedDateTime = dateTime;
        _errorMessage = null;
      });

      _db.insertHistory(
        toolType: '변환도구',
        toolName: 'Unix Timestamp 변환',
        inputData: input,
        outputData: _formatDateTime(dateTime),
      );
    } catch (e) {
      setState(() {
        _errorMessage = '유효한 숫자를 입력하세요';
      });
    }
  }

  void _setCurrentTime() {
    setState(() {
      _selectedDateTime = DateTime.now();
      _errorMessage = null;
    });
    _updateTimestampFromDateTime();
  }

  void _copyTimestamp() {
    Clipboard.setData(ClipboardData(text: _timestampController.text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('타임스탬프가 복사되었습니다'), duration: Duration(seconds: 2)),
    );
  }

  void _copyDateTime() {
    if (_selectedDateTime == null) return;
    Clipboard.setData(ClipboardData(text: _formatDateTime(_selectedDateTime!)));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('날짜/시간이 복사되었습니다'), duration: Duration(seconds: 2)),
    );
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
           '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:${dt.second.toString().padLeft(2, '0')}';
  }

  String _formatDateTimeISO(DateTime dt) {
    return dt.toIso8601String();
  }

  String _formatDateTimeUTC(DateTime dt) {
    return dt.toUtc().toString();
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime ?? DateTime.now(),
      firstDate: DateTime(1970),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      final time = _selectedDateTime ?? DateTime.now();
      setState(() {
        _selectedDateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute, time.second);
      });
      _updateTimestampFromDateTime();
    }
  }

  Future<void> _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime ?? DateTime.now()),
    );
    if (time != null) {
      final date = _selectedDateTime ?? DateTime.now();
      setState(() {
        _selectedDateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
      });
      _updateTimestampFromDateTime();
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
            const SizedBox(height: 20),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 900) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildTimestampPanel()),
                        const SizedBox(width: 20),
                        Expanded(child: _buildDateTimePanel()),
                      ],
                    );
                  } else {
                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildTimestampPanel(),
                          const SizedBox(height: 20),
                          _buildDateTimePanel(),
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
            color: AppColors.success.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const FaIcon(FontAwesomeIcons.clock, color: AppColors.success, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Unix Timestamp 변환', style: AppTextStyles.heading3),
              Text(
                'Unix 타임스탬프와 날짜/시간 간 상호 변환',
                style: TextStyle(color: AppColors.textMuted, fontSize: 14),
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          onPressed: _setCurrentTime,
          icon: const FaIcon(FontAwesomeIcons.clockRotateLeft, size: 14),
          label: const Text('현재 시간'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildTimestampPanel() {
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
                const Text('Unix Timestamp', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const Spacer(),
                _buildToolButton(icon: FontAwesomeIcons.copy, tooltip: '복사', onPressed: _copyTimestamp),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _timestampController,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 18),
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: '타임스탬프 입력...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.all(16),
                  ),
                  onChanged: (_) => _updateDateTimeFromTimestamp(),
                ),
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(_errorMessage!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<bool>(
                        title: const Text('밀리초', style: TextStyle(fontSize: 13)),
                        value: true,
                        groupValue: _isMilliseconds,
                        onChanged: (value) {
                          setState(() => _isMilliseconds = value ?? true);
                          _updateTimestampFromDateTime();
                        },
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<bool>(
                        title: const Text('초', style: TextStyle(fontSize: 13)),
                        value: false,
                        groupValue: _isMilliseconds,
                        onChanged: (value) {
                          setState(() => _isMilliseconds = value ?? false);
                          _updateTimestampFromDateTime();
                        },
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateTimePanel() {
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
                const Text('날짜 / 시간', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const Spacer(),
                _buildToolButton(icon: FontAwesomeIcons.copy, tooltip: '복사', onPressed: _copyDateTime),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _selectDate,
                        icon: const FaIcon(FontAwesomeIcons.calendar, size: 14),
                        label: Text(_selectedDateTime != null
                            ? '${_selectedDateTime!.year}-${_selectedDateTime!.month.toString().padLeft(2, '0')}-${_selectedDateTime!.day.toString().padLeft(2, '0')}'
                            : '날짜 선택'),
                        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _selectTime,
                        icon: const FaIcon(FontAwesomeIcons.clock, size: 14),
                        label: Text(_selectedDateTime != null
                            ? '${_selectedDateTime!.hour.toString().padLeft(2, '0')}:${_selectedDateTime!.minute.toString().padLeft(2, '0')}:${_selectedDateTime!.second.toString().padLeft(2, '0')}'
                            : '시간 선택'),
                        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (_selectedDateTime != null) ...[
                  _buildFormatRow('로컬', _formatDateTime(_selectedDateTime!)),
                  const SizedBox(height: 8),
                  _buildFormatRow('ISO 8601', _formatDateTimeISO(_selectedDateTime!)),
                  const SizedBox(height: 8),
                  _buildFormatRow('UTC', _formatDateTimeUTC(_selectedDateTime!)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormatRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(label, style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
          Expanded(
            child: SelectableText(value, style: const TextStyle(fontFamily: 'monospace', fontSize: 13)),
          ),
          IconButton(
            icon: const FaIcon(FontAwesomeIcons.copy, size: 12),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: value));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('복사되었습니다'), duration: Duration(seconds: 1)),
              );
            },
            color: AppColors.textMuted,
            iconSize: 14,
            splashRadius: 16,
          ),
        ],
      ),
    );
  }

  Widget _buildToolButton({required IconData icon, required String tooltip, VoidCallback? onPressed}) {
    return Tooltip(
      message: tooltip,
      child: IconButton(icon: FaIcon(icon, size: 14), onPressed: onPressed, color: AppColors.textMuted, splashRadius: 18),
    );
  }
}
