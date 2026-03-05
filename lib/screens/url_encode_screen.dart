import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class UrlEncodeScreen extends StatefulWidget {
  const UrlEncodeScreen({super.key});

  @override
  State<UrlEncodeScreen> createState() => _UrlEncodeScreenState();
}

class _UrlEncodeScreenState extends State<UrlEncodeScreen> {
  final TextEditingController _inputController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();

  String _outputText = '';
  bool _encodeAll = false; // true: 모든 문자 인코딩, false: 특수문자만

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _encode() {
    final input = _inputController.text;
    if (input.isEmpty) {
      setState(() => _outputText = '');
      return;
    }

    String encoded;
    if (_encodeAll) {
      // 모든 문자를 인코딩
      encoded = Uri.encodeComponent(input);
    } else {
      // URL 전체 인코딩 (스키마, 경로 유지)
      encoded = Uri.encodeFull(input);
    }

    setState(() => _outputText = encoded);

    // 히스토리 저장
    _db.insertHistory(
      toolType: '변환도구',
      toolName: 'URL 인코딩',
      inputData: input,
      outputData: encoded,
    );
  }

  void _copyToClipboard() {
    if (_outputText.isEmpty) return;

    Clipboard.setData(ClipboardData(text: _outputText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('클립보드에 복사되었습니다'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _clearAll() {
    setState(() {
      _inputController.clear();
      _outputText = '';
    });
  }

  void _loadSample() {
    _inputController.text = 'https://example.com/search?q=한글 검색어&name=홍길동';
    _encode();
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
          child: const FaIcon(
            FontAwesomeIcons.link,
            color: AppColors.success,
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('URL 인코딩', style: AppTextStyles.heading3),
            Text(
              '문자열을 URL 인코딩 형식으로 변환합니다',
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
                  '입력',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const Spacer(),
                _buildToolButton(
                  icon: FontAwesomeIcons.flask,
                  tooltip: '샘플 데이터',
                  onPressed: _loadSample,
                ),
                _buildToolButton(
                  icon: FontAwesomeIcons.trashCan,
                  tooltip: '지우기',
                  onPressed: _clearAll,
                ),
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
                hintText: '인코딩할 URL 또는 문자열을 입력하세요...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
              onChanged: (_) => _encode(),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Checkbox(
                      value: _encodeAll,
                      onChanged: (value) {
                        setState(() => _encodeAll = value ?? false);
                        _encode();
                      },
                      activeColor: AppColors.primary,
                    ),
                    const Text('모든 문자 인코딩', style: TextStyle(fontSize: 13)),
                    const SizedBox(width: 8),
                    Tooltip(
                      message: '체크 시: 모든 문자를 %XX 형식으로 변환\n미체크 시: URL 구조를 유지하며 특수문자만 변환',
                      child: FaIcon(
                        FontAwesomeIcons.circleQuestion,
                        size: 14,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: _encode,
                  icon: const FaIcon(FontAwesomeIcons.lock, size: 14),
                  label: const Text('인코딩'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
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
                  '인코딩 결과',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const Spacer(),
                _buildToolButton(
                  icon: FontAwesomeIcons.copy,
                  tooltip: '복사',
                  onPressed: _outputText.isNotEmpty ? _copyToClipboard : null,
                ),
              ],
            ),
          ),
          Expanded(
            child: _outputText.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(
                          FontAwesomeIcons.lock,
                          size: 48,
                          color: AppColors.textMuted.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '인코딩된 결과가 여기에 표시됩니다',
                          style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: SelectableText(
                      _outputText,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                    ),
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
