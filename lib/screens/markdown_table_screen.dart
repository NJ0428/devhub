import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';

class MarkdownTableScreen extends StatefulWidget {
  const MarkdownTableScreen({super.key});

  @override
  State<MarkdownTableScreen> createState() => _MarkdownTableScreenState();
}

class _MarkdownTableScreenState extends State<MarkdownTableScreen> {
  List<List<String>> _tableData = [];
  List<String> _alignments = []; // 'left', 'center', 'right'
  String _generatedMarkdown = '';
  final _csvInputController = TextEditingController();
  bool _showCsvInput = false;

  @override
  void initState() {
    super.initState();
    _initializeTable(3, 4); // 기본 3열 4행
  }

  void _initializeTable(int cols, int rows) {
    _tableData = List.generate(
      rows,
      (rowIndex) => List.generate(
        cols,
        (colIndex) => rowIndex == 0 ? '헤더 ${colIndex + 1}' : '',
      ),
    );
    _alignments = List.generate(cols, (_) => 'left');
  }

  void _addColumn() {
    setState(() {
      for (int i = 0; i < _tableData.length; i++) {
        if (i == 0) {
          _tableData[i].add('헤더 ${_tableData[0].length + 1}');
        } else {
          _tableData[i].add('');
        }
      }
      _alignments.add('left');
    });
  }

  void _removeColumn(int colIndex) {
    if (_tableData[0].length <= 1) return;
    setState(() {
      for (var row in _tableData) {
        row.removeAt(colIndex);
      }
      _alignments.removeAt(colIndex);
    });
  }

  void _addRow() {
    setState(() {
      _tableData.add(List.generate(_tableData[0].length, (_) => ''));
    });
  }

  void _removeRow(int rowIndex) {
    if (_tableData.length <= 2) return; // 최소 헤더 + 1행
    setState(() {
      _tableData.removeAt(rowIndex);
    });
  }

  void _updateCell(int row, int col, String value) {
    setState(() {
      _tableData[row][col] = value;
    });
  }

  void _setAlignment(int colIndex, String alignment) {
    setState(() {
      _alignments[colIndex] = alignment;
    });
  }

  void _generateMarkdown() {
    if (_tableData.isEmpty || _tableData[0].isEmpty) return;

    StringBuffer sb = StringBuffer();
    int cols = _tableData[0].length;

    // 각 열의 최대 너비 계산
    List<int> colWidths = List.generate(cols, (colIndex) {
      int maxWidth = 3; // 최소 너비
      for (var row in _tableData) {
        if (row[colIndex].length > maxWidth) {
          maxWidth = row[colIndex].length;
        }
      }
      return maxWidth;
    });

    // 헤더 행
    sb.write('|');
    for (int col = 0; col < cols; col++) {
      sb.write(' ${_tableData[0][col].padRight(colWidths[col])} |');
    }
    sb.writeln();

    // 구분자 행
    sb.write('|');
    for (int col = 0; col < cols; col++) {
      String separator = '-' * colWidths[col];
      switch (_alignments[col]) {
        case 'left':
          sb.write(':${separator.substring(1)}-|');
          break;
        case 'center':
          sb.write(':${separator.substring(2)}:|');
          break;
        case 'right':
          sb.write('-${separator.substring(1)}:|');
          break;
        default:
          sb.write(' $separator |');
      }
    }
    sb.writeln();

    // 데이터 행
    for (int row = 1; row < _tableData.length; row++) {
      sb.write('|');
      for (int col = 0; col < cols; col++) {
        sb.write(' ${_tableData[row][col].padRight(colWidths[col])} |');
      }
      sb.writeln();
    }

    setState(() {
      _generatedMarkdown = sb.toString().trim();
    });
  }

  void _importCsv() {
    final csvText = _csvInputController.text.trim();
    if (csvText.isEmpty) return;

    try {
      final lines = csvText.split('\n');
      final newData = <List<String>>[];
      int maxCols = 0;

      for (var line in lines) {
        // 탭 또는 쉼표로 구분
        List<String> cells;
        if (line.contains('\t')) {
          cells = line.split('\t').map((c) => c.trim()).toList();
        } else {
          cells = line.split(',').map((c) => c.trim()).toList();
        }
        if (cells.length > maxCols) maxCols = cells.length;
        newData.add(cells);
      }

      // 모든 행의 열 수 맞추기
      for (var row in newData) {
        while (row.length < maxCols) {
          row.add('');
        }
      }

      setState(() {
        _tableData = newData;
        _alignments = List.generate(maxCols, (_) => 'left');
        _showCsvInput = false;
        _csvInputController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${newData.length}행 $maxCols열 데이터를 가져왔습니다')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('CSV 파싱 오류: $e')),
      );
    }
  }

  void _copyMarkdown() {
    if (_generatedMarkdown.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: _generatedMarkdown));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Markdown 테이블이 클립보드에 복사되었습니다')),
      );
    }
  }

  void _clearTable() {
    setState(() {
      _initializeTable(3, 4);
      _generatedMarkdown = '';
    });
  }

  void _loadSampleData() {
    setState(() {
      _tableData = [
        ['기능', '무료', 'Pro', 'Enterprise'],
        ['저장 공간', '5GB', '100GB', '무제한'],
        ['사용자 수', '1명', '10명', '무제한'],
        ['API 호출', '1,000/월', '100,000/월', '무제한'],
        ['지원', '이메일', '우선 지원', '전담 매니저'],
        ['가격', '무료', '\$29/월', '문의'],
      ];
      _alignments = ['left', 'center', 'center', 'center'];
    });
  }

  @override
  void dispose() {
    _csvInputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1024;

    return Container(
      color: AppColors.background,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 헤더
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.cyan.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const FaIcon(
                    FontAwesomeIcons.table,
                    color: Colors.cyan,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Markdown 테이블 생성기',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '테이블을 편집하고 Markdown 형식으로 변환합니다',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 메인 콘텐츠
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: _buildTableEditor()),
                  const SizedBox(width: 24),
                  Expanded(flex: 1, child: _buildOutputSection()),
                ],
              )
            else
              Column(
                children: [
                  _buildTableEditor(),
                  const SizedBox(height: 24),
                  _buildOutputSection(),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableEditor() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 툴바
          Row(
            children: [
              const Text(
                '테이블 편집기',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              _buildToolButton('열 추가', FontAwesomeIcons.tableColumns, _addColumn),
              const SizedBox(width: 8),
              _buildToolButton('행 추가', FontAwesomeIcons.tableList, _addRow),
              const SizedBox(width: 8),
              _buildToolButton('CSV 가져오기', FontAwesomeIcons.fileImport, () {
                setState(() => _showCsvInput = !_showCsvInput);
              }),
              const SizedBox(width: 8),
              _buildToolButton('샘플', FontAwesomeIcons.flask, _loadSampleData),
              const SizedBox(width: 8),
              _buildToolButton('초기화', FontAwesomeIcons.trash, _clearTable, color: Colors.red),
            ],
          ),
          const SizedBox(height: 16),

          // CSV 입력 영역
          if (_showCsvInput) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.cyan.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CSV 또는 탭으로 구분된 데이터 붙여넣기',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _csvInputController,
                    maxLines: 5,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                    decoration: InputDecoration(
                      hintText: '헤더1,헤더2,헤더3\n데이터1,데이터2,데이터3\n...',
                      hintStyle: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.5)),
                      filled: true,
                      fillColor: AppColors.cardBackground,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => setState(() => _showCsvInput = false),
                        child: const Text('취소'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _importCsv,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan),
                        child: const Text('가져오기', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // 정렬 설정
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '열 정렬',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(_alignments.length, (colIndex) {
                      return Container(
                        margin: const EdgeInsets.only(right: 8),
                        child: Row(
                          children: [
                            Text(
                              '${colIndex + 1}열:',
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            ),
                            const SizedBox(width: 4),
                            _buildAlignmentButton(colIndex, 'left', Icons.format_align_left),
                            _buildAlignmentButton(colIndex, 'center', Icons.format_align_center),
                            _buildAlignmentButton(colIndex, 'right', Icons.format_align_right),
                            if (colIndex < _alignments.length - 1 && _tableData[0].length > 1)
                              IconButton(
                                icon: const Icon(Icons.close, size: 14),
                                onPressed: () => _removeColumn(colIndex),
                                color: Colors.red,
                                tooltip: '열 삭제',
                                visualDensity: VisualDensity.compact,
                              ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 테이블
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(Colors.cyan.withValues(alpha: 0.1)),
              border: TableBorder.all(color: AppColors.border, width: 1),
              columns: [
                const DataColumn(label: Text('#', style: TextStyle(fontWeight: FontWeight.bold))),
                ...List.generate(_tableData.isNotEmpty ? _tableData[0].length : 0, (colIndex) {
                  return DataColumn(
                    label: SizedBox(
                      width: 120,
                      child: _buildEditableCell(0, colIndex, isHeader: true),
                    ),
                  );
                }),
                const DataColumn(label: Text('')),
              ],
              rows: List.generate(_tableData.length > 1 ? _tableData.length - 1 : 0, (rowIndex) {
                final actualRow = rowIndex + 1;
                return DataRow(
                  cells: [
                    DataCell(Text('${rowIndex + 1}', style: const TextStyle(color: AppColors.textSecondary))),
                    ...List.generate(_tableData[0].length, (colIndex) {
                      return DataCell(_buildEditableCell(actualRow, colIndex));
                    }),
                    DataCell(
                      _tableData.length > 2
                          ? IconButton(
                              icon: const Icon(Icons.delete_outline, size: 18),
                              onPressed: () => _removeRow(actualRow),
                              color: Colors.red,
                            )
                          : const SizedBox(),
                    ),
                  ],
                );
              }),
            ),
          ),
          const SizedBox(height: 16),

          // 생성 버튼
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _generateMarkdown,
              icon: const FaIcon(FontAwesomeIcons.code, size: 16),
              label: const Text('Markdown 생성'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyan,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolButton(String tooltip, IconData icon, VoidCallback onPressed, {Color? color}) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: (color ?? Colors.cyan).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: FaIcon(icon, size: 14, color: color ?? Colors.cyan),
          ),
        ),
      ),
    );
  }

  Widget _buildAlignmentButton(int colIndex, String alignment, IconData icon) {
    final isSelected = _alignments[colIndex] == alignment;
    return IconButton(
      icon: Icon(icon, size: 16),
      onPressed: () => _setAlignment(colIndex, alignment),
      color: isSelected ? Colors.cyan : AppColors.textSecondary,
      style: IconButton.styleFrom(
        backgroundColor: isSelected ? Colors.cyan.withValues(alpha: 0.1) : Colors.transparent,
      ),
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildEditableCell(int row, int col, {bool isHeader = false}) {
    return TextField(
      controller: TextEditingController(text: _tableData[row][col]),
      onChanged: (value) => _updateCell(row, col, value),
      style: TextStyle(
        fontSize: 13,
        fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        border: InputBorder.none,
        hintText: isHeader ? '헤더' : '데이터',
        hintStyle: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.5)),
      ),
    );
  }

  Widget _buildOutputSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Markdown',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              if (_generatedMarkdown.isNotEmpty)
                TextButton.icon(
                  onPressed: _copyMarkdown,
                  icon: const FaIcon(FontAwesomeIcons.copy, size: 14),
                  label: const Text('복사'),
                  style: TextButton.styleFrom(foregroundColor: Colors.cyan),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 300),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(8),
            ),
            child: SelectableText(
              _generatedMarkdown.isEmpty
                  ? '| 헤더1 | 헤더2 | 헤더3 |\n|:------|:-----:|------:|\n| 데이터 | 데이터 | 데이터 |'
                  : _generatedMarkdown,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                color: _generatedMarkdown.isEmpty ? Colors.grey[600] : const Color(0xFFD4D4D4),
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 미리보기
          const Text(
            '미리보기',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: _buildPreviewTable(),
          ),
          if (_generatedMarkdown.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                _buildStatBadge('열', '${_tableData.isNotEmpty ? _tableData[0].length : 0}'),
                const SizedBox(width: 12),
                _buildStatBadge('행', '${_tableData.length}'),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPreviewTable() {
    if (_tableData.isEmpty || _tableData[0].isEmpty) {
      return const Text('테이블이 비어있습니다', style: TextStyle(color: AppColors.textSecondary));
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Table(
        border: TableBorder.all(color: AppColors.border),
        defaultColumnWidth: const IntrinsicColumnWidth(),
        children: List.generate(_tableData.length, (rowIndex) {
          final isHeader = rowIndex == 0;
          return TableRow(
            decoration: isHeader
                ? BoxDecoration(color: Colors.cyan.withValues(alpha: 0.1))
                : null,
            children: List.generate(_tableData[rowIndex].length, (colIndex) {
              final alignment = _alignments[colIndex];
              TextAlign textAlign;
              switch (alignment) {
                case 'center':
                  textAlign = TextAlign.center;
                  break;
                case 'right':
                  textAlign = TextAlign.right;
                  break;
                default:
                  textAlign = TextAlign.left;
              }
              return Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  _tableData[rowIndex][colIndex],
                  textAlign: textAlign,
                  style: TextStyle(
                    fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
                    fontSize: 12,
                    color: AppColors.textPrimary,
                  ),
                ),
              );
            }),
          );
        }),
      ),
    );
  }

  Widget _buildStatBadge(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.cyan.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          const SizedBox(width: 6),
          Text(value, style: const TextStyle(color: Colors.cyan, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
