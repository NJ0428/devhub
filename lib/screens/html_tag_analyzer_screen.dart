import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class HtmlTagAnalyzerScreen extends StatefulWidget {
  const HtmlTagAnalyzerScreen({super.key});

  @override
  State<HtmlTagAnalyzerScreen> createState() => _HtmlTagAnalyzerScreenState();
}

class _HtmlTagAnalyzerScreenState extends State<HtmlTagAnalyzerScreen> {
  final TextEditingController _inputController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();

  Map<String, int> _tagCounts = {};
  List<HtmlTagInfo> _tagList = [];
  String? _errorMessage;
  int _totalTags = 0;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _analyze() {
    final input = _inputController.text.trim();
    if (input.isEmpty) {
      setState(() {
        _tagCounts = {};
        _tagList = [];
        _errorMessage = null;
        _totalTags = 0;
      });
      return;
    }

    try {
      // 태그 패턴: <tagname ...> 또는 </tagname>
      final tagPattern = RegExp(r'<\/?([a-zA-Z][a-zA-Z0-9]*)[^>]*>', caseSensitive: false);
      final attrPattern = RegExp(r'''(\w+)=["']([^"']*)["']''');

      final tagCounts = <String, int>{};
      final tagList = <HtmlTagInfo>[];

      for (final match in tagPattern.allMatches(input)) {
        final fullTag = match.group(0) ?? '';
        final tagName = match.group(1)?.toLowerCase() ?? '';
        final isClosing = fullTag.startsWith('</');
        final isSelfClosing = fullTag.endsWith('/>');

        // 태그 카운트
        if (!isClosing) {
          tagCounts[tagName] = (tagCounts[tagName] ?? 0) + 1;

          // 속성 추출
          final attributes = <String, String>{};
          for (final attrMatch in attrPattern.allMatches(fullTag)) {
            final attrName = attrMatch.group(1) ?? '';
            final attrValue = attrMatch.group(2) ?? '';
            attributes[attrName] = attrValue;
          }

          tagList.add(HtmlTagInfo(
            tagName: tagName,
            fullTag: fullTag,
            attributes: attributes,
            isSelfClosing: isSelfClosing,
            position: match.start,
          ));
        }
      }

      // 태그 카운트 정렬 (많은 순)
      final sortedCounts = Map.fromEntries(
        tagCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
      );

      setState(() {
        _tagCounts = sortedCounts;
        _tagList = tagList;
        _errorMessage = null;
        _totalTags = tagList.length;
      });

      // 히스토리 저장
      _db.insertHistory(
        toolType: '분석도구',
        toolName: 'HTML 태그 분석기',
        inputData: input,
        outputData: sortedCounts.entries.map((e) => '${e.key}: ${e.value}').join('\n'),
      );
    } catch (e) {
      setState(() {
        _tagCounts = {};
        _tagList = [];
        _errorMessage = '분석 오류: ${e.toString()}';
      });
    }
  }

  void _copyReport() {
    if (_tagCounts.isEmpty) return;

    final buffer = StringBuffer();
    buffer.writeln('=== HTML 태그 분석 보고서 ===');
    buffer.writeln('총 태그 수: $_totalTags개');
    buffer.writeln('고유 태그 종류: ${_tagCounts.length}개');
    buffer.writeln('\n--- 태그별 사용 횟수 ---');
    _tagCounts.forEach((tag, count) {
      buffer.writeln('$tag: $count회');
    });

    Clipboard.setData(ClipboardData(text: buffer.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('분석 보고서가 복사되었습니다'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _clearAll() {
    setState(() {
      _inputController.clear();
      _tagCounts = {};
      _tagList = [];
      _errorMessage = null;
      _totalTags = 0;
    });
  }

  void _loadSample() {
    _inputController.text = '''<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>샘플 페이지</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <header>
        <nav class="main-nav">
            <a href="/" class="logo">로고</a>
            <ul class="menu">
                <li><a href="/about">소개</a></li>
                <li><a href="/services">서비스</a></li>
                <li><a href="/contact">연락처</a></li>
            </ul>
        </nav>
    </header>
    <main>
        <section id="hero">
            <h1>환영합니다</h1>
            <p>이것은 샘플 HTML 페이지입니다.</p>
            <button class="btn btn-primary">시작하기</button>
        </section>
        <section id="features">
            <div class="container">
                <h2>주요 기능</h2>
                <div class="feature-grid">
                    <div class="feature">
                        <img src="icon1.png" alt="기능1">
                        <h3>기능 1</h3>
                        <p>설명 텍스트</p>
                    </div>
                    <div class="feature">
                        <img src="icon2.png" alt="기능2">
                        <h3>기능 2</h3>
                        <p>설명 텍스트</p>
                    </div>
                </div>
            </div>
        </section>
    </main>
    <footer>
        <p>&copy; 2024 샘플 사이트</p>
    </footer>
    <script src="app.js"></script>
</body>
</html>''';
    _analyze();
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
                          SizedBox(height: 400, child: _buildInputPanel()),
                          const SizedBox(height: 20),
                          SizedBox(height: 500, child: _buildOutputPanel()),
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
            color: AppColors.danger.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const FaIcon(
            FontAwesomeIcons.code,
            color: AppColors.danger,
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('HTML 태그 분석기', style: AppTextStyles.heading3),
            Text(
              'HTML 코드의 태그 구조와 속성을 분석합니다',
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
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'HTML',
                    style: TextStyle(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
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
                hintText: 'HTML 코드를 입력하세요...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
            ),
          ),
          if (_errorMessage != null)
            Container(
              padding: const EdgeInsets.all(12),
              color: AppColors.danger.withValues(alpha: 0.1),
              child: Row(
                children: [
                  const FaIcon(FontAwesomeIcons.circleExclamation,
                      color: AppColors.danger, size: 14),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: AppColors.danger, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: ElevatedButton.icon(
              onPressed: _analyze,
              icon: const FaIcon(FontAwesomeIcons.magnifyingGlass, size: 14),
              label: const Text('분석'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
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
                  '분석 결과',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const Spacer(),
                _buildToolButton(
                  icon: FontAwesomeIcons.copy,
                  tooltip: '보고서 복사',
                  onPressed: _tagCounts.isNotEmpty ? _copyReport : null,
                ),
              ],
            ),
          ),
          Expanded(
            child: _tagCounts.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(
                          FontAwesomeIcons.tags,
                          size: 48,
                          color: AppColors.textMuted.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '분석 결과가 여기에 표시됩니다',
                          style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                        ),
                      ],
                    ),
                  )
                : DefaultTabController(
                    length: 2,
                    child: Column(
                      children: [
                        Container(
                          decoration: const BoxDecoration(
                            border: Border(bottom: BorderSide(color: AppColors.border)),
                          ),
                          child: TabBar(
                            tabs: const [
                              Tab(text: '요약'),
                              Tab(text: '태그 목록'),
                            ],
                            labelColor: AppColors.primary,
                            unselectedLabelColor: AppColors.textMuted,
                            indicatorColor: AppColors.primary,
                          ),
                        ),
                        Expanded(
                          child: TabBarView(
                            children: [
                              _buildSummaryTab(),
                              _buildTagListTab(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 통계 카드
        Row(
          children: [
            Expanded(child: _buildStatCard('총 태그 수', '$_totalTags개', AppColors.primary)),
            const SizedBox(width: 12),
            Expanded(child: _buildStatCard('고유 태그', '${_tagCounts.length}종류', AppColors.info)),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          '태그별 사용 횟수',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        const SizedBox(height: 12),
        // 태그 카운트 목록
        ..._tagCounts.entries.map((e) => _buildTagCountItem(e.key, e.value)),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagCountItem(String tag, int count) {
    final maxCount = _tagCounts.values.first;
    final percentage = count / maxCount;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getTagColor(tag).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '<$tag>',
                style: TextStyle(
                  color: _getTagColor(tag),
                  fontFamily: 'monospace',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Stack(
              children: [
                Container(
                  height: 20,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: percentage,
                  child: Container(
                    height: 20,
                    decoration: BoxDecoration(
                      color: _getTagColor(tag).withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 40,
            child: Text(
              '$count',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagListTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _tagList.length,
      itemBuilder: (context, index) => _buildTagItem(_tagList[index], index),
    );
  }

  Widget _buildTagItem(HtmlTagInfo tag, int index) {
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
              Text(
                '#${index + 1}',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getTagColor(tag.tagName).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '<${tag.tagName}>',
                  style: TextStyle(
                    color: _getTagColor(tag.tagName),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              if (tag.isSelfClosing) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.textMuted.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'self-closing',
                    style: TextStyle(fontSize: 10, color: AppColors.textMuted),
                  ),
                ),
              ],
            ],
          ),
          if (tag.attributes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: tag.attributes.entries.map((attr) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                      children: [
                        TextSpan(
                          text: attr.key,
                          style: const TextStyle(color: AppColors.info),
                        ),
                        const TextSpan(
                          text: '=',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                        TextSpan(
                          text: '"${attr.value}"',
                          style: const TextStyle(color: AppColors.success),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Color _getTagColor(String tag) {
    switch (tag) {
      case 'html':
      case 'head':
      case 'body':
        return AppColors.danger;
      case 'div':
      case 'span':
      case 'section':
      case 'article':
      case 'main':
      case 'header':
      case 'footer':
      case 'nav':
      case 'aside':
        return AppColors.primary;
      case 'h1':
      case 'h2':
      case 'h3':
      case 'h4':
      case 'h5':
      case 'h6':
      case 'p':
      case 'a':
        return AppColors.info;
      case 'ul':
      case 'ol':
      case 'li':
        return AppColors.success;
      case 'img':
      case 'video':
      case 'audio':
      case 'source':
        return AppColors.warning;
      case 'input':
      case 'button':
      case 'form':
      case 'select':
      case 'textarea':
        return Colors.purple;
      case 'script':
      case 'style':
      case 'link':
      case 'meta':
        return Colors.brown;
      default:
        return AppColors.textMuted;
    }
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

class HtmlTagInfo {
  final String tagName;
  final String fullTag;
  final Map<String, String> attributes;
  final bool isSelfClosing;
  final int position;

  HtmlTagInfo({
    required this.tagName,
    required this.fullTag,
    required this.attributes,
    required this.isSelfClosing,
    required this.position,
  });
}
