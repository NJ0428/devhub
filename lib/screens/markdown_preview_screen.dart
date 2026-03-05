import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class MarkdownPreviewScreen extends StatefulWidget {
  const MarkdownPreviewScreen({super.key});

  @override
  State<MarkdownPreviewScreen> createState() => _MarkdownPreviewScreenState();
}

class _MarkdownPreviewScreenState extends State<MarkdownPreviewScreen> {
  final TextEditingController _inputController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();
  final ScrollController _previewScrollController = ScrollController();

  bool _isSplitView = true;

  @override
  void dispose() {
    _inputController.dispose();
    _previewScrollController.dispose();
    super.dispose();
  }

  void _copyToClipboard() {
    Clipboard.setData(ClipboardData(text: _inputController.text));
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
    });
  }

  void _saveToHistory() {
    final input = _inputController.text.trim();
    if (input.isEmpty) return;

    _db.insertHistory(
      toolType: '기본도구',
      toolName: 'Markdown 미리보기',
      inputData: input,
      outputData: input,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('히스토리에 저장되었습니다'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _loadSampleMarkdown() {
    const sample = '''# DevHub - 개발자 도구 모음

## 소개

**DevHub**은 개발자를 위한 올인원 도구 모음입니다.
다양한 개발 도구를 한 곳에서 편리하게 사용할 수 있습니다.

## 주요 기능

### 기본 도구
- JSON 뷰어
- YAML 뷰어
- **Markdown 미리보기** *(현재 사용 중)*

### 변환 도구
1. XML ↔ JSON 변환
2. URL 인코딩/디코딩
3. Base64 인코딩/디코딩

## 코드 예시

\`\`\`dart
void main() {
  print('Hello, DevHub!');
}
\`\`\`

인라인 코드: \`const value = 42;\`

## 표

| 도구 | 설명 | 상태 |
|------|------|------|
| JSON 뷰어 | JSON 파싱 및 시각화 | 완료 |
| YAML 뷰어 | YAML 파싱 | 완료 |
| Markdown | 미리보기 | 완료 |

## 인용문

> "좋은 도구는 개발자의 생산성을 높여줍니다."
>
> — DevHub Team

## 체크리스트

- [x] JSON 뷰어 구현
- [x] YAML 뷰어 구현
- [x] Markdown 미리보기 구현
- [ ] 추가 기능 개발 중

---

더 자세한 정보는 [여기](https://example.com)를 참조하세요.

![이미지 설명](https://via.placeholder.com/150)
''';
    _inputController.text = sample;
    setState(() {});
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
                  if (constraints.maxWidth >= 900 && _isSplitView) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildInputPanel()),
                        const SizedBox(width: 20),
                        Expanded(child: _buildPreviewPanel()),
                      ],
                    );
                  } else {
                    return _isSplitView
                        ? SingleChildScrollView(
                            child: Column(
                              children: [
                                SizedBox(
                                  height: 400,
                                  child: _buildInputPanel(),
                                ),
                                const SizedBox(height: 20),
                                SizedBox(
                                  height: 400,
                                  child: _buildPreviewPanel(),
                                ),
                              ],
                            ),
                          )
                        : _buildPreviewPanel();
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
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const FaIcon(
            FontAwesomeIcons.markdown,
            color: AppColors.primary,
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Markdown 미리보기',
                style: AppTextStyles.heading3,
              ),
              Text(
                'Markdown 문서를 실시간으로 렌더링하여 미리보기',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              _buildViewToggle(
                icon: FontAwesomeIcons.tableColumns,
                tooltip: '분할 뷰',
                isSelected: _isSplitView,
                onPressed: () => setState(() => _isSplitView = true),
              ),
              _buildViewToggle(
                icon: FontAwesomeIcons.eye,
                tooltip: '미리보기만',
                isSelected: !_isSplitView,
                onPressed: () => setState(() => _isSplitView = false),
              ),
            ],
          ),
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
              border: Border(
                bottom: BorderSide(color: AppColors.border),
              ),
            ),
            child: Row(
              children: [
                const Text(
                  '편집',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                _buildToolButton(
                  icon: FontAwesomeIcons.flask,
                  tooltip: '샘플 데이터',
                  onPressed: _loadSampleMarkdown,
                ),
                _buildToolButton(
                  icon: FontAwesomeIcons.copy,
                  tooltip: '복사',
                  onPressed: _inputController.text.isNotEmpty ? _copyToClipboard : null,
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
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                height: 1.5,
              ),
              decoration: const InputDecoration(
                hintText: 'Markdown 텍스트를 입력하세요...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.border),
              ),
            ),
            child: Row(
              children: [
                _buildStatusChip(
                  '${_inputController.text.length} 자',
                  AppColors.info,
                ),
                const SizedBox(width: 8),
                _buildStatusChip(
                  '${_inputController.text.split('\n').length} 줄',
                  AppColors.secondary,
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _inputController.text.isNotEmpty ? _saveToHistory : null,
                  icon: const FaIcon(FontAwesomeIcons.floppyDisk, size: 12),
                  label: const Text('저장'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewPanel() {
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
              border: Border(
                bottom: BorderSide(color: AppColors.border),
              ),
            ),
            child: Row(
              children: [
                const Text(
                  '미리보기',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                if (!_isSplitView)
                  TextButton.icon(
                    onPressed: () => setState(() => _isSplitView = true),
                    icon: const FaIcon(FontAwesomeIcons.penToSquare, size: 12),
                    label: const Text('편집'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: _inputController.text.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(
                          FontAwesomeIcons.markdown,
                          size: 48,
                          color: AppColors.textMuted.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Markdown 텍스트를 입력하면\n미리보기가 여기에 표시됩니다',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : Markdown(
                    controller: _previewScrollController,
                    data: _inputController.text,
                    selectable: true,
                    styleSheet: MarkdownStyleSheet(
                      h1: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      h2: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      h3: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      h4: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      p: const TextStyle(
                        fontSize: 14,
                        height: 1.6,
                        color: AppColors.textPrimary,
                      ),
                      code: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                        backgroundColor: AppColors.background,
                        color: AppColors.danger,
                      ),
                      codeblockDecoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      blockquote: TextStyle(
                        color: AppColors.textMuted,
                        fontStyle: FontStyle.italic,
                      ),
                      blockquoteDecoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: AppColors.primary,
                            width: 4,
                          ),
                        ),
                      ),
                      blockquotePadding: const EdgeInsets.only(left: 16),
                      tableHead: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                      tableBorder: TableBorder.all(
                        color: AppColors.border,
                        width: 1,
                      ),
                      tableCellsPadding: const EdgeInsets.all(8),
                      listBullet: const TextStyle(
                        color: AppColors.primary,
                      ),
                      checkbox: TextStyle(
                        color: AppColors.success,
                      ),
                      horizontalRuleDecoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: AppColors.border,
                            width: 1,
                          ),
                        ),
                      ),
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

  Widget _buildViewToggle({
    required IconData icon,
    required String tooltip,
    required bool isSelected,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: FaIcon(
            icon,
            size: 12,
            color: isSelected ? Colors.white : AppColors.textMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
