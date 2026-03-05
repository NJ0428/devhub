import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';

class SqlFormatterScreen extends StatefulWidget {
  const SqlFormatterScreen({super.key});

  @override
  State<SqlFormatterScreen> createState() => _SqlFormatterScreenState();
}

class _SqlFormatterScreenState extends State<SqlFormatterScreen> {
  final _inputController = TextEditingController();
  String _formattedSql = '';

  // 포맷팅 옵션
  bool _uppercaseKeywords = true;
  bool _lowercaseKeywords = false;
  int _indentSize = 2;
  bool _addNewLineAfterKeywords = true;
  bool _addNewLineAfterComma = false;
  String _selectedDialect = 'Standard';

  final List<String> _dialects = [
    'Standard',
    'MySQL',
    'PostgreSQL',
    'SQL Server',
    'Oracle',
    'SQLite',
  ];

  // SQL 키워드 목록
  final List<String> _keywords = [
    'SELECT', 'FROM', 'WHERE', 'AND', 'OR', 'NOT', 'IN', 'LIKE', 'BETWEEN',
    'JOIN', 'INNER JOIN', 'LEFT JOIN', 'RIGHT JOIN', 'FULL JOIN', 'OUTER JOIN',
    'LEFT OUTER JOIN', 'RIGHT OUTER JOIN', 'FULL OUTER JOIN', 'CROSS JOIN',
    'ON', 'AS', 'DISTINCT', 'ALL', 'TOP', 'LIMIT', 'OFFSET', 'FETCH',
    'ORDER BY', 'GROUP BY', 'HAVING', 'UNION', 'UNION ALL', 'INTERSECT', 'EXCEPT',
    'INSERT INTO', 'INSERT', 'INTO', 'VALUES', 'UPDATE', 'SET', 'DELETE',
    'CREATE TABLE', 'CREATE', 'TABLE', 'ALTER TABLE', 'ALTER', 'DROP TABLE', 'DROP',
    'INDEX', 'VIEW', 'DATABASE', 'SCHEMA', 'PROCEDURE', 'FUNCTION', 'TRIGGER',
    'PRIMARY KEY', 'FOREIGN KEY', 'REFERENCES', 'CONSTRAINT', 'UNIQUE', 'CHECK',
    'DEFAULT', 'NULL', 'NOT NULL', 'AUTO_INCREMENT', 'IDENTITY',
    'CASE', 'WHEN', 'THEN', 'ELSE', 'END',
    'EXISTS', 'ANY', 'SOME', 'IS', 'IS NULL', 'IS NOT NULL',
    'ASC', 'DESC', 'NULLS FIRST', 'NULLS LAST',
    'COUNT', 'SUM', 'AVG', 'MIN', 'MAX', 'COALESCE', 'IFNULL', 'NVL',
    'CAST', 'CONVERT', 'SUBSTRING', 'CONCAT', 'TRIM', 'UPPER', 'LOWER',
    'WITH', 'RECURSIVE', 'OVER', 'PARTITION BY', 'ROW_NUMBER', 'RANK', 'DENSE_RANK',
    'BEGIN', 'COMMIT', 'ROLLBACK', 'TRANSACTION', 'SAVEPOINT',
    'GRANT', 'REVOKE', 'EXECUTE', 'TRUNCATE',
  ];

  // 주요 절 키워드 (줄바꿈 대상)
  final List<String> _clauseKeywords = [
    'SELECT', 'FROM', 'WHERE', 'AND', 'OR', 'JOIN', 'INNER JOIN', 'LEFT JOIN',
    'RIGHT JOIN', 'FULL JOIN', 'OUTER JOIN', 'LEFT OUTER JOIN', 'RIGHT OUTER JOIN',
    'CROSS JOIN', 'ON', 'ORDER BY', 'GROUP BY', 'HAVING', 'UNION', 'UNION ALL',
    'INSERT INTO', 'VALUES', 'UPDATE', 'SET', 'DELETE', 'LIMIT', 'OFFSET',
    'CASE', 'WHEN', 'THEN', 'ELSE', 'END',
  ];

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _formatSql() {
    if (_inputController.text.trim().isEmpty) {
      setState(() {
        _formattedSql = '';
      });
      return;
    }

    String sql = _inputController.text.trim();

    // 여러 공백을 하나로
    sql = sql.replaceAll(RegExp(r'\s+'), ' ');

    // 키워드 대소문자 변환
    if (_uppercaseKeywords) {
      sql = _convertKeywordsCase(sql, true);
    } else if (_lowercaseKeywords) {
      sql = _convertKeywordsCase(sql, false);
    }

    // 줄바꿈 추가
    if (_addNewLineAfterKeywords) {
      sql = _addNewLines(sql);
    }

    // 콤마 뒤 줄바꿈
    if (_addNewLineAfterComma) {
      sql = _addNewLinesAfterComma(sql);
    }

    // 들여쓰기 적용
    sql = _applyIndentation(sql);

    setState(() {
      _formattedSql = sql;
    });
  }

  String _convertKeywordsCase(String sql, bool toUpper) {
    String result = sql;

    // 긴 키워드부터 처리 (ORDER BY 등이 ORDER보다 먼저 처리되도록)
    List<String> sortedKeywords = List.from(_keywords);
    sortedKeywords.sort((a, b) => b.length.compareTo(a.length));

    for (String keyword in sortedKeywords) {
      final regex = RegExp('\\b${RegExp.escape(keyword)}\\b', caseSensitive: false);
      result = result.replaceAllMapped(regex, (match) {
        return toUpper ? keyword.toUpperCase() : keyword.toLowerCase();
      });
    }

    return result;
  }

  String _addNewLines(String sql) {
    String result = sql;

    // 긴 키워드부터 처리
    List<String> sortedClauses = List.from(_clauseKeywords);
    sortedClauses.sort((a, b) => b.length.compareTo(a.length));

    for (String keyword in sortedClauses) {
      final keywordPattern = _uppercaseKeywords ? keyword.toUpperCase() :
                             _lowercaseKeywords ? keyword.toLowerCase() : keyword;
      final regex = RegExp('\\s+${RegExp.escape(keywordPattern)}\\b', caseSensitive: false);
      result = result.replaceAllMapped(regex, (match) {
        return '\n$keywordPattern';
      });
    }

    return result;
  }

  String _addNewLinesAfterComma(String sql) {
    // 괄호 안의 콤마는 제외하고 처리
    StringBuffer result = StringBuffer();
    int parenDepth = 0;

    for (int i = 0; i < sql.length; i++) {
      String char = sql[i];

      if (char == '(') {
        parenDepth++;
        result.write(char);
      } else if (char == ')') {
        parenDepth--;
        result.write(char);
      } else if (char == ',' && parenDepth == 0) {
        result.write(',\n');
        // 다음 공백 스킵
        while (i + 1 < sql.length && sql[i + 1] == ' ') {
          i++;
        }
      } else {
        result.write(char);
      }
    }

    return result.toString();
  }

  String _applyIndentation(String sql) {
    List<String> lines = sql.split('\n');
    StringBuffer result = StringBuffer();
    int indentLevel = 0;
    String indent = ' ' * _indentSize;

    // 들여쓰기 증가 키워드
    final increaseIndentKeywords = ['SELECT', 'FROM', 'WHERE', 'SET', 'VALUES'];
    // 들여쓰기 감소 키워드
    final decreaseIndentKeywords = ['FROM', 'WHERE', 'ORDER BY', 'GROUP BY', 'HAVING', 'LIMIT'];

    for (int i = 0; i < lines.length; i++) {
      String line = lines[i].trim();
      if (line.isEmpty) continue;

      String upperLine = line.toUpperCase();

      // 현재 줄이 감소 키워드로 시작하면 먼저 감소
      bool shouldDecrease = false;
      for (String keyword in decreaseIndentKeywords) {
        if (upperLine.startsWith(keyword) && indentLevel > 0) {
          shouldDecrease = true;
          break;
        }
      }

      if (shouldDecrease && indentLevel > 0) {
        indentLevel--;
      }

      // 들여쓰기 적용
      if (indentLevel > 0 && !_startsWithMainClause(upperLine)) {
        result.writeln('${indent * indentLevel}$line');
      } else {
        result.writeln(line);
      }

      // 다음 줄 들여쓰기 증가 여부 확인
      for (String keyword in increaseIndentKeywords) {
        if (upperLine.startsWith(keyword)) {
          indentLevel = 1;
          break;
        }
      }
    }

    return result.toString().trimRight();
  }

  bool _startsWithMainClause(String line) {
    final mainClauses = ['SELECT', 'FROM', 'WHERE', 'ORDER BY', 'GROUP BY',
                         'HAVING', 'UNION', 'INSERT', 'UPDATE', 'DELETE',
                         'CREATE', 'ALTER', 'DROP', 'LIMIT', 'OFFSET'];
    for (String clause in mainClauses) {
      if (line.startsWith(clause)) return true;
    }
    return false;
  }

  void _copyToClipboard() {
    if (_formattedSql.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: _formattedSql));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('클립보드에 복사되었습니다')),
      );
    }
  }

  void _clearAll() {
    setState(() {
      _inputController.clear();
      _formattedSql = '';
    });
  }

  void _loadSampleSql() {
    const sample = '''SELECT u.id, u.name, u.email, o.order_id, o.total_amount, p.product_name FROM users u INNER JOIN orders o ON u.id = o.user_id LEFT JOIN order_items oi ON o.order_id = oi.order_id LEFT JOIN products p ON oi.product_id = p.id WHERE u.status = 'active' AND o.created_at >= '2024-01-01' AND o.total_amount > 100 GROUP BY u.id, u.name, u.email, o.order_id, o.total_amount, p.product_name HAVING COUNT(oi.id) > 2 ORDER BY o.total_amount DESC LIMIT 50''';

    setState(() {
      _inputController.text = sample;
    });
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
                    color: Colors.indigo.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const FaIcon(
                    FontAwesomeIcons.database,
                    color: Colors.indigo,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SQL 포맷터',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'SQL 쿼리를 읽기 쉽게 포맷팅합니다',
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

            // 옵션 패널
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '포맷팅 옵션',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 24,
                    runSpacing: 16,
                    children: [
                      // 키워드 대문자
                      _buildCheckbox(
                        '키워드 대문자',
                        _uppercaseKeywords,
                        (value) {
                          setState(() {
                            _uppercaseKeywords = value ?? false;
                            if (_uppercaseKeywords) _lowercaseKeywords = false;
                          });
                        },
                      ),
                      // 키워드 소문자
                      _buildCheckbox(
                        '키워드 소문자',
                        _lowercaseKeywords,
                        (value) {
                          setState(() {
                            _lowercaseKeywords = value ?? false;
                            if (_lowercaseKeywords) _uppercaseKeywords = false;
                          });
                        },
                      ),
                      // 절 뒤 줄바꿈
                      _buildCheckbox(
                        '키워드 앞 줄바꿈',
                        _addNewLineAfterKeywords,
                        (value) {
                          setState(() {
                            _addNewLineAfterKeywords = value ?? false;
                          });
                        },
                      ),
                      // 콤마 뒤 줄바꿈
                      _buildCheckbox(
                        '콤마 뒤 줄바꿈',
                        _addNewLineAfterComma,
                        (value) {
                          setState(() {
                            _addNewLineAfterComma = value ?? false;
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      // 들여쓰기 크기
                      const Text(
                        '들여쓰기:',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 80,
                        child: DropdownButtonFormField<int>(
                          value: _indentSize,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            filled: true,
                            fillColor: AppColors.background,
                          ),
                          items: [2, 4].map((size) {
                            return DropdownMenuItem(
                              value: size,
                              child: Text('$size'),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _indentSize = value ?? 2;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 24),
                      // SQL 방언
                      const Text(
                        'SQL 방언:',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 140,
                        child: DropdownButtonFormField<String>(
                          value: _selectedDialect,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            filled: true,
                            fillColor: AppColors.background,
                          ),
                          items: _dialects.map((dialect) {
                            return DropdownMenuItem(
                              value: dialect,
                              child: Text(dialect),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedDialect = value ?? 'Standard';
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 메인 콘텐츠
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildInputSection()),
                  const SizedBox(width: 24),
                  Expanded(child: _buildOutputSection()),
                ],
              )
            else
              Column(
                children: [
                  _buildInputSection(),
                  const SizedBox(height: 24),
                  _buildOutputSection(),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckbox(String label, bool value, ValueChanged<bool?> onChanged) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Checkbox(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.indigo,
        ),
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildInputSection() {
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
                'SQL 입력',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: _loadSampleSql,
                    icon: const FaIcon(FontAwesomeIcons.flask, size: 14),
                    label: const Text('샘플'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.indigo,
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: _clearAll,
                    icon: const FaIcon(FontAwesomeIcons.trash, size: 14),
                    label: const Text('초기화'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.grey,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _inputController,
            maxLines: 15,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'SQL 쿼리를 입력하세요...\n\n예: SELECT * FROM users WHERE status = \'active\'',
              hintStyle: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.5)),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _formatSql,
              icon: const FaIcon(FontAwesomeIcons.wandMagicSparkles, size: 16),
              label: const Text('포맷팅'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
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
                '포맷팅 결과',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              if (_formattedSql.isNotEmpty)
                TextButton.icon(
                  onPressed: _copyToClipboard,
                  icon: const FaIcon(FontAwesomeIcons.copy, size: 14),
                  label: const Text('복사'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.indigo,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 350),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(8),
            ),
            child: _formattedSql.isEmpty
                ? Text(
                    '포맷팅된 SQL이 여기에 표시됩니다',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  )
                : SelectableText(
                    _formattedSql,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 14,
                      color: Color(0xFFD4D4D4),
                      height: 1.5,
                    ),
                  ),
          ),
          if (_formattedSql.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                _buildStatBadge('줄 수', '${_formattedSql.split('\n').length}'),
                const SizedBox(width: 12),
                _buildStatBadge('문자 수', '${_formattedSql.length}'),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatBadge(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.indigo.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.indigo,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
