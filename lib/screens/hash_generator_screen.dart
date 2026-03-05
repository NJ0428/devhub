import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:crypto/crypto.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class HashGeneratorScreen extends StatefulWidget {
  const HashGeneratorScreen({super.key});

  @override
  State<HashGeneratorScreen> createState() => _HashGeneratorScreenState();
}

class _HashGeneratorScreenState extends State<HashGeneratorScreen> {
  final TextEditingController _inputController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();

  Map<String, String> _hashes = {};
  bool _uppercase = false;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _generateHashes() {
    final input = _inputController.text;
    if (input.isEmpty) {
      setState(() => _hashes = {});
      return;
    }

    final bytes = utf8.encode(input);

    setState(() {
      _hashes = {
        'MD5': _formatHash(md5.convert(bytes).toString()),
        'SHA-1': _formatHash(sha1.convert(bytes).toString()),
        'SHA-224': _formatHash(sha224.convert(bytes).toString()),
        'SHA-256': _formatHash(sha256.convert(bytes).toString()),
        'SHA-384': _formatHash(sha384.convert(bytes).toString()),
        'SHA-512': _formatHash(sha512.convert(bytes).toString()),
      };
    });

    _db.insertHistory(
      toolType: '유틸리티',
      toolName: '해시 생성기',
      inputData: input,
      outputData: 'MD5: ${_hashes['MD5']}',
    );
  }

  String _formatHash(String hash) {
    return _uppercase ? hash.toUpperCase() : hash.toLowerCase();
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('클립보드에 복사되었습니다'), duration: Duration(seconds: 2)),
    );
  }

  void _clearAll() {
    setState(() {
      _inputController.clear();
      _hashes = {};
    });
  }

  void _loadSample() {
    _inputController.text = 'Hello, DevHub!';
    _generateHashes();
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
            color: AppColors.warning.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const FaIcon(FontAwesomeIcons.hashtag, color: AppColors.warning, size: 24),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('해시 생성기', style: AppTextStyles.heading3),
            Text(
              'MD5, SHA-256 등 다양한 해시값을 생성합니다',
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
                hintText: '해시를 생성할 텍스트를 입력하세요...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
              onChanged: (_) => _generateHashes(),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
            child: Column(
              children: [
                Row(
                  children: [
                    Checkbox(
                      value: _uppercase,
                      onChanged: (v) {
                        setState(() => _uppercase = v ?? false);
                        _generateHashes();
                      },
                      activeColor: AppColors.warning,
                    ),
                    const Text('대문자 출력', style: TextStyle(fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: _generateHashes,
                  icon: const FaIcon(FontAwesomeIcons.hashtag, size: 14),
                  label: const Text('해시 생성'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.warning,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    minimumSize: const Size(double.infinity, 44),
                  ),
                ),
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
            child: const Text('해시 결과', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          ),
          if (_hashes.isEmpty)
            Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FaIcon(FontAwesomeIcons.hashtag, size: 48, color: AppColors.textMuted.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  Text('텍스트를 입력하면\n해시값이 표시됩니다', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: _hashes.entries.map((entry) => _buildHashRow(entry.key, entry.value)).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHashRow(String algorithm, String hash) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  algorithm,
                  style: const TextStyle(color: AppColors.warning, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${hash.length * 4} bits',
                style: TextStyle(color: AppColors.textMuted, fontSize: 11),
              ),
              const Spacer(),
              IconButton(
                icon: const FaIcon(FontAwesomeIcons.copy, size: 12),
                onPressed: () => _copyToClipboard(hash),
                color: AppColors.textMuted,
                splashRadius: 16,
                iconSize: 14,
              ),
            ],
          ),
          const SizedBox(height: 8),
          SelectableText(
            hash,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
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
