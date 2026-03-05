import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class JwtDecoderScreen extends StatefulWidget {
  const JwtDecoderScreen({super.key});

  @override
  State<JwtDecoderScreen> createState() => _JwtDecoderScreenState();
}

class _JwtDecoderScreenState extends State<JwtDecoderScreen> {
  final TextEditingController _inputController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();

  Map<String, dynamic>? _header;
  Map<String, dynamic>? _payload;
  String? _signature;
  String? _errorMessage;
  bool _isExpired = false;
  DateTime? _expirationDate;
  DateTime? _issuedAt;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _decode() {
    final token = _inputController.text.trim();
    if (token.isEmpty) {
      setState(() {
        _header = null;
        _payload = null;
        _signature = null;
        _errorMessage = null;
      });
      return;
    }

    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        throw Exception('JWT는 3개의 부분(header.payload.signature)으로 구성되어야 합니다');
      }

      // Decode header
      final headerJson = _decodeBase64(parts[0]);
      _header = jsonDecode(headerJson);

      // Decode payload
      final payloadJson = _decodeBase64(parts[1]);
      _payload = jsonDecode(payloadJson);

      // Signature
      _signature = parts[2];

      // Check expiration
      if (_payload!.containsKey('exp')) {
        final exp = _payload!['exp'];
        _expirationDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
        _isExpired = _expirationDate!.isBefore(DateTime.now());
      } else {
        _expirationDate = null;
        _isExpired = false;
      }

      // Check issued at
      if (_payload!.containsKey('iat')) {
        final iat = _payload!['iat'];
        _issuedAt = DateTime.fromMillisecondsSinceEpoch(iat * 1000);
      } else {
        _issuedAt = null;
      }

      setState(() {
        _errorMessage = null;
      });

      _db.insertHistory(
        toolType: '분석도구',
        toolName: 'JWT 디코더',
        inputData: token,
        outputData: 'Header: $headerJson\nPayload: $payloadJson',
      );
    } catch (e) {
      setState(() {
        _header = null;
        _payload = null;
        _signature = null;
        _errorMessage = 'JWT 파싱 오류: ${e.toString().replaceAll('Exception: ', '')}';
      });
    }
  }

  String _decodeBase64(String str) {
    String normalized = str.replaceAll('-', '+').replaceAll('_', '/');
    while (normalized.length % 4 != 0) {
      normalized += '=';
    }
    return utf8.decode(base64Decode(normalized));
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label 복사되었습니다'), duration: const Duration(seconds: 2)),
    );
  }

  void _clearAll() {
    setState(() {
      _inputController.clear();
      _header = null;
      _payload = null;
      _signature = null;
      _errorMessage = null;
    });
  }

  void _loadSample() {
    // Sample JWT token (expired for demo)
    _inputController.text = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkhvbmcgR2lsZG9uZyIsImVtYWlsIjoiaG9uZ0BleGFtcGxlLmNvbSIsInJvbGUiOiJhZG1pbiIsImlhdCI6MTcwNDA2NzIwMCwiZXhwIjoxNzM1Njg5NjAwfQ.dGVzdF9zaWduYXR1cmVfaGVyZQ';
    _decode();
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
           '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:${dt.second.toString().padLeft(2, '0')}';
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
                          SizedBox(height: 300, child: _buildInputPanel()),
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
            color: AppColors.info.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const FaIcon(FontAwesomeIcons.key, color: AppColors.info, size: 24),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('JWT 디코더', style: AppTextStyles.heading3),
            Text(
              'JWT 토큰을 디코딩하여 헤더와 페이로드를 분석합니다',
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
                const Text('JWT 토큰', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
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
                hintText: 'JWT 토큰을 입력하세요 (xxxxx.yyyyy.zzzzz)',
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
              icon: const FaIcon(FontAwesomeIcons.unlockKeyhole, size: 14),
              label: const Text('디코딩'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.info,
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

  Widget _buildResultPanel() {
    if (_header == null || _payload == null) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FaIcon(FontAwesomeIcons.key, size: 48, color: AppColors.textMuted.withValues(alpha: 0.3)),
              const SizedBox(height: 16),
              Text('JWT 토큰을 입력하면\n분석 결과가 여기에 표시됩니다', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          // Status Card
          if (_expirationDate != null)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _isExpired ? AppColors.danger.withValues(alpha: 0.1) : AppColors.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _isExpired ? AppColors.danger.withValues(alpha: 0.3) : AppColors.success.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  FaIcon(
                    _isExpired ? FontAwesomeIcons.clockRotateLeft : FontAwesomeIcons.circleCheck,
                    color: _isExpired ? AppColors.danger : AppColors.success,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isExpired ? '토큰 만료됨' : '토큰 유효함',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: _isExpired ? AppColors.danger : AppColors.success,
                          ),
                        ),
                        Text(
                          '만료: ${_formatDateTime(_expirationDate!)}',
                          style: TextStyle(fontSize: 12, color: _isExpired ? AppColors.danger : AppColors.success),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // Header Section
          _buildSection('Header', _header!, Colors.blue),
          const SizedBox(height: 16),

          // Payload Section
          _buildSection('Payload', _payload!, Colors.green),
          const SizedBox(height: 16),

          // Signature Section
          Container(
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
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('Signature', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const FaIcon(FontAwesomeIcons.copy, size: 14),
                        onPressed: () => _copyToClipboard(_signature!, 'Signature가'),
                        color: AppColors.textMuted,
                        splashRadius: 18,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SelectableText(
                    _signature ?? '',
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.orange),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, Map<String, dynamic> data, Color color) {
    final formattedJson = const JsonEncoder.withIndent('  ').convert(data);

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
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                ),
                const Spacer(),
                IconButton(
                  icon: const FaIcon(FontAwesomeIcons.copy, size: 14),
                  onPressed: () => _copyToClipboard(formattedJson, '$title가'),
                  color: AppColors.textMuted,
                  splashRadius: 18,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: data.entries.map((entry) {
                String displayValue = entry.value.toString();
                String? subtitle;

                // Special handling for timestamps
                if ((entry.key == 'exp' || entry.key == 'iat' || entry.key == 'nbf') && entry.value is int) {
                  final dt = DateTime.fromMillisecondsSinceEpoch(entry.value * 1000);
                  subtitle = _formatDateTime(dt);
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 80,
                        child: Text(
                          entry.key,
                          style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SelectableText(
                              displayValue,
                              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                            ),
                            if (subtitle != null)
                              Text(subtitle, style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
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
