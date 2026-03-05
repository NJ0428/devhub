import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';

class ErdTable {
  String name;
  List<ErdColumn> columns;
  Offset position;

  ErdTable({
    required this.name,
    required this.columns,
    this.position = Offset.zero,
  });
}

class ErdColumn {
  String name;
  String type;
  bool isPrimaryKey;
  bool isForeignKey;
  bool isNullable;
  bool isUnique;
  String? foreignKeyTable;
  String? foreignKeyColumn;

  ErdColumn({
    required this.name,
    required this.type,
    this.isPrimaryKey = false,
    this.isForeignKey = false,
    this.isNullable = true,
    this.isUnique = false,
    this.foreignKeyTable,
    this.foreignKeyColumn,
  });
}

class ErdRelation {
  String fromTable;
  String fromColumn;
  String toTable;
  String toColumn;
  String relationType; // '1:1', '1:N', 'N:N'

  ErdRelation({
    required this.fromTable,
    required this.fromColumn,
    required this.toTable,
    required this.toColumn,
    required this.relationType,
  });
}

class ErdGeneratorScreen extends StatefulWidget {
  const ErdGeneratorScreen({super.key});

  @override
  State<ErdGeneratorScreen> createState() => _ErdGeneratorScreenState();
}

class _ErdGeneratorScreenState extends State<ErdGeneratorScreen> {
  final List<ErdTable> _tables = [];
  final List<ErdRelation> _relations = [];
  String _generatedDdl = '';
  String _selectedDialect = 'MySQL';
  int? _selectedTableIndex;

  final List<String> _dialects = ['MySQL', 'PostgreSQL', 'SQL Server', 'Oracle', 'SQLite'];

  final List<String> _dataTypes = [
    'INT', 'BIGINT', 'SMALLINT', 'TINYINT',
    'VARCHAR(255)', 'VARCHAR(100)', 'VARCHAR(50)', 'CHAR(10)',
    'TEXT', 'LONGTEXT', 'MEDIUMTEXT',
    'DECIMAL(10,2)', 'FLOAT', 'DOUBLE',
    'DATE', 'DATETIME', 'TIMESTAMP', 'TIME',
    'BOOLEAN', 'BLOB', 'JSON', 'UUID',
  ];

  @override
  void initState() {
    super.initState();
    _loadSampleData();
  }

  void _loadSampleData() {
    _tables.addAll([
      ErdTable(
        name: 'users',
        columns: [
          ErdColumn(name: 'id', type: 'INT', isPrimaryKey: true, isNullable: false),
          ErdColumn(name: 'email', type: 'VARCHAR(255)', isUnique: true, isNullable: false),
          ErdColumn(name: 'name', type: 'VARCHAR(100)', isNullable: false),
          ErdColumn(name: 'created_at', type: 'TIMESTAMP', isNullable: false),
        ],
        position: const Offset(50, 50),
      ),
      ErdTable(
        name: 'orders',
        columns: [
          ErdColumn(name: 'id', type: 'INT', isPrimaryKey: true, isNullable: false),
          ErdColumn(name: 'user_id', type: 'INT', isForeignKey: true, foreignKeyTable: 'users', foreignKeyColumn: 'id', isNullable: false),
          ErdColumn(name: 'total_amount', type: 'DECIMAL(10,2)', isNullable: false),
          ErdColumn(name: 'status', type: 'VARCHAR(50)', isNullable: false),
          ErdColumn(name: 'created_at', type: 'TIMESTAMP', isNullable: false),
        ],
        position: const Offset(350, 50),
      ),
      ErdTable(
        name: 'products',
        columns: [
          ErdColumn(name: 'id', type: 'INT', isPrimaryKey: true, isNullable: false),
          ErdColumn(name: 'name', type: 'VARCHAR(255)', isNullable: false),
          ErdColumn(name: 'price', type: 'DECIMAL(10,2)', isNullable: false),
          ErdColumn(name: 'stock', type: 'INT', isNullable: false),
        ],
        position: const Offset(50, 300),
      ),
      ErdTable(
        name: 'order_items',
        columns: [
          ErdColumn(name: 'id', type: 'INT', isPrimaryKey: true, isNullable: false),
          ErdColumn(name: 'order_id', type: 'INT', isForeignKey: true, foreignKeyTable: 'orders', foreignKeyColumn: 'id', isNullable: false),
          ErdColumn(name: 'product_id', type: 'INT', isForeignKey: true, foreignKeyTable: 'products', foreignKeyColumn: 'id', isNullable: false),
          ErdColumn(name: 'quantity', type: 'INT', isNullable: false),
          ErdColumn(name: 'price', type: 'DECIMAL(10,2)', isNullable: false),
        ],
        position: const Offset(350, 300),
      ),
    ]);

    _relations.addAll([
      ErdRelation(fromTable: 'orders', fromColumn: 'user_id', toTable: 'users', toColumn: 'id', relationType: '1:N'),
      ErdRelation(fromTable: 'order_items', fromColumn: 'order_id', toTable: 'orders', toColumn: 'id', relationType: '1:N'),
      ErdRelation(fromTable: 'order_items', fromColumn: 'product_id', toTable: 'products', toColumn: 'id', relationType: '1:N'),
    ]);
  }

  void _addTable() {
    showDialog(
      context: context,
      builder: (context) => _TableDialog(
        dataTypes: _dataTypes,
        existingTables: _tables.map((t) => t.name).toList(),
        onSave: (table) {
          setState(() {
            table.position = Offset(100.0 + (_tables.length * 50), 100.0 + (_tables.length * 30));
            _tables.add(table);
          });
        },
      ),
    );
  }

  void _editTable(int index) {
    showDialog(
      context: context,
      builder: (context) => _TableDialog(
        table: _tables[index],
        dataTypes: _dataTypes,
        existingTables: _tables.where((t) => t != _tables[index]).map((t) => t.name).toList(),
        onSave: (table) {
          setState(() {
            _tables[index] = table;
          });
        },
      ),
    );
  }

  void _deleteTable(int index) {
    final tableName = _tables[index].name;
    setState(() {
      _relations.removeWhere((r) => r.fromTable == tableName || r.toTable == tableName);
      _tables.removeAt(index);
      _selectedTableIndex = null;
    });
  }

  void _addRelation() {
    if (_tables.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('관계를 추가하려면 최소 2개의 테이블이 필요합니다')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => _RelationDialog(
        tables: _tables,
        onSave: (relation) {
          setState(() {
            _relations.add(relation);
          });
        },
      ),
    );
  }

  void _generateDdl() {
    StringBuffer ddl = StringBuffer();

    for (var table in _tables) {
      ddl.writeln(_generateCreateTable(table));
      ddl.writeln();
    }

    // Add foreign key constraints
    for (var table in _tables) {
      for (var column in table.columns.where((c) => c.isForeignKey)) {
        ddl.writeln(_generateForeignKey(table.name, column));
      }
    }

    setState(() {
      _generatedDdl = ddl.toString().trim();
    });
  }

  String _generateCreateTable(ErdTable table) {
    StringBuffer sb = StringBuffer();
    sb.writeln('CREATE TABLE ${table.name} (');

    List<String> columnDefs = [];
    List<String> primaryKeys = [];

    for (var column in table.columns) {
      String colDef = '  ${column.name} ${_convertType(column.type)}';

      if (!column.isNullable) {
        colDef += ' NOT NULL';
      }

      if (column.isUnique && !column.isPrimaryKey) {
        colDef += ' UNIQUE';
      }

      if (column.isPrimaryKey) {
        if (_selectedDialect == 'MySQL') {
          colDef += ' AUTO_INCREMENT';
        } else if (_selectedDialect == 'PostgreSQL') {
          colDef = '  ${column.name} SERIAL';
          if (!column.isNullable) colDef += ' NOT NULL';
        } else if (_selectedDialect == 'SQL Server') {
          colDef += ' IDENTITY(1,1)';
        }
        primaryKeys.add(column.name);
      }

      columnDefs.add(colDef);
    }

    if (primaryKeys.isNotEmpty) {
      columnDefs.add('  PRIMARY KEY (${primaryKeys.join(', ')})');
    }

    sb.writeln(columnDefs.join(',\n'));
    sb.write(');');

    return sb.toString();
  }

  String _convertType(String type) {
    if (_selectedDialect == 'PostgreSQL') {
      if (type == 'DATETIME') return 'TIMESTAMP';
      if (type == 'TINYINT') return 'SMALLINT';
      if (type.startsWith('VARCHAR')) return type;
      if (type == 'LONGTEXT' || type == 'MEDIUMTEXT') return 'TEXT';
    } else if (_selectedDialect == 'SQL Server') {
      if (type == 'DATETIME') return 'DATETIME2';
      if (type == 'BOOLEAN') return 'BIT';
      if (type == 'TEXT') return 'NVARCHAR(MAX)';
    } else if (_selectedDialect == 'Oracle') {
      if (type.startsWith('VARCHAR')) return type.replaceAll('VARCHAR', 'VARCHAR2');
      if (type == 'INT') return 'NUMBER(10)';
      if (type == 'BIGINT') return 'NUMBER(19)';
      if (type == 'BOOLEAN') return 'NUMBER(1)';
      if (type == 'TEXT') return 'CLOB';
    }
    return type;
  }

  String _generateForeignKey(String tableName, ErdColumn column) {
    return 'ALTER TABLE $tableName ADD CONSTRAINT fk_${tableName}_${column.name} '
           'FOREIGN KEY (${column.name}) REFERENCES ${column.foreignKeyTable}(${column.foreignKeyColumn});';
  }

  void _copyDdl() {
    if (_generatedDdl.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: _generatedDdl));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('DDL이 클립보드에 복사되었습니다')),
      );
    }
  }

  void _clearAll() {
    setState(() {
      _tables.clear();
      _relations.clear();
      _generatedDdl = '';
      _selectedTableIndex = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1024;

    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          // 헤더
          Container(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.teal.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const FaIcon(
                    FontAwesomeIcons.diagramProject,
                    color: Colors.teal,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ERD 생성기',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '테이블과 관계를 정의하고 DDL을 생성합니다',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                // 액션 버튼들
                Row(
                  children: [
                    _buildActionButton('테이블 추가', FontAwesomeIcons.plus, Colors.teal, _addTable),
                    const SizedBox(width: 8),
                    _buildActionButton('관계 추가', FontAwesomeIcons.link, Colors.blue, _addRelation),
                    const SizedBox(width: 8),
                    _buildActionButton('DDL 생성', FontAwesomeIcons.code, Colors.purple, _generateDdl),
                    const SizedBox(width: 8),
                    _buildActionButton('초기화', FontAwesomeIcons.trash, Colors.grey, _clearAll),
                  ],
                ),
              ],
            ),
          ),

          // 메인 콘텐츠
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: isDesktop
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ERD 캔버스
                        Expanded(flex: 3, child: _buildErdCanvas()),
                        const SizedBox(width: 24),
                        // 사이드 패널
                        SizedBox(width: 350, child: _buildSidePanel()),
                      ],
                    )
                  : SingleChildScrollView(
                      child: Column(
                        children: [
                          SizedBox(height: 400, child: _buildErdCanvas()),
                          const SizedBox(height: 24),
                          _buildSidePanel(),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return Material(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FaIcon(icon, size: 14, color: color),
              const SizedBox(width: 8),
              Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErdCanvas() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            // 그리드 배경
            CustomPaint(
              size: Size.infinite,
              painter: _GridPainter(),
            ),
            // 관계선
            CustomPaint(
              size: Size.infinite,
              painter: _RelationPainter(_tables, _relations),
            ),
            // 테이블들
            ..._tables.asMap().entries.map((entry) {
              final index = entry.key;
              final table = entry.value;
              return Positioned(
                left: table.position.dx,
                top: table.position.dy,
                child: GestureDetector(
                  onPanUpdate: (details) {
                    setState(() {
                      table.position += details.delta;
                    });
                  },
                  onTap: () {
                    setState(() {
                      _selectedTableIndex = index;
                    });
                  },
                  child: _buildTableWidget(table, index == _selectedTableIndex),
                ),
              );
            }),
            // 비어있을 때 안내
            if (_tables.isEmpty)
              const Center(
                child: Text(
                  '테이블을 추가하여 ERD를 구성하세요',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableWidget(ErdTable table, bool isSelected) {
    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected ? Colors.teal : AppColors.border,
          width: isSelected ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 테이블 헤더
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.teal.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(7)),
            ),
            child: Row(
              children: [
                const FaIcon(FontAwesomeIcons.table, size: 12, color: Colors.teal),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    table.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // 컬럼 목록
          ...table.columns.map((col) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.5)),
              ),
            ),
            child: Row(
              children: [
                if (col.isPrimaryKey)
                  const Padding(
                    padding: EdgeInsets.only(right: 6),
                    child: FaIcon(FontAwesomeIcons.key, size: 10, color: Colors.amber),
                  ),
                if (col.isForeignKey)
                  const Padding(
                    padding: EdgeInsets.only(right: 6),
                    child: FaIcon(FontAwesomeIcons.link, size: 10, color: Colors.blue),
                  ),
                Expanded(
                  child: Text(
                    col.name,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textPrimary,
                      fontWeight: col.isPrimaryKey ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
                Text(
                  col.type,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildSidePanel() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 선택된 테이블 정보
          if (_selectedTableIndex != null) ...[
            _buildSelectedTableInfo(),
            const SizedBox(height: 16),
          ],
          // 테이블 목록
          _buildTableList(),
          const SizedBox(height: 16),
          // 관계 목록
          _buildRelationList(),
          const SizedBox(height: 16),
          // DDL 출력
          _buildDdlOutput(),
        ],
      ),
    );
  }

  Widget _buildSelectedTableInfo() {
    final table = _tables[_selectedTableIndex!];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.teal.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                table.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const FaIcon(FontAwesomeIcons.pen, size: 14),
                    onPressed: () => _editTable(_selectedTableIndex!),
                    color: Colors.blue,
                    tooltip: '수정',
                  ),
                  IconButton(
                    icon: const FaIcon(FontAwesomeIcons.trash, size: 14),
                    onPressed: () => _deleteTable(_selectedTableIndex!),
                    color: Colors.red,
                    tooltip: '삭제',
                  ),
                ],
              ),
            ],
          ),
          const Divider(),
          Text('컬럼 ${table.columns.length}개', style: const TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildTableList() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '테이블 목록',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          if (_tables.isEmpty)
            const Text('테이블이 없습니다', style: TextStyle(color: AppColors.textSecondary))
          else
            ...List.generate(_tables.length, (index) {
              final table = _tables[index];
              return ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const FaIcon(FontAwesomeIcons.table, size: 14, color: Colors.teal),
                title: Text(table.name),
                subtitle: Text('${table.columns.length} columns'),
                selected: _selectedTableIndex == index,
                onTap: () => setState(() => _selectedTableIndex = index),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildRelationList() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '관계 목록',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          if (_relations.isEmpty)
            const Text('관계가 없습니다', style: TextStyle(color: AppColors.textSecondary))
          else
            ...List.generate(_relations.length, (index) {
              final rel = _relations[index];
              return ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const FaIcon(FontAwesomeIcons.link, size: 14, color: Colors.blue),
                title: Text('${rel.fromTable} → ${rel.toTable}'),
                subtitle: Text('${rel.fromColumn} → ${rel.toColumn} (${rel.relationType})'),
                trailing: IconButton(
                  icon: const FaIcon(FontAwesomeIcons.xmark, size: 12),
                  onPressed: () {
                    setState(() => _relations.removeAt(index));
                  },
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildDdlOutput() {
    return Container(
      padding: const EdgeInsets.all(16),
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
                'DDL 출력',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Row(
                children: [
                  // 방언 선택
                  DropdownButton<String>(
                    value: _selectedDialect,
                    underline: const SizedBox(),
                    items: _dialects.map((d) => DropdownMenuItem(value: d, child: Text(d, style: const TextStyle(fontSize: 12)))).toList(),
                    onChanged: (v) => setState(() => _selectedDialect = v!),
                  ),
                  if (_generatedDdl.isNotEmpty)
                    IconButton(
                      icon: const FaIcon(FontAwesomeIcons.copy, size: 14),
                      onPressed: _copyDdl,
                      color: Colors.teal,
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxHeight: 300),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(8),
            ),
            child: SingleChildScrollView(
              child: SelectableText(
                _generatedDdl.isEmpty ? '-- DDL 생성 버튼을 클릭하세요' : _generatedDdl,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: _generatedDdl.isEmpty ? Colors.grey : const Color(0xFFD4D4D4),
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 그리드 페인터
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.1)
      ..strokeWidth = 1;

    const gridSize = 20.0;

    for (double x = 0; x < size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// 관계선 페인터
class _RelationPainter extends CustomPainter {
  final List<ErdTable> tables;
  final List<ErdRelation> relations;

  _RelationPainter(this.tables, this.relations);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue.withValues(alpha: 0.6)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (var relation in relations) {
      final fromTable = tables.firstWhere((t) => t.name == relation.fromTable, orElse: () => tables.first);
      final toTable = tables.firstWhere((t) => t.name == relation.toTable, orElse: () => tables.first);

      final fromPos = Offset(fromTable.position.dx + 110, fromTable.position.dy + 40);
      final toPos = Offset(toTable.position.dx + 110, toTable.position.dy + 40);

      final path = Path();
      path.moveTo(fromPos.dx, fromPos.dy);

      // 곡선 연결
      final midX = (fromPos.dx + toPos.dx) / 2;
      path.cubicTo(midX, fromPos.dy, midX, toPos.dy, toPos.dx, toPos.dy);

      canvas.drawPath(path, paint);

      // 화살표 머리
      final arrowPaint = Paint()
        ..color = Colors.blue.withValues(alpha: 0.6)
        ..style = PaintingStyle.fill;

      final arrowPath = Path();
      arrowPath.moveTo(toPos.dx - 8, toPos.dy - 6);
      arrowPath.lineTo(toPos.dx, toPos.dy);
      arrowPath.lineTo(toPos.dx - 8, toPos.dy + 6);
      arrowPath.close();
      canvas.drawPath(arrowPath, arrowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// 테이블 추가/편집 다이얼로그
class _TableDialog extends StatefulWidget {
  final ErdTable? table;
  final List<String> dataTypes;
  final List<String> existingTables;
  final Function(ErdTable) onSave;

  const _TableDialog({
    this.table,
    required this.dataTypes,
    required this.existingTables,
    required this.onSave,
  });

  @override
  State<_TableDialog> createState() => _TableDialogState();
}

class _TableDialogState extends State<_TableDialog> {
  late TextEditingController _nameController;
  late List<ErdColumn> _columns;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.table?.name ?? '');
    _columns = widget.table?.columns.map((c) => ErdColumn(
      name: c.name,
      type: c.type,
      isPrimaryKey: c.isPrimaryKey,
      isForeignKey: c.isForeignKey,
      isNullable: c.isNullable,
      isUnique: c.isUnique,
      foreignKeyTable: c.foreignKeyTable,
      foreignKeyColumn: c.foreignKeyColumn,
    )).toList() ?? [
      ErdColumn(name: 'id', type: 'INT', isPrimaryKey: true, isNullable: false),
    ];
  }

  void _addColumn() {
    setState(() {
      _columns.add(ErdColumn(name: 'new_column', type: 'VARCHAR(255)'));
    });
  }

  void _removeColumn(int index) {
    setState(() {
      _columns.removeAt(index);
    });
  }

  void _save() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('테이블 이름을 입력하세요')),
      );
      return;
    }

    if (_columns.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('최소 하나의 컬럼이 필요합니다')),
      );
      return;
    }

    widget.onSave(ErdTable(
      name: _nameController.text.trim(),
      columns: _columns,
      position: widget.table?.position ?? Offset.zero,
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 600,
        constraints: const BoxConstraints(maxHeight: 600),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.table == null ? '테이블 추가' : '테이블 수정',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: '테이블 이름',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('컬럼', style: TextStyle(fontWeight: FontWeight.bold)),
                TextButton.icon(
                  onPressed: _addColumn,
                  icon: const Icon(Icons.add),
                  label: const Text('컬럼 추가'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: List.generate(_columns.length, (index) {
                    final col = _columns[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: TextField(
                                decoration: const InputDecoration(
                                  labelText: '컬럼명',
                                  isDense: true,
                                ),
                                controller: TextEditingController(text: col.name),
                                onChanged: (v) => col.name = v,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: DropdownButtonFormField<String>(
                                value: widget.dataTypes.contains(col.type) ? col.type : widget.dataTypes.first,
                                decoration: const InputDecoration(
                                  labelText: '타입',
                                  isDense: true,
                                ),
                                items: widget.dataTypes.map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 12)))).toList(),
                                onChanged: (v) => setState(() => col.type = v!),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              children: [
                                Row(
                                  children: [
                                    Checkbox(
                                      value: col.isPrimaryKey,
                                      onChanged: (v) => setState(() => col.isPrimaryKey = v!),
                                    ),
                                    const Text('PK', style: TextStyle(fontSize: 12)),
                                  ],
                                ),
                                Row(
                                  children: [
                                    Checkbox(
                                      value: col.isNullable,
                                      onChanged: (v) => setState(() => col.isNullable = v!),
                                    ),
                                    const Text('Null', style: TextStyle(fontSize: 12)),
                                  ],
                                ),
                              ],
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, size: 20),
                              onPressed: () => _removeColumn(index),
                              color: Colors.red,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('취소'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                  child: const Text('저장', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// 관계 추가 다이얼로그
class _RelationDialog extends StatefulWidget {
  final List<ErdTable> tables;
  final Function(ErdRelation) onSave;

  const _RelationDialog({required this.tables, required this.onSave});

  @override
  State<_RelationDialog> createState() => _RelationDialogState();
}

class _RelationDialogState extends State<_RelationDialog> {
  late String _fromTable;
  late String _fromColumn;
  late String _toTable;
  late String _toColumn;
  String _relationType = '1:N';

  @override
  void initState() {
    super.initState();
    _fromTable = widget.tables.first.name;
    _fromColumn = widget.tables.first.columns.first.name;
    _toTable = widget.tables.length > 1 ? widget.tables[1].name : widget.tables.first.name;
    _toColumn = widget.tables.length > 1 ? widget.tables[1].columns.first.name : widget.tables.first.columns.first.name;
  }

  List<String> _getColumns(String tableName) {
    return widget.tables.firstWhere((t) => t.name == tableName).columns.map((c) => c.name).toList();
  }

  void _save() {
    widget.onSave(ErdRelation(
      fromTable: _fromTable,
      fromColumn: _fromColumn,
      toTable: _toTable,
      toColumn: _toColumn,
      relationType: _relationType,
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('관계 추가', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            // From
            const Text('From', style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _fromTable,
                    decoration: const InputDecoration(labelText: '테이블', border: OutlineInputBorder()),
                    items: widget.tables.map((t) => DropdownMenuItem(value: t.name, child: Text(t.name))).toList(),
                    onChanged: (v) => setState(() {
                      _fromTable = v!;
                      _fromColumn = _getColumns(v).first;
                    }),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _fromColumn,
                    decoration: const InputDecoration(labelText: '컬럼', border: OutlineInputBorder()),
                    items: _getColumns(_fromTable).map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (v) => setState(() => _fromColumn = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // To
            const Text('To', style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _toTable,
                    decoration: const InputDecoration(labelText: '테이블', border: OutlineInputBorder()),
                    items: widget.tables.map((t) => DropdownMenuItem(value: t.name, child: Text(t.name))).toList(),
                    onChanged: (v) => setState(() {
                      _toTable = v!;
                      _toColumn = _getColumns(v).first;
                    }),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _toColumn,
                    decoration: const InputDecoration(labelText: '컬럼', border: OutlineInputBorder()),
                    items: _getColumns(_toTable).map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (v) => setState(() => _toColumn = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // 관계 유형
            DropdownButtonFormField<String>(
              value: _relationType,
              decoration: const InputDecoration(labelText: '관계 유형', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: '1:1', child: Text('1:1 (One to One)')),
                DropdownMenuItem(value: '1:N', child: Text('1:N (One to Many)')),
                DropdownMenuItem(value: 'N:N', child: Text('N:N (Many to Many)')),
              ],
              onChanged: (v) => setState(() => _relationType = v!),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('취소')),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                  child: const Text('추가', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
