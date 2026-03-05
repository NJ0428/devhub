import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class HttpStatusScreen extends StatefulWidget {
  const HttpStatusScreen({super.key});

  @override
  State<HttpStatusScreen> createState() => _HttpStatusScreenState();
}

class _HttpStatusScreenState extends State<HttpStatusScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'all';
  List<HttpStatus> _filteredStatuses = [];

  final List<HttpStatus> _statuses = [
    // 1xx Informational
    HttpStatus(
      code: 100,
      name: 'Continue',
      category: '1xx 정보',
      description: '요청의 일부가 서버에 도달했으며 클라이언트가 계속 요청을 보내도 됩니다.',
      keywords: ['계속', '진행', 'continue'],
      useCase: '대용량 파일 업로드 시 서버가 요청을 수락할 준비가 되었음을 알릴 때 사용합니다.',
    ),
    HttpStatus(
      code: 101,
      name: 'Switching Protocols',
      category: '1xx 정보',
      description: '서버가 클라이언트의 요청에 따라 프로토콜을 전환합니다.',
      keywords: ['전환', '프로토콜', 'websocket', 'upgrade'],
      useCase: 'HTTP에서 WebSocket으로 업그레이드할 때 사용합니다.',
    ),
    HttpStatus(
      code: 102,
      name: 'Processing',
      category: '1xx 정보',
      description: '서버가 요청을 수신했으며 처리 중이지만 아직 응답이 준비되지 않았습니다.',
      keywords: ['처리중', '진행중', 'processing'],
      useCase: '시간이 오래 걸리는 요청 처리 시 타임아웃을 방지하기 위해 사용합니다.',
    ),

    // 2xx Success
    HttpStatus(
      code: 200,
      name: 'OK',
      category: '2xx 성공',
      description: '요청이 성공적으로 처리되었습니다.',
      keywords: ['성공', '확인', 'success', 'ok'],
      useCase: 'GET 요청이 성공하고 데이터를 반환할 때 사용합니다.',
    ),
    HttpStatus(
      code: 201,
      name: 'Created',
      category: '2xx 성공',
      description: '요청이 성공했고 새로운 리소스가 생성되었습니다.',
      keywords: ['생성', '만들기', 'created', 'new'],
      useCase: 'POST로 새로운 사용자나 데이터를 생성했을 때 사용합니다.',
    ),
    HttpStatus(
      code: 202,
      name: 'Accepted',
      category: '2xx 성공',
      description: '요청이 수락되었지만 아직 처리되지 않았습니다.',
      keywords: ['수락', '승인', 'accepted', '비동기'],
      useCase: '비동기 작업을 시작했을 때 사용합니다. 나중에 결과를 확인해야 합니다.',
    ),
    HttpStatus(
      code: 204,
      name: 'No Content',
      category: '2xx 성공',
      description: '요청이 성공했지만 반환할 콘텐츠가 없습니다.',
      keywords: ['내용없음', 'empty', '삭제', 'delete'],
      useCase: 'DELETE 요청이 성공했을 때나 PUT 후 응답 본문이 필요 없을 때 사용합니다.',
    ),
    HttpStatus(
      code: 206,
      name: 'Partial Content',
      category: '2xx 성공',
      description: '요청한 범위의 일부 데이터만 반환합니다.',
      keywords: ['부분', '범위', 'range', 'partial'],
      useCase: '파일 다운로드 중 이어받기나 동영상 스트리밍에 사용합니다.',
    ),

    // 3xx Redirection
    HttpStatus(
      code: 300,
      name: 'Multiple Choices',
      category: '3xx 리다이렉션',
      description: '요청한 리소스에 여러 가지 선택 가능한 응답이 있습니다.',
      keywords: ['다중선택', 'multiple', 'choices'],
      useCase: '동일한 리소스에 여러 형식(JSON, XML)이 있을 때 사용합니다.',
    ),
    HttpStatus(
      code: 301,
      name: 'Moved Permanently',
      category: '3xx 리다이렉션',
      description: '요청한 리소스가 영구적으로 새 URL로 이동했습니다.',
      keywords: ['영구이동', '이동', 'redirect', 'permanent'],
      useCase: '웹사이트 URL이 영구적으로 변경되었을 때 사용합니다. SEO에 중요합니다.',
    ),
    HttpStatus(
      code: 302,
      name: 'Found',
      category: '3xx 리다이렉션',
      description: '요청한 리소스가 일시적으로 다른 URL에 있습니다.',
      keywords: ['임시이동', '임시', 'temporary', 'found'],
      useCase: '로그인 후 원래 페이지로 리다이렉트할 때 사용합니다.',
    ),
    HttpStatus(
      code: 303,
      name: 'See Other',
      category: '3xx 리다이렉션',
      description: '다른 URL에서 GET 요청으로 응답을 받아야 합니다.',
      keywords: ['다른곳', 'see other', 'get'],
      useCase: 'POST 처리 후 결과 페이지로 리다이렉트할 때 사용합니다 (PRG 패턴).',
    ),
    HttpStatus(
      code: 304,
      name: 'Not Modified',
      category: '3xx 리다이렉션',
      description: '리소스가 수정되지 않았으므로 캐시된 버전을 사용하세요.',
      keywords: ['수정없음', '캐시', 'cache', 'not modified'],
      useCase: '브라우저 캐시가 유효할 때 서버가 반환합니다. 대역폭을 절약합니다.',
    ),
    HttpStatus(
      code: 307,
      name: 'Temporary Redirect',
      category: '3xx 리다이렉션',
      description: '일시적 리다이렉트. 원래 요청 메서드를 유지해야 합니다.',
      keywords: ['임시리다이렉트', 'temporary', 'redirect'],
      useCase: 'POST 요청이 다른 URL로 리다이렉트되어도 POST로 유지되어야 할 때 사용합니다.',
    ),
    HttpStatus(
      code: 308,
      name: 'Permanent Redirect',
      category: '3xx 리다이렉션',
      description: '영구적 리다이렉트. 원래 요청 메서드를 유지해야 합니다.',
      keywords: ['영구리다이렉트', 'permanent', 'redirect'],
      useCase: 'API 엔드포인트가 영구적으로 이동했지만 메서드를 유지해야 할 때 사용합니다.',
    ),

    // 4xx Client Errors
    HttpStatus(
      code: 400,
      name: 'Bad Request',
      category: '4xx 클라이언트 오류',
      description: '잘못된 요청입니다. 서버가 요청을 이해할 수 없습니다.',
      keywords: ['잘못된요청', 'bad', 'invalid', '유효하지않음'],
      useCase: '필수 파라미터 누락, 잘못된 JSON 형식 등 클라이언트 오류가 있을 때 사용합니다.',
    ),
    HttpStatus(
      code: 401,
      name: 'Unauthorized',
      category: '4xx 클라이언트 오류',
      description: '인증이 필요합니다. 유효한 자격 증명을 제공해야 합니다.',
      keywords: ['인증필요', '로그인', 'authentication', 'login', '미인증'],
      useCase: '로그인이 필요한 API에 인증 없이 접근했을 때 사용합니다.',
    ),
    HttpStatus(
      code: 403,
      name: 'Forbidden',
      category: '4xx 클라이언트 오류',
      description: '접근이 금지되었습니다. 권한이 없습니다.',
      keywords: ['권한없음', '금지', 'forbidden', '접근거부', 'permission'],
      useCase: '인증은 되었지만 해당 리소스에 접근 권한이 없을 때 사용합니다.',
    ),
    HttpStatus(
      code: 404,
      name: 'Not Found',
      category: '4xx 클라이언트 오류',
      description: '요청한 리소스를 찾을 수 없습니다.',
      keywords: ['없음', '찾을수없음', 'not found', '존재하지않음'],
      useCase: '존재하지 않는 URL이나 삭제된 데이터에 접근했을 때 사용합니다.',
    ),
    HttpStatus(
      code: 405,
      name: 'Method Not Allowed',
      category: '4xx 클라이언트 오류',
      description: '요청한 HTTP 메서드가 허용되지 않습니다.',
      keywords: ['메서드', '허용안됨', 'method', 'not allowed'],
      useCase: 'GET만 지원하는 엔드포인트에 POST를 보냈을 때 사용합니다.',
    ),
    HttpStatus(
      code: 406,
      name: 'Not Acceptable',
      category: '4xx 클라이언트 오류',
      description: '요청한 형식으로 응답할 수 없습니다.',
      keywords: ['수용불가', 'accept', 'content-type'],
      useCase: 'JSON만 지원하는 API에 XML을 요청했을 때 사용합니다.',
    ),
    HttpStatus(
      code: 408,
      name: 'Request Timeout',
      category: '4xx 클라이언트 오류',
      description: '서버가 요청을 기다리다가 시간이 초과되었습니다.',
      keywords: ['타임아웃', 'timeout', '시간초과'],
      useCase: '클라이언트가 요청을 너무 느리게 보낼 때 서버가 연결을 끊습니다.',
    ),
    HttpStatus(
      code: 409,
      name: 'Conflict',
      category: '4xx 클라이언트 오류',
      description: '리소스 충돌이 발생했습니다.',
      keywords: ['충돌', 'conflict', '중복'],
      useCase: '이미 존재하는 이메일로 회원가입을 시도하거나 동시 편집 충돌이 발생했을 때 사용합니다.',
    ),
    HttpStatus(
      code: 410,
      name: 'Gone',
      category: '4xx 클라이언트 오류',
      description: '리소스가 영구적으로 삭제되었습니다.',
      keywords: ['삭제됨', 'gone', '영구삭제'],
      useCase: '404와 달리 리소스가 확실히 삭제되어 다시 돌아오지 않을 때 사용합니다.',
    ),
    HttpStatus(
      code: 413,
      name: 'Payload Too Large',
      category: '4xx 클라이언트 오류',
      description: '요청 본문이 너무 큽니다.',
      keywords: ['너무큼', 'large', '용량초과', 'size'],
      useCase: '파일 업로드 크기 제한을 초과했을 때 사용합니다.',
    ),
    HttpStatus(
      code: 415,
      name: 'Unsupported Media Type',
      category: '4xx 클라이언트 오류',
      description: '지원하지 않는 미디어 타입입니다.',
      keywords: ['미지원', 'media type', 'content-type'],
      useCase: 'JSON API에 XML을 보내거나 지원하지 않는 파일 형식을 업로드했을 때 사용합니다.',
    ),
    HttpStatus(
      code: 422,
      name: 'Unprocessable Entity',
      category: '4xx 클라이언트 오류',
      description: '문법은 맞지만 의미상 처리할 수 없는 요청입니다.',
      keywords: ['처리불가', 'validation', '유효성', '검증실패'],
      useCase: '이메일 형식이 잘못되었거나 유효성 검사에 실패했을 때 사용합니다.',
    ),
    HttpStatus(
      code: 429,
      name: 'Too Many Requests',
      category: '4xx 클라이언트 오류',
      description: '너무 많은 요청을 보냈습니다. 속도 제한에 걸렸습니다.',
      keywords: ['너무많음', 'rate limit', '속도제한', 'throttle'],
      useCase: 'API 호출 제한을 초과했을 때 사용합니다. Rate Limiting.',
    ),

    // 5xx Server Errors
    HttpStatus(
      code: 500,
      name: 'Internal Server Error',
      category: '5xx 서버 오류',
      description: '서버 내부 오류가 발생했습니다.',
      keywords: ['서버오류', 'internal', 'error', '내부오류'],
      useCase: '예상치 못한 서버 오류가 발생했을 때 사용합니다. 로그를 확인해야 합니다.',
    ),
    HttpStatus(
      code: 501,
      name: 'Not Implemented',
      category: '5xx 서버 오류',
      description: '서버가 요청을 처리하는 방법을 모릅니다.',
      keywords: ['미구현', 'not implemented', '지원안함'],
      useCase: '서버가 해당 HTTP 메서드를 지원하지 않을 때 사용합니다.',
    ),
    HttpStatus(
      code: 502,
      name: 'Bad Gateway',
      category: '5xx 서버 오류',
      description: '게이트웨이나 프록시 서버가 잘못된 응답을 받았습니다.',
      keywords: ['게이트웨이', 'gateway', 'proxy', '프록시'],
      useCase: '리버스 프록시(Nginx)가 백엔드 서버로부터 잘못된 응답을 받았을 때 발생합니다.',
    ),
    HttpStatus(
      code: 503,
      name: 'Service Unavailable',
      category: '5xx 서버 오류',
      description: '서비스를 일시적으로 사용할 수 없습니다.',
      keywords: ['서비스불가', 'unavailable', '점검', 'maintenance'],
      useCase: '서버 점검, 과부하, 또는 서비스가 일시적으로 중단되었을 때 사용합니다.',
    ),
    HttpStatus(
      code: 504,
      name: 'Gateway Timeout',
      category: '5xx 서버 오류',
      description: '게이트웨이가 응답을 기다리다가 시간이 초과되었습니다.',
      keywords: ['타임아웃', 'timeout', 'gateway'],
      useCase: '프록시가 백엔드 서버의 응답을 기다리다 타임아웃이 발생했을 때 사용합니다.',
    ),
  ];

  final List<String> _categories = [
    'all', '1xx 정보', '2xx 성공', '3xx 리다이렉션', '4xx 클라이언트 오류', '5xx 서버 오류'
  ];

  @override
  void initState() {
    super.initState();
    _filteredStatuses = _statuses;
    _searchController.addListener(_filterStatuses);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterStatuses() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredStatuses = _statuses.where((status) {
        final matchesCategory = _selectedCategory == 'all' || status.category == _selectedCategory;
        if (query.isEmpty) return matchesCategory;

        final matchesQuery = status.code.toString().contains(query) ||
            status.name.toLowerCase().contains(query) ||
            status.description.toLowerCase().contains(query) ||
            status.keywords.any((k) => k.toLowerCase().contains(query));

        return matchesCategory && matchesQuery;
      }).toList();
    });
  }

  Color _getCategoryColor(String category) {
    if (category.startsWith('1xx')) return Colors.blue;
    if (category.startsWith('2xx')) return Colors.green;
    if (category.startsWith('3xx')) return Colors.orange;
    if (category.startsWith('4xx')) return Colors.red;
    if (category.startsWith('5xx')) return Colors.purple;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Header & Search
          Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.http, color: Colors.blue, size: 24),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'HTTP 상태 코드',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            '상태 코드의 의미와 사용법을 알아보세요',
                            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _searchController,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: '코드 또는 키워드 검색 (예: 200, 404, 인증, 캐시...)',
                    hintStyle: const TextStyle(color: AppColors.textSecondary),
                    prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                    filled: true,
                    fillColor: AppColors.cardBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.map((cat) {
                      final isSelected = _selectedCategory == cat;
                      final color = _getCategoryColor(cat);
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(cat == 'all' ? '전체' : cat),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() => _selectedCategory = cat);
                            _filterStatuses();
                          },
                          selectedColor: color,
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                            fontSize: 12,
                          ),
                          backgroundColor: AppColors.cardBackground,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Text(
                  '${_filteredStatuses.length}개 상태 코드',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Status List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              itemCount: _filteredStatuses.length,
              itemBuilder: (context, index) {
                final status = _filteredStatuses[index];
                return _buildStatusCard(status);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(HttpStatus status) {
    final color = _getCategoryColor(status.category);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: Container(
          width: 56,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            status.code.toString(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'monospace',
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: color,
            ),
          ),
        ),
        title: Text(
          status.name,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          status.description,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        children: [
          // Full description
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '설명',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  status.description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Use case
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lightbulb_outline, size: 14, color: color),
                    const SizedBox(width: 4),
                    Text(
                      '사용 사례',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  status.useCase,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Keywords
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              const Text(
                '키워드:',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              ...status.keywords.map((k) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  k,
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              )),
            ],
          ),
        ],
      ),
    );
  }
}

class HttpStatus {
  final int code;
  final String name;
  final String category;
  final String description;
  final List<String> keywords;
  final String useCase;

  HttpStatus({
    required this.code,
    required this.name,
    required this.category,
    required this.description,
    required this.keywords,
    required this.useCase,
  });
}
