import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:uuid/uuid.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class UuidGeneratorScreen extends StatefulWidget {
  const UuidGeneratorScreen({super.key});

  @override
  State<UuidGeneratorScreen> createState() => _UuidGeneratorScreenState();
}

class _UuidGeneratorScreenState extends State<UuidGeneratorScreen> {
  final DatabaseHelper _db = DatabaseHelper();
  final Uuid _uuid = const Uuid();

  List<String> _generatedUuids = [];
  int _count = 1;
  String _version = 'v4';
  bool _uppercase = false;
  bool _withHyphens = true;
  bool _withBraces = false;

  @override
  void initState() {
    super.initState();
    _generate();
  }

  void _generate() {
    List<String> uuids = [];

    for (int i = 0; i < _count; i++) {
      String uuid;
      switch (_version) {
        case 'v1':
          uuid = _uuid.v1();
          break;
        case 'v4':
          uuid = _uuid.v4();
          break;
        case 'v5':
          uuid = _uuid.v5(Uuid.NAMESPACE_URL, 'https://devhub.example.com/${DateTime.now().millisecondsSinceEpoch}$i');
          break;
        default:
          uuid = _uuid.v4();
      }

      uuid = _formatUuid(uuid);
      uuids.add(uuid);
    }

    setState(() {
      _generatedUuids = uuids;
    });

    _db.insertHistory(
      toolType: '유틸리티',
      toolName: 'UUID 생성기',
      inputData: 'Version: $_version, Count: $_count',
      outputData: uuids.first,
    );
  }

  String _formatUuid(String uuid) {
    if (!_withHyphens) {
      uuid = uuid.replaceAll('-', '');
    }
    if (_uppercase) {
      uuid = uuid.toUpperCase();
    }
    if (_withBraces) {
      uuid = '{$uuid}';
    }
    return uuid;
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('클립보드에 복사되었습니다'), duration: Duration(seconds: 2)),
    );
  }

  void _copyAll() {
    Clipboard.setData(ClipboardData(text: _generatedUuids.join('\n')));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('모든 UUID가 복사되었습니다'), duration: Duration(seconds: 2)),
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
          child: const FaIcon(FontAwesomeIcons.fingerprint, color: AppColors.warning, size: 24),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('UUID 생성기', style: AppTextStyles.heading3),
            Text(
              '고유한 UUID/GUID 식별자를 생성합니다',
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
                // Version selection
                const Text('UUID 버전', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    _buildVersionChip('v1', 'V1 (시간 기반)'),
                    _buildVersionChip('v4', 'V4 (랜덤)'),
                    _buildVersionChip('v5', 'V5 (이름 기반)'),
                  ],
                ),
                const SizedBox(height: 20),

                // Count
                const Text('생성 개수', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Slider(
                        value: _count.toDouble(),
                        min: 1,
                        max: 50,
                        divisions: 49,
                        label: _count.toString(),
                        onChanged: (value) {
                          setState(() => _count = value.toInt());
                        },
                      ),
                    ),
                    Container(
                      width: 50,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$_count',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Format options
                const Text('형식 옵션', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                _buildCheckOption('대문자', _uppercase, (v) => setState(() => _uppercase = v)),
                _buildCheckOption('하이픈 포함', _withHyphens, (v) => setState(() => _withHyphens = v)),
                _buildCheckOption('중괄호 포함 {uuid}', _withBraces, (v) => setState(() => _withBraces = v)),
                const SizedBox(height: 20),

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

  Widget _buildVersionChip(String value, String label) {
    final isSelected = _version == value;
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : AppColors.textPrimary)),
      selected: isSelected,
      onSelected: (_) {
        setState(() => _version = value);
      },
      selectedColor: AppColors.warning,
      backgroundColor: AppColors.background,
    );
  }

  Widget _buildCheckOption(String label, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            height: 32,
            width: 32,
            child: Checkbox(
              value: value,
              onChanged: (v) => onChanged(v ?? false),
              activeColor: AppColors.warning,
            ),
          ),
          Text(label, style: const TextStyle(fontSize: 13)),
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
                const Text('생성된 UUID', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${_generatedUuids.length}개',
                    style: const TextStyle(color: AppColors.warning, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
                const Spacer(),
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
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _generatedUuids.length,
              itemBuilder: (context, index) {
                final uuid = _generatedUuids[index];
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
                      Text(
                        '${index + 1}',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: SelectableText(
                          uuid,
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 14),
                        ),
                      ),
                      IconButton(
                        icon: const FaIcon(FontAwesomeIcons.copy, size: 14),
                        onPressed: () => _copyToClipboard(uuid),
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
