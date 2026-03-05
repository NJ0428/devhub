import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class QrGeneratorScreen extends StatefulWidget {
  const QrGeneratorScreen({super.key});

  @override
  State<QrGeneratorScreen> createState() => _QrGeneratorScreenState();
}

class _QrGeneratorScreenState extends State<QrGeneratorScreen> {
  final TextEditingController _inputController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();

  String _qrData = '';
  Color _foregroundColor = Colors.black;
  Color _backgroundColor = Colors.white;
  double _size = 250;
  int _errorCorrectionLevel = 1; // 0: L, 1: M, 2: Q, 3: H

  @override
  void initState() {
    super.initState();
    _inputController.text = 'https://devhub.example.com';
    _qrData = _inputController.text;
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _generate() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _qrData = text;
    });

    _db.insertHistory(
      toolType: '유틸리티',
      toolName: 'QR 코드 생성기',
      inputData: text,
      outputData: 'QR 코드 생성됨',
    );
  }

  void _clearAll() {
    setState(() {
      _inputController.clear();
      _qrData = '';
    });
  }

  void _loadSample(String type) {
    switch (type) {
      case 'url':
        _inputController.text = 'https://www.example.com';
        break;
      case 'email':
        _inputController.text = 'mailto:example@email.com?subject=Hello&body=Message';
        break;
      case 'phone':
        _inputController.text = 'tel:+821012345678';
        break;
      case 'sms':
        _inputController.text = 'sms:+821012345678?body=Hello';
        break;
      case 'wifi':
        _inputController.text = 'WIFI:T:WPA;S:NetworkName;P:Password;;';
        break;
      case 'vcard':
        _inputController.text = '''BEGIN:VCARD
VERSION:3.0
N:홍길동
TEL:010-1234-5678
EMAIL:hong@example.com
END:VCARD''';
        break;
    }
    _generate();
  }

  int _getErrorLevel() {
    switch (_errorCorrectionLevel) {
      case 0:
        return QrErrorCorrectLevel.L;
      case 1:
        return QrErrorCorrectLevel.M;
      case 2:
        return QrErrorCorrectLevel.Q;
      case 3:
        return QrErrorCorrectLevel.H;
      default:
        return QrErrorCorrectLevel.M;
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
                        Expanded(child: _buildInputPanel()),
                        const SizedBox(width: 20),
                        SizedBox(width: 400, child: _buildPreviewPanel()),
                      ],
                    );
                  } else {
                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildInputPanel(),
                          const SizedBox(height: 20),
                          _buildPreviewPanel(),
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
          child: const FaIcon(FontAwesomeIcons.qrcode, color: AppColors.warning, size: 24),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('QR 코드 생성기', style: AppTextStyles.heading3),
            Text(
              '텍스트나 URL로 QR 코드 이미지를 생성합니다',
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
                const Text('입력', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const Spacer(),
                _buildToolButton(icon: FontAwesomeIcons.trashCan, tooltip: '지우기', onPressed: _clearAll),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Quick templates
                const Text('빠른 템플릿', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildTemplateChip('URL', () => _loadSample('url')),
                    _buildTemplateChip('이메일', () => _loadSample('email')),
                    _buildTemplateChip('전화', () => _loadSample('phone')),
                    _buildTemplateChip('SMS', () => _loadSample('sms')),
                    _buildTemplateChip('WiFi', () => _loadSample('wifi')),
                    _buildTemplateChip('vCard', () => _loadSample('vcard')),
                  ],
                ),
                const SizedBox(height: 16),

                // Text input
                TextField(
                  controller: _inputController,
                  maxLines: 5,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'QR 코드로 변환할 텍스트를 입력하세요...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  onChanged: (_) => _generate(),
                ),
                const SizedBox(height: 16),

                // Options
                const Text('옵션', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 12),

                // Error correction level
                Row(
                  children: [
                    const Text('오류 복원: ', style: TextStyle(fontSize: 13)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SegmentedButton<int>(
                        segments: const [
                          ButtonSegment(value: 0, label: Text('L')),
                          ButtonSegment(value: 1, label: Text('M')),
                          ButtonSegment(value: 2, label: Text('Q')),
                          ButtonSegment(value: 3, label: Text('H')),
                        ],
                        selected: {_errorCorrectionLevel},
                        onSelectionChanged: (value) {
                          setState(() => _errorCorrectionLevel = value.first);
                        },
                        style: ButtonStyle(
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Color pickers
                Row(
                  children: [
                    Expanded(
                      child: _buildColorPicker('전경색', _foregroundColor, (color) {
                        setState(() => _foregroundColor = color);
                      }),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildColorPicker('배경색', _backgroundColor, (color) {
                        setState(() => _backgroundColor = color);
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Generate button
                ElevatedButton.icon(
                  onPressed: _generate,
                  icon: const FaIcon(FontAwesomeIcons.qrcode, size: 14),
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

  Widget _buildTemplateChip(String label, VoidCallback onTap) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      onPressed: onTap,
      backgroundColor: AppColors.background,
    );
  }

  Widget _buildColorPicker(String label, Color currentColor, Function(Color) onColorChanged) {
    final colors = [
      Colors.black,
      Colors.white,
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: colors.map((color) {
            final isSelected = currentColor.value == color.value;
            return InkWell(
              onTap: () => onColorChanged(color),
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: isSelected
                    ? Icon(
                        Icons.check,
                        size: 16,
                        color: color == Colors.white || color == Colors.yellow ? Colors.black : Colors.white,
                      )
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPreviewPanel() {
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
            child: const Text('미리보기', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                if (_qrData.isEmpty)
                  Container(
                    width: _size,
                    height: _size,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(FontAwesomeIcons.qrcode, size: 48, color: AppColors.textMuted.withValues(alpha: 0.3)),
                        const SizedBox(height: 16),
                        Text('텍스트를 입력하세요', style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
                      ],
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _backgroundColor,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: QrImageView(
                      data: _qrData,
                      version: QrVersions.auto,
                      size: _size,
                      backgroundColor: _backgroundColor,
                      eyeStyle: QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: _foregroundColor,
                      ),
                      dataModuleStyle: QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: _foregroundColor,
                      ),
                      errorCorrectionLevel: _getErrorLevel(),
                    ),
                  ),
                const SizedBox(height: 16),
                if (_qrData.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _qrData.length > 50 ? '${_qrData.substring(0, 50)}...' : _qrData,
                            style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: const FaIcon(FontAwesomeIcons.copy, size: 12),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: _qrData));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('복사되었습니다'), duration: Duration(seconds: 2)),
                            );
                          },
                          color: AppColors.textMuted,
                          splashRadius: 16,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '오류 복원 레벨: ${['L (7%)', 'M (15%)', 'Q (25%)', 'H (30%)'][_errorCorrectionLevel]}',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ],
              ],
            ),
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
