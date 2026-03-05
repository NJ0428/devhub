import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class DiffViewerScreen extends StatefulWidget {
  const DiffViewerScreen({super.key});

  @override
  State<DiffViewerScreen> createState() => _DiffViewerScreenState();
}

class _DiffViewerScreenState extends State<DiffViewerScreen> {
  final TextEditingController _leftController = TextEditingController();
  final TextEditingController _rightController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();

  List<_DiffLine> _diffLines = [];
  int _addedCount = 0;
  int _removedCount = 0;
  int _unchangedCount = 0;
  bool _ignoreWhitespace = false;
  bool _ignoreCase = false;

  @override
  void dispose() {
    _leftController.dispose();
    _rightController.dispose();
    super.dispose();
  }

  void _compare() {
    String leftText = _leftController.text;
    String rightText = _rightController.text;

    if (_ignoreCase) {
      leftText = leftText.toLowerCase();
      rightText = rightText.toLowerCase();
    }

    final leftLines = leftText.split('\n');
    final rightLines = rightText.split('\n');

    _diffLines = _computeDiff(leftLines, rightLines);

    _addedCount = _diffLines.where((d) => d.type == _DiffType.added).length;
    _removedCount = _diffLines.where((d) => d.type == _DiffType.removed).length;
    _unchangedCount = _diffLines.where((d) => d.type == _DiffType.unchanged).length;

    setState(() {});

    if (_diffLines.isNotEmpty) {
      _db.insertHistory(
        toolType: '분석도구',
        toolName: 'Diff 비교기',
        inputData: 'Left: ${leftLines.length}줄, Right: ${rightLines.length}줄',
        outputData: '추가: $_addedCount, 삭제: $_removedCount, 동일: $_unchangedCount',
      );
    }
  }

  List<_DiffLine> _computeDiff(List<String> left, List<String> right) {
    List<_DiffLine> result = [];

    // Simple LCS-based diff algorithm
    final lcs = _longestCommonSubsequence(left, right);
    int i = 0, j = 0, k = 0;

    while (i < left.length || j < right.length) {
      if (k < lcs.length && i < left.length && _compareLines(left[i], lcs[k])) {
        if (j < right.length && _compareLines(right[j], lcs[k])) {
          result.add(_DiffLine(text: left[i], type: _DiffType.unchanged, leftLineNum: i + 1, rightLineNum: j + 1));
          i++;
          j++;
          k++;
        } else {
          result.add(_DiffLine(text: right[j], type: _DiffType.added, rightLineNum: j + 1));
          j++;
        }
      } else if (i < left.length) {
        if (j < right.length && k < lcs.length && _compareLines(right[j], lcs[k])) {
          result.add(_DiffLine(text: left[i], type: _DiffType.removed, leftLineNum: i + 1));
          i++;
        } else if (j < right.length && i < left.length) {
          result.add(_DiffLine(text: left[i], type: _DiffType.removed, leftLineNum: i + 1));
          i++;
        } else {
          result.add(_DiffLine(text: left[i], type: _DiffType.removed, leftLineNum: i + 1));
          i++;
        }
      } else if (j < right.length) {
        result.add(_DiffLine(text: right[j], type: _DiffType.added, rightLineNum: j + 1));
        j++;
      }
    }

    return result;
  }

  bool _compareLines(String a, String b) {
    if (_ignoreWhitespace) {
      a = a.replaceAll(RegExp(r'\s+'), ' ').trim();
      b = b.replaceAll(RegExp(r'\s+'), ' ').trim();
    }
    if (_ignoreCase) {
      a = a.toLowerCase();
      b = b.toLowerCase();
    }
    return a == b;
  }

  List<String> _longestCommonSubsequence(List<String> left, List<String> right) {
    final m = left.length;
    final n = right.length;
    final dp = List.generate(m + 1, (_) => List.filled(n + 1, 0));

    for (int i = 1; i <= m; i++) {
      for (int j = 1; j <= n; j++) {
        if (_compareLines(left[i - 1], right[j - 1])) {
          dp[i][j] = dp[i - 1][j - 1] + 1;
        } else {
          dp[i][j] = dp[i - 1][j] > dp[i][j - 1] ? dp[i - 1][j] : dp[i][j - 1];
        }
      }
    }

    List<String> lcs = [];
    int i = m, j = n;
    while (i > 0 && j > 0) {
      if (_compareLines(left[i - 1], right[j - 1])) {
        lcs.insert(0, left[i - 1]);
        i--;
        j--;
      } else if (dp[i - 1][j] > dp[i][j - 1]) {
        i--;
      } else {
        j--;
      }
    }

    return lcs;
  }

  void _clearAll() {
    setState(() {
      _leftController.clear();
      _rightController.clear();
      _diffLines = [];
      _addedCount = 0;
      _removedCount = 0;
      _unchangedCount = 0;
    });
  }

  void _loadSample() {
    _leftController.text = '''function hello() {
  console.log("Hello");
  console.log("World");
  return true;
}

const x = 10;
const y = 20;''';

    _rightController.text = '''function hello() {
  console.log("Hello");
  console.log("DevHub");
  console.log("World");
  return true;
}

const x = 10;
const z = 30;''';

    _compare();
  }

  void _swapTexts() {
    final temp = _leftController.text;
    _leftController.text = _rightController.text;
    _rightController.text = temp;
    _compare();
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
            _buildOptions(),
            const SizedBox(height: 16),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 1200) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildInputPanel('원본 (Left)', _leftController)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildInputPanel('비교 대상 (Right)', _rightController)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildDiffResult()),
                      ],
                    );
                  } else {
                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: SizedBox(height: 300, child: _buildInputPanel('원본 (Left)', _leftController))),
                              const SizedBox(width: 16),
                              Expanded(child: SizedBox(height: 300, child: _buildInputPanel('비교 대상 (Right)', _rightController))),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(height: 400, child: _buildDiffResult()),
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
          child: const FaIcon(FontAwesomeIcons.codeBranch, color: AppColors.info, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Diff 비교기', style: AppTextStyles.heading3),
              Text(
                '두 텍스트의 차이점을 비교하고 시각화합니다',
                style: TextStyle(color: AppColors.textMuted, fontSize: 14),
              ),
            ],
          ),
        ),
        _buildToolButton(icon: FontAwesomeIcons.flask, tooltip: '샘플', onPressed: _loadSample),
        _buildToolButton(icon: FontAwesomeIcons.arrowRightArrowLeft, tooltip: '교환', onPressed: _swapTexts),
        _buildToolButton(icon: FontAwesomeIcons.trashCan, tooltip: '지우기', onPressed: _clearAll),
      ],
    );
  }

  Widget _buildOptions() {
    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: 16,
            children: [
              FilterChip(
                label: const Text('공백 무시', style: TextStyle(fontSize: 12)),
                selected: _ignoreWhitespace,
                onSelected: (v) {
                  setState(() => _ignoreWhitespace = v);
                  _compare();
                },
                selectedColor: AppColors.primary.withValues(alpha: 0.2),
                checkmarkColor: AppColors.primary,
              ),
              FilterChip(
                label: const Text('대소문자 무시', style: TextStyle(fontSize: 12)),
                selected: _ignoreCase,
                onSelected: (v) {
                  setState(() => _ignoreCase = v);
                  _compare();
                },
                selectedColor: AppColors.primary.withValues(alpha: 0.2),
                checkmarkColor: AppColors.primary,
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          onPressed: _compare,
          icon: const FaIcon(FontAwesomeIcons.codeBranch, size: 14),
          label: const Text('비교'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.info,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildInputPanel(String title, TextEditingController controller) {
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
            child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              maxLines: null,
              expands: true,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
              decoration: const InputDecoration(
                hintText: '텍스트를 입력하세요...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
              onChanged: (_) => _compare(),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
            child: Text(
              '${controller.text.split('\n').length} 줄',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiffResult() {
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
                const Text('비교 결과', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const Spacer(),
                if (_diffLines.isNotEmpty) ...[
                  _buildStatChip('+$_addedCount', AppColors.success),
                  const SizedBox(width: 8),
                  _buildStatChip('-$_removedCount', AppColors.danger),
                  const SizedBox(width: 8),
                  _buildStatChip('=$_unchangedCount', AppColors.textMuted),
                ],
              ],
            ),
          ),
          Expanded(
            child: _diffLines.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(FontAwesomeIcons.codeBranch, size: 48, color: AppColors.textMuted.withValues(alpha: 0.3)),
                        const SizedBox(height: 16),
                        Text('양쪽에 텍스트를 입력하면\n비교 결과가 표시됩니다', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: _diffLines.length,
                    itemBuilder: (context, index) {
                      final line = _diffLines[index];
                      return _buildDiffLine(line);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiffLine(_DiffLine line) {
    Color bgColor;
    Color textColor;
    String prefix;

    switch (line.type) {
      case _DiffType.added:
        bgColor = AppColors.success.withValues(alpha: 0.1);
        textColor = AppColors.success;
        prefix = '+';
        break;
      case _DiffType.removed:
        bgColor = AppColors.danger.withValues(alpha: 0.1);
        textColor = AppColors.danger;
        prefix = '-';
        break;
      case _DiffType.unchanged:
        bgColor = Colors.transparent;
        textColor = AppColors.textPrimary;
        prefix = ' ';
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              line.leftLineNum?.toString() ?? '',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontFamily: 'monospace'),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 30,
            child: Text(
              line.rightLineNum?.toString() ?? '',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontFamily: 'monospace'),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            prefix,
            style: TextStyle(color: textColor, fontFamily: 'monospace', fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              line.text,
              style: TextStyle(color: textColor, fontFamily: 'monospace', fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600, fontFamily: 'monospace'),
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

enum _DiffType { added, removed, unchanged }

class _DiffLine {
  final String text;
  final _DiffType type;
  final int? leftLineNum;
  final int? rightLineNum;

  _DiffLine({
    required this.text,
    required this.type,
    this.leftLineNum,
    this.rightLineNum,
  });
}
