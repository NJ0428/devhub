import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../database/database_helper.dart';

class VariableRecommenderScreen extends StatefulWidget {
  const VariableRecommenderScreen({super.key});

  @override
  State<VariableRecommenderScreen> createState() =>
      _VariableRecommenderScreenState();
}

class _VariableRecommenderScreenState extends State<VariableRecommenderScreen> {
  final TextEditingController _inputController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();

  String _selectedConvention = 'camelCase';
  String _selectedType = '일반';
  List<_VariableResult> _results = [];

  final Map<String, String> _conventions = {
    'camelCase': 'camelCase (자바, 다트, JS)',
    'PascalCase': 'PascalCase (클래스, 타입)',
    'snake_case': 'snake_case (파이썬, 루비)',
    'SCREAMING_SNAKE': 'SCREAMING_SNAKE (상수)',
    'kebab-case': 'kebab-case (CSS, URL)',
  };

  final Map<String, String> _types = {
    '일반': '일반 변수',
    'boolean': '불리언 (참/거짓)',
    'list': '리스트/배열',
    'map': '맵/딕셔너리',
    'count': '숫자/카운트',
    'callback': '콜백/함수',
  };

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _recommend() {
    final input = _inputController.text.trim();
    if (input.isEmpty) {
      setState(() => _results = []);
      return;
    }

    final words = _parseWords(input);
    if (words.isEmpty) {
      setState(() => _results = []);
      return;
    }

    final results = <_VariableResult>[];

    // 기본 추천
    results.add(_VariableResult(
      name: _applyConvention(words, _selectedConvention),
      convention: _selectedConvention,
      description: '기본 추천',
    ));

    // 타입별 접두사/접미사 추천
    switch (_selectedType) {
      case 'boolean':
        for (final prefix in ['is', 'has', 'can', 'should']) {
          results.add(_VariableResult(
            name: _applyConvention([prefix, ...words], _selectedConvention),
            convention: _selectedConvention,
            description: '$prefix 접두사',
          ));
        }
        break;
      case 'list':
        results.add(_VariableResult(
          name: _applyConvention([...words, 'list'], _selectedConvention),
          convention: _selectedConvention,
          description: 'List 접미사',
        ));
        results.add(_VariableResult(
          name: _applyConvention([...words, 'items'], _selectedConvention),
          convention: _selectedConvention,
          description: 'Items 접미사',
        ));
        results.add(_VariableResult(
          name: _applyConvention([...words, 'array'], _selectedConvention),
          convention: _selectedConvention,
          description: 'Array 접미사',
        ));
        break;
      case 'map':
        results.add(_VariableResult(
          name: _applyConvention([...words, 'map'], _selectedConvention),
          convention: _selectedConvention,
          description: 'Map 접미사',
        ));
        results.add(_VariableResult(
          name: _applyConvention([...words, 'dict'], _selectedConvention),
          convention: _selectedConvention,
          description: 'Dict 접미사',
        ));
        results.add(_VariableResult(
          name: _applyConvention([...words, 'lookup'], _selectedConvention),
          convention: _selectedConvention,
          description: 'Lookup 접미사',
        ));
        break;
      case 'count':
        results.add(_VariableResult(
          name: _applyConvention([...words, 'count'], _selectedConvention),
          convention: _selectedConvention,
          description: 'Count 접미사',
        ));
        results.add(_VariableResult(
          name: _applyConvention(['num', ...words], _selectedConvention),
          convention: _selectedConvention,
          description: 'Num 접두사',
        ));
        results.add(_VariableResult(
          name: _applyConvention(['total', ...words], _selectedConvention),
          convention: _selectedConvention,
          description: 'Total 접두사',
        ));
        break;
      case 'callback':
        results.add(_VariableResult(
          name: _applyConvention(['on', ...words], _selectedConvention),
          convention: _selectedConvention,
          description: 'on 접두사 (이벤트 핸들러)',
        ));
        results.add(_VariableResult(
          name: _applyConvention(['handle', ...words], _selectedConvention),
          convention: _selectedConvention,
          description: 'handle 접두사',
        ));
        results.add(_VariableResult(
          name: _applyConvention([...words, 'callback'], _selectedConvention),
          convention: _selectedConvention,
          description: 'Callback 접미사',
        ));
        break;
      default:
        break;
    }

    // 모든 컨벤션으로 변환한 결과 추가
    for (final convention in _conventions.keys) {
      if (convention != _selectedConvention) {
        final typeWords = _selectedType == 'boolean'
            ? ['is', ...words]
            : _selectedType == 'callback'
                ? ['on', ...words]
                : words;
        results.add(_VariableResult(
          name: _applyConvention(typeWords, convention),
          convention: convention,
          description: '$convention 스타일',
        ));
      }
    }

    setState(() => _results = results);

    // 히스토리 저장
    _db.insertHistory(
      toolType: '유틸리티',
      toolName: '변수 추천기',
      inputData: input,
      outputData: results.map((r) => r.name).join(', '),
    );
  }

  List<String> _parseWords(String input) {
    // 한글-영어 매핑 테이블
    final koreanToEnglish = <String, List<String>>{
      '사용자': ['user'],
      '유저': ['user'],
      '이름': ['name'],
      '이메일': ['email'],
      '비밀번호': ['password'],
      '패스워드': ['password'],
      '주소': ['address'],
      '전화번호': ['phone', 'number'],
      '전화': ['phone'],
      '나이': ['age'],
      '생년월일': ['birth', 'date'],
      '생일': ['birthday'],
      '성별': ['gender'],
      '프로필': ['profile'],
      '이미지': ['image'],
      '사진': ['photo'],
      '제목': ['title'],
      '내용': ['content'],
      '설명': ['description'],
      '메시지': ['message'],
      '댓글': ['comment'],
      '게시글': ['post'],
      '게시판': ['board'],
      '카테고리': ['category'],
      '태그': ['tag'],
      '검색': ['search'],
      '결과': ['result'],
      '목록': ['list'],
      '상세': ['detail'],
      '생성': ['create'],
      '수정': ['update'],
      '삭제': ['delete'],
      '조회': ['fetch'],
      '로그인': ['login'],
      '로그아웃': ['logout'],
      '가입': ['register'],
      '회원': ['member'],
      '관리자': ['admin'],
      '권한': ['permission'],
      '인증': ['auth'],
      '토큰': ['token'],
      '상태': ['status'],
      '활성': ['active'],
      '비활성': ['inactive'],
      '날짜': ['date'],
      '시간': ['time'],
      '시작': ['start'],
      '종료': ['end'],
      '최소': ['min'],
      '최대': ['max'],
      '합계': ['total'],
      '평균': ['average'],
      '개수': ['count'],
      '크기': ['size'],
      '높이': ['height'],
      '너비': ['width'],
      '색상': ['color'],
      '가격': ['price'],
      '금액': ['amount'],
      '할인': ['discount'],
      '주문': ['order'],
      '결제': ['payment'],
      '배송': ['delivery'],
      '장바구니': ['cart'],
      '상품': ['product'],
      '재고': ['stock'],
      '데이터': ['data'],
      '응답': ['response'],
      '요청': ['request'],
      '에러': ['error'],
      '오류': ['error'],
      '성공': ['success'],
      '실패': ['failure'],
      '로딩': ['loading'],
      '완료': ['complete'],
      '대기': ['pending'],
      '파일': ['file'],
      '폴더': ['folder'],
      '경로': ['path'],
      '설정': ['settings'],
      '옵션': ['option'],
      '버튼': ['button'],
      '입력': ['input'],
      '출력': ['output'],
      '화면': ['screen'],
      '페이지': ['page'],
      '헤더': ['header'],
      '푸터': ['footer'],
      '메뉴': ['menu'],
      '네비게이션': ['navigation'],
      '탭': ['tab'],
      '알림': ['notification'],
      '팝업': ['popup'],
      '모달': ['modal'],
      '다이얼로그': ['dialog'],
      '테이블': ['table'],
      '행': ['row'],
      '열': ['column'],
      '셀': ['cell'],
      '인덱스': ['index'],
      '키': ['key'],
      '값': ['value'],
      '타입': ['type'],
      '선택': ['selected'],
      '현재': ['current'],
      '이전': ['previous'],
      '다음': ['next'],
      '첫번째': ['first'],
      '마지막': ['last'],
      '최신': ['latest'],
      '기본': ['default'],
      '임시': ['temp'],
      '초기': ['initial'],
    };

    String processed = input.trim();
    final List<String> words = [];

    // 한글이 포함된 경우 한글-영어 매핑 사용
    if (RegExp(r'[가-힣]').hasMatch(processed)) {
      // 공백으로 분리
      final parts = processed.split(RegExp(r'\s+'));
      for (final part in parts) {
        if (koreanToEnglish.containsKey(part)) {
          words.addAll(koreanToEnglish[part]!);
        } else {
          // 매핑에 없으면 부분 매칭 시도
          bool found = false;
          for (final entry in koreanToEnglish.entries) {
            if (part.contains(entry.key)) {
              words.addAll(entry.value);
              found = true;
            }
          }
          // 영문이면 그대로 추가
          if (!found && RegExp(r'[a-zA-Z]').hasMatch(part)) {
            words.add(part.toLowerCase());
          }
        }
      }
    } else {
      // 영문인 경우: camelCase, snake_case, kebab-case 등 분리
      processed = processed.replaceAll(RegExp(r'[-_]'), ' ');
      processed = processed.replaceAllMapped(
        RegExp(r'([a-z])([A-Z])'),
        (m) => '${m.group(1)} ${m.group(2)}',
      );
      words.addAll(
        processed.split(RegExp(r'\s+')).map((w) => w.toLowerCase()).where((w) => w.isNotEmpty),
      );
    }

    return words;
  }

  String _applyConvention(List<String> words, String convention) {
    if (words.isEmpty) return '';

    switch (convention) {
      case 'camelCase':
        return words.first.toLowerCase() +
            words.skip(1).map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase()).join();
      case 'PascalCase':
        return words.map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase()).join();
      case 'snake_case':
        return words.map((w) => w.toLowerCase()).join('_');
      case 'SCREAMING_SNAKE':
        return words.map((w) => w.toUpperCase()).join('_');
      case 'kebab-case':
        return words.map((w) => w.toLowerCase()).join('-');
      default:
        return words.join();
    }
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("'$text' 클립보드에 복사되었습니다"),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _clearAll() {
    setState(() {
      _inputController.clear();
      _results = [];
    });
  }

  void _loadSample() {
    _inputController.text = '사용자 이름';
    _recommend();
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
                          SizedBox(height: 420, child: _buildInputPanel()),
                          const SizedBox(height: 20),
                          SizedBox(height: 420, child: _buildOutputPanel()),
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
          child: const FaIcon(
            FontAwesomeIcons.code,
            color: AppColors.info,
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('변수 추천기', style: AppTextStyles.heading3),
            Text(
              '설명을 입력하면 적절한 변수명을 추천합니다',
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
                  '변수 설명',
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
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _inputController,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
              decoration: const InputDecoration(
                hintText: '변수의 의미를 입력하세요 (예: 사용자 이름, user email...)',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              onSubmitted: (_) => _recommend(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '네이밍 컨벤션',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _conventions.entries.map((entry) {
                    final isSelected = _selectedConvention == entry.key;
                    return ChoiceChip(
                      label: Text(
                        entry.key,
                        style: TextStyle(
                          fontSize: 12,
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.background,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedConvention = entry.key);
                          if (_inputController.text.isNotEmpty) _recommend();
                        }
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '변수 타입',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _types.entries.map((entry) {
                    final isSelected = _selectedType == entry.key;
                    return ChoiceChip(
                      label: Text(
                        entry.value,
                        style: TextStyle(
                          fontSize: 12,
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: AppColors.info,
                      backgroundColor: AppColors.background,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedType = entry.key);
                          if (_inputController.text.isNotEmpty) _recommend();
                        }
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: _recommend,
              icon: const FaIcon(FontAwesomeIcons.wandMagicSparkles, size: 14),
              label: const Text('추천받기'),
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
                  '추천 결과',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const Spacer(),
                if (_results.isNotEmpty)
                  Text(
                    '${_results.length}개 추천',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
              ],
            ),
          ),
          Expanded(
            child: _results.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(
                          FontAwesomeIcons.lightbulb,
                          size: 48,
                          color: AppColors.textMuted.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '변수 설명을 입력하고 추천받기를 누르세요',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 14),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: _results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final result = _results[index];
                      return _buildResultCard(result);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(_VariableResult result) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.name,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.info.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        result.convention,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.info,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      result.description,
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const FaIcon(FontAwesomeIcons.copy, size: 13),
            onPressed: () => _copyToClipboard(result.name),
            color: AppColors.textMuted,
            splashRadius: 16,
            tooltip: '복사',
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

class _VariableResult {
  final String name;
  final String convention;
  final String description;

  _VariableResult({
    required this.name,
    required this.convention,
    required this.description,
  });
}
