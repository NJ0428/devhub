import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class Base64DecodeScreen extends StatefulWidget {
  const Base64DecodeScreen({super.key});

  @override
  State<Base64DecodeScreen> createState() => _Base64DecodeScreenState();
}

class _Base64DecodeScreenState extends State<Base64DecodeScreen> {
  final TextEditingController _inputController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();

  String _outputText = '';
  String? _errorMessage;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _decode() {
    final input = _inputController.text.trim();
    if (input.isEmpty) {
      setState(() {
        _outputText = '';
        _errorMessage = null;
      });
      return;
    }

    try {
      // URL Safe Base64 복원
      String normalized = input.replaceAll('-', '+').replaceAll('_', '/');

      // 패딩 추가
      while (normalized.length % 4 != 0) {
        normalized += '=';
      }

      final bytes = base64Decode(normalized);
      final decoded = utf8.decode(bytes);

      setState(() {
        _outputText = decoded;
        _errorMessage = null;
      });

      _db.insertHistory(
        toolType: '변환도구',
        toolName: 'Base64 디코딩',
        inputData: input,
        outputData: decoded,
      );
    } catch (e) {
      setState(() {
        _outputText = '';
        _errorMessage = '디코딩 오류: 유효한 Base64 문자열이 아닙니다';
      });
    }
  }

  void _copyToClipboard() {
    if (_outputText.isEmpty) return;
    Clipboard.setData(ClipboardData(text: _outputText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('클립보드에 복사되었습니다'), duration: Duration(seconds: 2)),
    );
  }

  void _clearAll() {
    setState(() {
      _inputController.clear();
      _outputText = '';
      _errorMessage = null;
    });
  }

  void _loadSample() {
    _inputController.text = 'SGVsbG8sIERldkh1YiEg7JWI64WV7ZWY7IS47JqUIQ==';
    _decode();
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
                          SizedBox(height: 350, child: _buildInputPanel()),
                          const SizedBox(height: 20),
                          SizedBox(height: 350, child: _buildOutputPanel()),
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
          child: const FaIcon(FontAwesomeIcons.fileArrowDown, color: AppColors.success, size: 24),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Base64 디코딩', style: AppTextStyles.heading3),
            Text(
              'Base64 문자열을 원본 텍스트로 디코딩합니다',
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
                const Text('입력', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const Spacer(),
                _buildToolButton(icon: FontAwesomeIcons.flask, tooltip: '샘플', onPressed: _loadSample),
                _buildToolButton(icon: FontAwesomeIcons.trashCan, tooltip: '지우기', onPressed: _clearAll),
              ],
            ),
          ),
          Expanded(
            child: TextField(
              controller: _inputController,
              maxLines: null,
              expands: true,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
              decoration: const InputDecoration(
                hintText: 'Base64 문자열을 입력하세요...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
              onChanged: (_) => _decode(),
            ),
          ),
          if (_errorMessage != null)
            Container(
              padding: const EdgeInsets.all(12),
              color: AppColors.danger.withValues(alpha: 0.1),
              child: Row(
                children: [
                  const FaIcon(FontAwesomeIcons.circleExclamation, color: AppColors.danger, size: 14),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_errorMessage!, style: const TextStyle(color: AppColors.danger, fontSize: 12))),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
            child: ElevatedButton.icon(
              onPressed: _decode,
              icon: const FaIcon(FontAwesomeIcons.fileArrowDown, size: 14),
              label: const Text('디코딩'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                minimumSize: const Size(double.infinity, 44),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutputPanel() {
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
                const Text('디코딩 결과', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const Spacer(),
                _buildToolButton(icon: FontAwesomeIcons.copy, tooltip: '복사', onPressed: _outputText.isNotEmpty ? _copyToClipboard : null),
              ],
            ),
          ),
          Expanded(
            child: _outputText.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(FontAwesomeIcons.fileArrowDown, size: 48, color: AppColors.textMuted.withValues(alpha: 0.3)),
                        const SizedBox(height: 16),
                        Text('디코딩된 결과가 여기에 표시됩니다', style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: SelectableText(_outputText, style: const TextStyle(fontFamily: 'monospace', fontSize: 13)),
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
