import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class HexRgbConverterScreen extends StatefulWidget {
  const HexRgbConverterScreen({super.key});

  @override
  State<HexRgbConverterScreen> createState() => _HexRgbConverterScreenState();
}

class _HexRgbConverterScreenState extends State<HexRgbConverterScreen> {
  final TextEditingController _hexController = TextEditingController();
  final TextEditingController _rController = TextEditingController();
  final TextEditingController _gController = TextEditingController();
  final TextEditingController _bController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();

  Color _currentColor = Colors.blue;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _hexController.text = '177DFF';
    _updateFromHex();
  }

  @override
  void dispose() {
    _hexController.dispose();
    _rController.dispose();
    _gController.dispose();
    _bController.dispose();
    super.dispose();
  }

  void _updateFromHex() {
    String hex = _hexController.text.trim().replaceAll('#', '');

    if (hex.length == 3) {
      hex = hex.split('').map((c) => '$c$c').join();
    }

    if (hex.length != 6) {
      setState(() => _errorMessage = '유효한 HEX 코드를 입력하세요');
      return;
    }

    try {
      final r = int.parse(hex.substring(0, 2), radix: 16);
      final g = int.parse(hex.substring(2, 4), radix: 16);
      final b = int.parse(hex.substring(4, 6), radix: 16);

      setState(() {
        _currentColor = Color.fromRGBO(r, g, b, 1);
        _rController.text = r.toString();
        _gController.text = g.toString();
        _bController.text = b.toString();
        _errorMessage = null;
      });

      _saveHistory();
    } catch (e) {
      setState(() => _errorMessage = '유효한 HEX 코드를 입력하세요');
    }
  }

  void _updateFromRgb() {
    try {
      final r = int.tryParse(_rController.text) ?? 0;
      final g = int.tryParse(_gController.text) ?? 0;
      final b = int.tryParse(_bController.text) ?? 0;

      if (r < 0 || r > 255 || g < 0 || g > 255 || b < 0 || b > 255) {
        setState(() => _errorMessage = 'RGB 값은 0-255 사이여야 합니다');
        return;
      }

      final hex = '${r.toRadixString(16).padLeft(2, '0')}${g.toRadixString(16).padLeft(2, '0')}${b.toRadixString(16).padLeft(2, '0')}'.toUpperCase();

      setState(() {
        _currentColor = Color.fromRGBO(r, g, b, 1);
        _hexController.text = hex;
        _errorMessage = null;
      });

      _saveHistory();
    } catch (e) {
      setState(() => _errorMessage = '유효한 RGB 값을 입력하세요');
    }
  }

  void _saveHistory() {
    _db.insertHistory(
      toolType: '변환도구',
      toolName: 'HEX ↔ RGB 변환',
      inputData: '#${_hexController.text}',
      outputData: 'RGB(${_rController.text}, ${_gController.text}, ${_bController.text})',
    );
  }

  void _copyHex() {
    Clipboard.setData(ClipboardData(text: '#${_hexController.text}'));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('HEX 코드가 복사되었습니다'), duration: Duration(seconds: 2)),
    );
  }

  void _copyRgb() {
    Clipboard.setData(ClipboardData(text: 'rgb(${_rController.text}, ${_gController.text}, ${_bController.text})'));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('RGB 값이 복사되었습니다'), duration: Duration(seconds: 2)),
    );
  }

  void _copyRgba() {
    Clipboard.setData(ClipboardData(text: 'rgba(${_rController.text}, ${_gController.text}, ${_bController.text}, 1)'));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('RGBA 값이 복사되었습니다'), duration: Duration(seconds: 2)),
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
                        Expanded(child: _buildColorPreview()),
                        const SizedBox(width: 20),
                        Expanded(child: _buildConverterPanel()),
                      ],
                    );
                  } else {
                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          SizedBox(height: 300, child: _buildColorPreview()),
                          const SizedBox(height: 20),
                          _buildConverterPanel(),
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
          child: const FaIcon(FontAwesomeIcons.palette, color: AppColors.success, size: 24),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('HEX ↔ RGB 변환', style: AppTextStyles.heading3),
            Text(
              'HEX 색상코드와 RGB 값 간 상호 변환',
              style: TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildColorPreview() {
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
            child: const Text('미리보기', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _currentColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: _currentColor.withValues(alpha: 0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
            child: Column(
              children: [
                _buildColorInfoRow('HEX', '#${_hexController.text}', _copyHex),
                const SizedBox(height: 8),
                _buildColorInfoRow('RGB', 'rgb(${_rController.text}, ${_gController.text}, ${_bController.text})', _copyRgb),
                const SizedBox(height: 8),
                _buildColorInfoRow('RGBA', 'rgba(${_rController.text}, ${_gController.text}, ${_bController.text}, 1)', _copyRgba),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorInfoRow(String label, String value, VoidCallback onCopy) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 50,
            child: Text(label, style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontFamily: 'monospace', fontSize: 13)),
          ),
          IconButton(
            icon: const FaIcon(FontAwesomeIcons.copy, size: 12),
            onPressed: onCopy,
            color: AppColors.textMuted,
            iconSize: 14,
            splashRadius: 16,
          ),
        ],
      ),
    );
  }

  Widget _buildConverterPanel() {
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
            child: const Text('변환', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // HEX Input
                const Text('HEX', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: const BorderRadius.horizontal(left: Radius.circular(8)),
                      ),
                      child: const Text('#', style: TextStyle(fontFamily: 'monospace', fontSize: 16)),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _hexController,
                        style: const TextStyle(fontFamily: 'monospace', fontSize: 16),
                        decoration: InputDecoration(
                          hintText: 'FFFFFF',
                          border: OutlineInputBorder(
                            borderRadius: const BorderRadius.horizontal(right: Radius.circular(8)),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: AppColors.background,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                        ),
                        onChanged: (_) => _updateFromHex(),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9A-Fa-f]')),
                          LengthLimitingTextInputFormatter(6),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // RGB Inputs
                const Text('RGB', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _buildRgbInput('R', _rController, Colors.red)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildRgbInput('G', _gController, Colors.green)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildRgbInput('B', _bController, Colors.blue)),
                  ],
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const FaIcon(FontAwesomeIcons.circleExclamation, color: AppColors.danger, size: 14),
                        const SizedBox(width: 8),
                        Expanded(child: Text(_errorMessage!, style: const TextStyle(color: AppColors.danger, fontSize: 12))),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                // Preset colors
                const Text('프리셋 색상', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildPresetColor('177DFF', Colors.blue),
                    _buildPresetColor('31CE36', Colors.green),
                    _buildPresetColor('F25961', Colors.red),
                    _buildPresetColor('FFAD46', Colors.orange),
                    _buildPresetColor('716ACA', Colors.purple),
                    _buildPresetColor('48ABF7', Colors.lightBlue),
                    _buildPresetColor('000000', Colors.black),
                    _buildPresetColor('FFFFFF', Colors.white),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRgbInput(String label, TextEditingController controller, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 16),
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            hintText: '0',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
            filled: true,
            fillColor: AppColors.background,
            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          ),
          keyboardType: TextInputType.number,
          onChanged: (_) => _updateFromRgb(),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(3),
          ],
        ),
      ],
    );
  }

  Widget _buildPresetColor(String hex, Color color) {
    return InkWell(
      onTap: () {
        _hexController.text = hex;
        _updateFromHex();
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 4, offset: const Offset(0, 2)),
          ],
        ),
      ),
    );
  }
}
