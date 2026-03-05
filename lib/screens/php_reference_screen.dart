import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class PhpReferenceScreen extends StatefulWidget {
  const PhpReferenceScreen({super.key});

  @override
  State<PhpReferenceScreen> createState() => _PhpReferenceScreenState();
}

class _PhpReferenceScreenState extends State<PhpReferenceScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'all';
  List<PhpFunction> _filteredFunctions = [];

  final List<PhpFunction> _functions = [
    // String 함수
    PhpFunction(
      name: 'strlen()',
      category: 'String',
      description: '문자열의 길이를 반환합니다.',
      keywords: ['문자열', '길이', 'length', 'size'],
      examples: [
        PhpExample('strlen("Hello")', '5'),
        PhpExample('strlen("")', '0'),
        PhpExample('mb_strlen("안녕", "UTF-8")', '2 (멀티바이트)'),
      ],
      tips: '한글 등 멀티바이트 문자는 mb_strlen()을 사용하세요.',
    ),
    PhpFunction(
      name: 'substr()',
      category: 'String',
      description: '문자열의 일부분을 추출합니다.',
      keywords: ['부분문자열', '추출', 'substring', '자르기'],
      examples: [
        PhpExample('substr("Hello", 0, 3)', '"Hel"'),
        PhpExample('substr("Hello", 2)', '"llo"'),
        PhpExample('substr("Hello", -2)', '"lo" (뒤에서 2글자)'),
        PhpExample('mb_substr("안녕하세요", 0, 2, "UTF-8")', '"안녕"'),
      ],
      tips: '멀티바이트 문자는 mb_substr()을 사용하세요.',
    ),
    PhpFunction(
      name: 'explode()',
      category: 'String',
      description: '구분자를 기준으로 문자열을 배열로 분리합니다.',
      keywords: ['분리', '나누기', 'split', '구분', '배열'],
      examples: [
        PhpExample('explode(",", "a,b,c")', '["a", "b", "c"]'),
        PhpExample('explode(" ", "Hello World")', '["Hello", "World"]'),
        PhpExample('explode(",", "a,b,c", 2)', '["a", "b,c"] (최대 2개)'),
      ],
    ),
    PhpFunction(
      name: 'implode() / join()',
      category: 'String',
      description: '배열 요소를 구분자로 연결하여 문자열로 만듭니다.',
      keywords: ['결합', '합치기', 'join', '연결'],
      examples: [
        PhpExample('implode(", ", ["a", "b", "c"])', '"a, b, c"'),
        PhpExample('join("-", [1, 2, 3])', '"1-2-3"'),
      ],
    ),
    PhpFunction(
      name: 'str_replace()',
      category: 'String',
      description: '문자열 내 특정 문자나 패턴을 치환합니다.',
      keywords: ['치환', '교체', 'replace', '바꾸기'],
      examples: [
        PhpExample('str_replace("l", "L", "Hello")', '"HeLLo"'),
        PhpExample('str_replace(["a", "b"], ["x", "y"], "abc")', '"xyc"'),
        PhpExample('str_ireplace("HELLO", "Hi", "hello")', '"Hi" (대소문자 무시)'),
      ],
    ),
    PhpFunction(
      name: 'preg_replace()',
      category: 'String',
      description: '정규식을 사용하여 문자열을 치환합니다.',
      keywords: ['정규식', '패턴', 'regex', '치환'],
      examples: [
        PhpExample('preg_replace("/\\d+/", "", "a1b2c3")', '"abc"'),
        PhpExample('preg_replace("/\\s+/", " ", "a  b   c")', '"a b c"'),
        PhpExample('preg_replace("/[^a-z]/i", "", "a1b2c3")', '"abc"'),
      ],
      tips: '정규식 패턴은 /로 감싸야 합니다.',
    ),
    PhpFunction(
      name: 'trim() / ltrim() / rtrim()',
      category: 'String',
      description: '문자열 양 끝의 공백을 제거합니다.',
      keywords: ['공백', '제거', 'trim', '정리'],
      examples: [
        PhpExample('trim("  Hello  ")', '"Hello"'),
        PhpExample('ltrim("  Hello")', '"Hello" (왼쪽만)'),
        PhpExample('rtrim("Hello  ")', '"Hello" (오른쪽만)'),
        PhpExample('trim("xxHelloxx", "x")', '"Hello" (특정 문자 제거)'),
      ],
    ),
    PhpFunction(
      name: 'strtolower() / strtoupper()',
      category: 'String',
      description: '문자열을 소문자/대문자로 변환합니다.',
      keywords: ['소문자', '대문자', 'lower', 'upper', '변환'],
      examples: [
        PhpExample('strtolower("Hello")', '"hello"'),
        PhpExample('strtoupper("Hello")', '"HELLO"'),
        PhpExample('ucfirst("hello")', '"Hello" (첫 글자만 대문자)'),
        PhpExample('ucwords("hello world")', '"Hello World" (단어별 첫 글자)'),
      ],
    ),
    PhpFunction(
      name: 'strpos() / stripos()',
      category: 'String',
      description: '문자열에서 특정 문자열의 위치를 찾습니다.',
      keywords: ['검색', '찾기', 'find', 'position', '위치'],
      examples: [
        PhpExample('strpos("Hello World", "World")', '6'),
        PhpExample('strpos("Hello", "x")', 'false (없음)'),
        PhpExample('stripos("Hello", "HELLO")', '0 (대소문자 무시)'),
        PhpExample('strrpos("Hello Hello", "Hello")', '6 (마지막 위치)'),
      ],
      tips: '반환값이 0일 수 있으므로 === false로 비교하세요.',
      isImportant: true,
    ),
    PhpFunction(
      name: 'sprintf()',
      category: 'String',
      description: '포맷 문자열을 사용하여 문자열을 생성합니다.',
      keywords: ['포맷', '형식', 'format', '서식'],
      examples: [
        PhpExample('sprintf("Hello, %s!", "World")', '"Hello, World!"'),
        PhpExample('sprintf("%d + %d = %d", 1, 2, 3)', '"1 + 2 = 3"'),
        PhpExample('sprintf("%.2f", 3.14159)', '"3.14"'),
        PhpExample('sprintf("%05d", 42)', '"00042"'),
      ],
      tips: '%s: 문자열, %d: 정수, %f: 실수, %%: % 문자',
    ),
    PhpFunction(
      name: 'number_format()',
      category: 'String',
      description: '숫자를 천 단위 구분자와 함께 포맷팅합니다.',
      keywords: ['숫자', '포맷', '천단위', 'format'],
      examples: [
        PhpExample('number_format(1234567)', '"1,234,567"'),
        PhpExample('number_format(1234.567, 2)', '"1,234.57"'),
        PhpExample('number_format(1234.5, 2, ".", ",")', '"1,234.50"'),
      ],
    ),

    // 배열 함수
    PhpFunction(
      name: 'array_push() / []',
      category: 'Array',
      description: '배열 끝에 요소를 추가합니다.',
      keywords: ['추가', '삽입', 'push', '넣기'],
      examples: [
        PhpExample('array_push(\$arr, "item")', '배열 끝에 추가'),
        PhpExample('\$arr[] = "item"', '동일한 효과 (더 빠름)'),
        PhpExample('array_unshift(\$arr, "item")', '배열 앞에 추가'),
      ],
      tips: '\$arr[] = 형태가 array_push()보다 빠릅니다.',
    ),
    PhpFunction(
      name: 'array_pop() / array_shift()',
      category: 'Array',
      description: '배열에서 요소를 제거하고 반환합니다.',
      keywords: ['제거', '삭제', 'pop', 'shift', '빼기'],
      examples: [
        PhpExample('array_pop(\$arr)', '마지막 요소 제거 및 반환'),
        PhpExample('array_shift(\$arr)', '첫 번째 요소 제거 및 반환'),
        PhpExample('unset(\$arr[1])', '특정 인덱스 요소 제거'),
      ],
    ),
    PhpFunction(
      name: 'array_merge()',
      category: 'Array',
      description: '여러 배열을 하나로 합칩니다.',
      keywords: ['합치기', '병합', 'merge', '결합'],
      examples: [
        PhpExample('array_merge([1, 2], [3, 4])', '[1, 2, 3, 4]'),
        PhpExample('array_merge(["a" => 1], ["a" => 2])', '["a" => 2] (키 덮어씀)'),
        PhpExample('[...\$arr1, ...\$arr2]', 'PHP 7.4+ 스프레드 연산자'),
      ],
    ),
    PhpFunction(
      name: 'array_filter()',
      category: 'Array',
      description: '콜백 함수로 배열 요소를 필터링합니다.',
      keywords: ['필터', '거르기', 'filter', '조건'],
      examples: [
        PhpExample('array_filter([1, 0, 2, "", 3])', '[1, 2, 3] (falsy 제거)'),
        PhpExample('array_filter(\$arr, fn(\$x) => \$x > 2)', '2보다 큰 요소만'),
        PhpExample('array_filter(\$arr, fn(\$k) => \$k !== "a", ARRAY_FILTER_USE_KEY)', '키로 필터링'),
      ],
      isImportant: true,
    ),
    PhpFunction(
      name: 'array_map()',
      category: 'Array',
      description: '배열의 각 요소에 콜백 함수를 적용합니다.',
      keywords: ['변환', '매핑', 'map', '변경'],
      examples: [
        PhpExample('array_map(fn(\$x) => \$x * 2, [1, 2, 3])', '[2, 4, 6]'),
        PhpExample('array_map("strtoupper", ["a", "b"])', '["A", "B"]'),
        PhpExample('array_map(null, \$arr1, \$arr2)', '여러 배열 조합'),
      ],
    ),
    PhpFunction(
      name: 'array_reduce()',
      category: 'Array',
      description: '배열 요소를 하나의 값으로 줄입니다.',
      keywords: ['축소', '합계', 'reduce', '집계'],
      examples: [
        PhpExample('array_reduce([1, 2, 3], fn(\$c, \$x) => \$c + \$x, 0)', '6 (합계)'),
        PhpExample('array_reduce(\$arr, fn(\$c, \$x) => \$c . \$x, "")', '문자열 연결'),
      ],
    ),
    PhpFunction(
      name: 'in_array()',
      category: 'Array',
      description: '배열에 특정 값이 존재하는지 확인합니다.',
      keywords: ['검색', '존재', 'contains', 'find'],
      examples: [
        PhpExample('in_array("a", ["a", "b", "c"])', 'true'),
        PhpExample('in_array("1", [1, 2, 3])', 'true (느슨한 비교)'),
        PhpExample('in_array("1", [1, 2, 3], true)', 'false (엄격한 비교)'),
      ],
      tips: '세 번째 인자를 true로 하면 타입까지 비교합니다.',
      isImportant: true,
    ),
    PhpFunction(
      name: 'array_key_exists() / isset()',
      category: 'Array',
      description: '배열에 특정 키가 존재하는지 확인합니다.',
      keywords: ['키', '존재', 'key', 'exists'],
      examples: [
        PhpExample('array_key_exists("a", ["a" => 1])', 'true'),
        PhpExample('isset(\$arr["a"])', 'true (null이면 false)'),
        PhpExample('array_key_exists("a", ["a" => null])', 'true (null도 존재로 인식)'),
      ],
      tips: 'isset()은 null 값을 false로 반환하니 주의하세요.',
    ),
    PhpFunction(
      name: 'array_keys() / array_values()',
      category: 'Array',
      description: '배열의 키 또는 값만 추출합니다.',
      keywords: ['키', '값', 'keys', 'values'],
      examples: [
        PhpExample('array_keys(["a" => 1, "b" => 2])', '["a", "b"]'),
        PhpExample('array_values(["a" => 1, "b" => 2])', '[1, 2]'),
        PhpExample('array_keys(\$arr, "value")', '특정 값의 모든 키'),
      ],
    ),
    PhpFunction(
      name: 'sort() / usort()',
      category: 'Array',
      description: '배열을 정렬합니다.',
      keywords: ['정렬', 'sort', '순서', '오름차순', '내림차순'],
      examples: [
        PhpExample('sort(\$arr)', '값 기준 오름차순 (키 재할당)'),
        PhpExample('rsort(\$arr)', '값 기준 내림차순'),
        PhpExample('asort(\$arr)', '값 기준 오름차순 (키 유지)'),
        PhpExample('ksort(\$arr)', '키 기준 오름차순'),
        PhpExample('usort(\$arr, fn(\$a, \$b) => \$a - \$b)', '커스텀 정렬'),
      ],
    ),
    PhpFunction(
      name: 'array_unique()',
      category: 'Array',
      description: '배열에서 중복 값을 제거합니다.',
      keywords: ['중복', '제거', 'unique', 'distinct'],
      examples: [
        PhpExample('array_unique([1, 2, 2, 3, 3])', '[1, 2, 3]'),
        PhpExample('array_values(array_unique(\$arr))', '인덱스 재정렬'),
      ],
    ),
    PhpFunction(
      name: 'array_slice()',
      category: 'Array',
      description: '배열의 일부분을 추출합니다.',
      keywords: ['추출', '자르기', 'slice', '부분'],
      examples: [
        PhpExample('array_slice([1, 2, 3, 4], 1, 2)', '[2, 3]'),
        PhpExample('array_slice(\$arr, -2)', '마지막 2개 요소'),
        PhpExample('array_slice(\$arr, 0, 3, true)', '키 유지'),
      ],
    ),
    PhpFunction(
      name: 'array_column()',
      category: 'Array',
      description: '다차원 배열에서 특정 컬럼 값을 추출합니다.',
      keywords: ['컬럼', '추출', 'column', '필드'],
      examples: [
        PhpExample('array_column(\$users, "name")', '모든 name 값 배열'),
        PhpExample('array_column(\$users, "name", "id")', 'id를 키로, name을 값으로'),
        PhpExample('array_column(\$users, null, "id")', 'id를 키로 전체 배열'),
      ],
      isImportant: true,
    ),

    // 파일 함수
    PhpFunction(
      name: 'file_get_contents()',
      category: 'File',
      description: '파일 전체를 문자열로 읽습니다.',
      keywords: ['파일', '읽기', 'read', 'file'],
      examples: [
        PhpExample('file_get_contents("file.txt")', '파일 내용 문자열'),
        PhpExample('file_get_contents("https://example.com")', 'URL 내용 가져오기'),
        PhpExample('file_get_contents("file.txt", false, null, 10, 100)', '오프셋과 길이 지정'),
      ],
    ),
    PhpFunction(
      name: 'file_put_contents()',
      category: 'File',
      description: '파일에 내용을 씁니다.',
      keywords: ['파일', '쓰기', 'write', 'file'],
      examples: [
        PhpExample('file_put_contents("file.txt", "content")', '파일에 쓰기'),
        PhpExample('file_put_contents("file.txt", "data", FILE_APPEND)', '파일에 추가'),
        PhpExample('file_put_contents("file.txt", \$arr, LOCK_EX)', '락 걸고 쓰기'),
      ],
    ),
    PhpFunction(
      name: 'file_exists() / is_file()',
      category: 'File',
      description: '파일이나 디렉토리의 존재 여부를 확인합니다.',
      keywords: ['존재', '확인', 'exists', '파일확인'],
      examples: [
        PhpExample('file_exists("file.txt")', '파일 또는 디렉토리 존재'),
        PhpExample('is_file("file.txt")', '파일인지 확인'),
        PhpExample('is_dir("path")', '디렉토리인지 확인'),
        PhpExample('is_readable("file.txt")', '읽기 가능한지'),
      ],
    ),
    PhpFunction(
      name: 'fopen() / fclose()',
      category: 'File',
      description: '파일을 열고 닫습니다.',
      keywords: ['열기', '닫기', 'open', 'close', '핸들'],
      examples: [
        PhpExample('\$f = fopen("file.txt", "r")', '읽기 모드로 열기'),
        PhpExample('\$f = fopen("file.txt", "w")', '쓰기 모드로 열기 (덮어씀)'),
        PhpExample('\$f = fopen("file.txt", "a")', '추가 모드로 열기'),
        PhpExample('fclose(\$f)', '파일 닫기'),
      ],
      tips: 'r: 읽기, w: 쓰기(덮어씀), a: 추가, r+: 읽기/쓰기',
    ),
    PhpFunction(
      name: 'fgets() / fread()',
      category: 'File',
      description: '파일에서 데이터를 읽습니다.',
      keywords: ['읽기', 'read', 'line', '라인'],
      examples: [
        PhpExample('fgets(\$f)', '한 줄 읽기'),
        PhpExample('fread(\$f, 1024)', '1024 바이트 읽기'),
        PhpExample('while ((\$line = fgets(\$f)) !== false) { }', '줄 단위 순회'),
      ],
    ),
    PhpFunction(
      name: 'glob()',
      category: 'File',
      description: '패턴에 맞는 파일 목록을 가져옵니다.',
      keywords: ['검색', '목록', 'glob', '패턴', '파일목록'],
      examples: [
        PhpExample('glob("*.txt")', '현재 디렉토리의 txt 파일'),
        PhpExample('glob("dir/*.{jpg,png}", GLOB_BRACE)', 'jpg와 png 파일'),
        PhpExample('glob("**/*.php", GLOB_BRACE)', '재귀적으로 php 파일'),
      ],
    ),

    // JSON 함수
    PhpFunction(
      name: 'json_encode()',
      category: 'JSON',
      description: '값을 JSON 문자열로 변환합니다.',
      keywords: ['JSON', '인코딩', 'encode', '직렬화'],
      examples: [
        PhpExample('json_encode(["a" => 1])', '\'{"a":1}\''),
        PhpExample('json_encode(\$arr, JSON_PRETTY_PRINT)', '보기 좋게 출력'),
        PhpExample('json_encode(\$arr, JSON_UNESCAPED_UNICODE)', '유니코드 그대로'),
      ],
      tips: 'JSON_UNESCAPED_UNICODE를 사용하면 한글이 깨지지 않습니다.',
      isImportant: true,
    ),
    PhpFunction(
      name: 'json_decode()',
      category: 'JSON',
      description: 'JSON 문자열을 값으로 변환합니다.',
      keywords: ['JSON', '디코딩', 'decode', '파싱'],
      examples: [
        PhpExample('json_decode(\'{"a":1}\')', 'stdClass 객체'),
        PhpExample('json_decode(\'{"a":1}\', true)', '연관 배열'),
        PhpExample('json_decode(\$json, true, 512, JSON_THROW_ON_ERROR)', '에러시 예외 발생'),
      ],
      tips: '두 번째 인자를 true로 하면 배열로 반환합니다.',
      isImportant: true,
    ),

    // 날짜/시간 함수
    PhpFunction(
      name: 'date()',
      category: 'DateTime',
      description: '날짜/시간을 포맷팅합니다.',
      keywords: ['날짜', '포맷', 'format', 'date'],
      examples: [
        PhpExample('date("Y-m-d")', '"2024-01-15"'),
        PhpExample('date("Y-m-d H:i:s")', '"2024-01-15 10:30:00"'),
        PhpExample('date("Y년 m월 d일")', '"2024년 01월 15일"'),
        PhpExample('date("Y-m-d", \$timestamp)', '타임스탬프 포맷팅'),
      ],
      tips: 'Y: 4자리 연도, m: 월, d: 일, H: 24시간, i: 분, s: 초',
    ),
    PhpFunction(
      name: 'strtotime()',
      category: 'DateTime',
      description: '문자열을 타임스탬프로 변환합니다.',
      keywords: ['파싱', '타임스탬프', 'parse', 'timestamp'],
      examples: [
        PhpExample('strtotime("2024-01-15")', '타임스탬프 반환'),
        PhpExample('strtotime("+1 day")', '내일'),
        PhpExample('strtotime("next Monday")', '다음 월요일'),
        PhpExample('strtotime("-1 week")', '1주 전'),
      ],
      isImportant: true,
    ),
    PhpFunction(
      name: 'time() / mktime()',
      category: 'DateTime',
      description: '현재 또는 특정 시간의 타임스탬프를 반환합니다.',
      keywords: ['시간', '타임스탬프', 'time', 'timestamp'],
      examples: [
        PhpExample('time()', '현재 타임스탬프'),
        PhpExample('mktime(10, 30, 0, 1, 15, 2024)', '특정 날짜 타임스탬프'),
        PhpExample('microtime(true)', '마이크로초 포함'),
      ],
    ),
    PhpFunction(
      name: 'DateTime 클래스',
      category: 'DateTime',
      description: '객체 지향 방식의 날짜/시간 처리입니다.',
      keywords: ['객체', 'DateTime', 'OOP', '날짜'],
      examples: [
        PhpExample('new DateTime()', '현재 날짜시간'),
        PhpExample('new DateTime("2024-01-15")', '특정 날짜'),
        PhpExample('\$dt->format("Y-m-d")', '포맷팅'),
        PhpExample('\$dt->modify("+1 day")', '날짜 변경'),
        PhpExample('\$dt->diff(\$dt2)->days', '날짜 차이 (일)'),
      ],
      isImportant: true,
    ),

    // 유틸리티 함수
    PhpFunction(
      name: 'isset() / empty()',
      category: 'Utility',
      description: '변수의 존재 여부나 비어있는지 확인합니다.',
      keywords: ['존재', '비어있음', 'isset', 'empty', 'null'],
      examples: [
        PhpExample('isset(\$var)', '변수가 존재하고 null이 아님'),
        PhpExample('empty(\$var)', '비어있거나 falsy 값'),
        PhpExample('!empty(\$arr["key"])', '키가 있고 값이 있음'),
      ],
      tips: 'empty()는 0, "0", "", null, false, [] 모두 true입니다.',
      isImportant: true,
    ),
    PhpFunction(
      name: 'intval() / floatval() / strval()',
      category: 'Utility',
      description: '값을 특정 타입으로 변환합니다.',
      keywords: ['변환', '캐스팅', 'type', '타입'],
      examples: [
        PhpExample('intval("123")', '123'),
        PhpExample('intval("123abc")', '123'),
        PhpExample('floatval("3.14")', '3.14'),
        PhpExample('(int) "123"', '123 (캐스팅)'),
      ],
    ),
    PhpFunction(
      name: 'is_array() / is_string() / is_numeric()',
      category: 'Utility',
      description: '값의 타입을 확인합니다.',
      keywords: ['타입', '확인', 'type', 'check'],
      examples: [
        PhpExample('is_array([1, 2, 3])', 'true'),
        PhpExample('is_string("hello")', 'true'),
        PhpExample('is_numeric("123")', 'true'),
        PhpExample('is_null(\$var)', 'null 체크'),
        PhpExample('gettype(\$var)', '타입 문자열 반환'),
      ],
    ),
    PhpFunction(
      name: 'var_dump() / print_r()',
      category: 'Utility',
      description: '변수의 내용을 출력합니다 (디버깅용).',
      keywords: ['디버깅', '출력', 'debug', 'dump'],
      examples: [
        PhpExample('var_dump(\$var)', '타입과 값 출력'),
        PhpExample('print_r(\$arr)', '읽기 쉽게 출력'),
        PhpExample('print_r(\$arr, true)', '문자열로 반환'),
        PhpExample('error_log(print_r(\$arr, true))', '로그에 기록'),
      ],
    ),
    PhpFunction(
      name: 'preg_match()',
      category: 'Utility',
      description: '정규식 패턴 매칭을 수행합니다.',
      keywords: ['정규식', '매칭', 'regex', 'match', '패턴'],
      examples: [
        PhpExample('preg_match("/\\d+/", "abc123", \$m)', '1 (매칭됨), \$m[0] = "123"'),
        PhpExample('preg_match_all("/\\d+/", "1a2b3", \$m)', '3, \$m[0] = [1, 2, 3]'),
        PhpExample('preg_match("/^[a-z]+\$/i", "Hello")', '1 (전체 매칭)'),
      ],
    ),
    PhpFunction(
      name: 'array_walk() / array_map()',
      category: 'Utility',
      description: '배열 요소에 함수를 적용합니다.',
      keywords: ['반복', '적용', 'walk', 'map'],
      examples: [
        PhpExample('array_walk(\$arr, function(&\$v) { \$v *= 2; })', '원본 배열 수정'),
        PhpExample('array_map(fn(\$v) => \$v * 2, \$arr)', '새 배열 반환'),
      ],
      tips: 'array_walk은 원본 수정, array_map은 새 배열 반환입니다.',
    ),
    PhpFunction(
      name: 'compact() / extract()',
      category: 'Utility',
      description: '변수와 배열 간 변환을 수행합니다.',
      keywords: ['변수', '배열', 'compact', 'extract'],
      examples: [
        PhpExample('compact("name", "age")', '["name" => \$name, "age" => \$age]'),
        PhpExample('extract(["name" => "Kim", "age" => 20])', '\$name, \$age 변수 생성'),
      ],
      tips: 'extract()는 보안상 사용자 입력에 직접 사용하지 마세요.',
    ),

    // 추천
    PhpFunction(
      name: 'null 병합 연산자 (??)',
      category: '추천',
      description: 'null이면 기본값을 반환합니다. (PHP 7+)',
      keywords: ['null', '기본값', 'coalesce', '병합'],
      examples: [
        PhpExample('\$name = \$_GET["name"] ?? "Guest"', 'name이 없으면 "Guest"'),
        PhpExample('\$a ?? \$b ?? \$c', '첫 번째 non-null 값'),
        PhpExample('\$arr["key"] ?? "default"', '키가 없으면 기본값'),
      ],
      tips: 'isset() 체크를 간단하게 대체할 수 있습니다.',
      isImportant: true,
    ),
    PhpFunction(
      name: 'null 병합 할당 연산자 (??=)',
      category: '추천',
      description: 'null이면 값을 할당합니다. (PHP 7.4+)',
      keywords: ['null', '할당', 'assign', '연산자'],
      examples: [
        PhpExample('\$arr["key"] ??= "default"', 'null이면 할당'),
        PhpExample('\$name ??= "Guest"', '\$name이 null이면 "Guest" 할당'),
      ],
    ),
    PhpFunction(
      name: '화살표 함수 (fn)',
      category: '추천',
      description: '짧은 익명 함수 문법입니다. (PHP 7.4+)',
      keywords: ['화살표', '람다', 'arrow', 'function'],
      examples: [
        PhpExample('fn(\$x) => \$x * 2', '익명 함수'),
        PhpExample('array_map(fn(\$x) => \$x * 2, \$arr)', '배열 매핑'),
        PhpExample('fn(\$x, \$y) => \$x + \$y', '여러 매개변수'),
      ],
      tips: '외부 변수를 자동으로 캡처합니다 (use 불필요).',
      isImportant: true,
    ),
    PhpFunction(
      name: '스프레드 연산자 (...)',
      category: '추천',
      description: '배열을 펼치거나 가변 인자를 받습니다. (PHP 7.4+)',
      keywords: ['스프레드', '펼치기', 'spread', '가변인자'],
      examples: [
        PhpExample('[...\$arr1, ...\$arr2]', '배열 합치기'),
        PhpExample('function sum(...\$nums) { }', '가변 인자'),
        PhpExample('max(...\$numbers)', '배열을 인자로 펼치기'),
      ],
    ),
    PhpFunction(
      name: 'match 표현식',
      category: '추천',
      description: 'switch 대신 사용하는 표현식입니다. (PHP 8+)',
      keywords: ['match', 'switch', '표현식', '분기'],
      examples: [
        PhpExample('\$result = match(\$val) {\n    1 => "one",\n    2 => "two",\n    default => "other"\n};', 'match 표현식'),
        PhpExample('match(true) {\n    \$x > 0 => "positive",\n    \$x < 0 => "negative",\n    default => "zero"\n};', '조건 매칭'),
      ],
      tips: 'match는 엄격한 비교(===)를 사용합니다.',
      isImportant: true,
    ),
    PhpFunction(
      name: '명명된 인자',
      category: '추천',
      description: '함수 호출 시 매개변수 이름을 지정합니다. (PHP 8+)',
      keywords: ['명명', 'named', 'argument', '인자'],
      examples: [
        PhpExample('htmlspecialchars(\$str, double_encode: false)', '특정 인자만 지정'),
        PhpExample('array_fill(start_index: 0, count: 5, value: "x")', '순서 상관없이'),
      ],
    ),
    PhpFunction(
      name: 'Constructor Property Promotion',
      category: '추천',
      description: '생성자에서 프로퍼티를 간단히 선언합니다. (PHP 8+)',
      keywords: ['생성자', 'property', '프로퍼티', 'constructor'],
      examples: [
        PhpExample('class User {\n    public function __construct(\n        public string \$name,\n        public int \$age = 0\n    ) {}\n}', '프로퍼티 자동 선언'),
      ],
    ),
    PhpFunction(
      name: 'Enum (열거형)',
      category: '추천',
      description: '열거형 타입을 정의합니다. (PHP 8.1+)',
      keywords: ['열거형', 'enum', '상수', 'type'],
      examples: [
        PhpExample('enum Status {\n    case Pending;\n    case Active;\n    case Closed;\n}', '기본 열거형'),
        PhpExample('enum Status: string {\n    case Pending = "pending";\n    case Active = "active";\n}', 'backed 열거형'),
        PhpExample('Status::Active->value', '"active"'),
      ],
    ),
  ];

  final List<String> _categories = [
    'all', 'String', 'Array', 'File', 'JSON', 'DateTime', 'Utility', '추천'
  ];

  @override
  void initState() {
    super.initState();
    _filteredFunctions = _functions;
    _searchController.addListener(_filterFunctions);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterFunctions() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredFunctions = _functions.where((func) {
        final matchesCategory = _selectedCategory == 'all' || func.category == _selectedCategory;
        if (query.isEmpty) return matchesCategory;

        final matchesQuery = func.name.toLowerCase().contains(query) ||
            func.description.toLowerCase().contains(query) ||
            func.keywords.any((k) => k.toLowerCase().contains(query));

        return matchesCategory && matchesQuery;
      }).toList();
    });
  }

  void _copyCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('코드가 복사되었습니다'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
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
                        color: Colors.indigo.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.code, color: Colors.indigo, size: 24),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PHP 레퍼런스',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            '자주 사용하는 PHP 함수와 사용법',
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
                    hintText: '함수명 또는 기능 검색 (예: 문자열, 배열, JSON...)',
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
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(cat == 'all' ? '전체' : cat),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() => _selectedCategory = cat);
                            _filterFunctions();
                          },
                          selectedColor: Colors.indigo,
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : AppColors.textPrimary,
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
                  '${_filteredFunctions.length}개 함수',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              itemCount: _filteredFunctions.length,
              itemBuilder: (context, index) {
                final func = _filteredFunctions[index];
                return _buildFunctionCard(func);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFunctionCard(PhpFunction func) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: func.isImportant ? Colors.indigo.withValues(alpha: 0.5) : AppColors.border,
        ),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getCategoryColor(func.category).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            func.category,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: _getCategoryColor(func.category),
            ),
          ),
        ),
        title: Text(
          func.name,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          func.description,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (func.isImportant)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: Colors.indigo,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  '중요',
                  style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            const Icon(Icons.expand_more, color: AppColors.textSecondary),
          ],
        ),
        children: [
          if (func.tips != null)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lightbulb_outline, color: Colors.blue, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      func.tips!,
                      style: const TextStyle(color: Colors.blue, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ...func.examples.map((ex) => _buildExampleRow(ex)),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'String':
        return Colors.blue;
      case 'Array':
        return Colors.green;
      case 'File':
        return Colors.brown;
      case 'JSON':
        return Colors.orange;
      case 'DateTime':
        return Colors.purple;
      case 'Utility':
        return Colors.teal;
      case '추천':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildExampleRow(PhpExample example) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(
                  example.code,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '// ${example.result}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _copyCode(example.code),
            icon: const Icon(Icons.copy, size: 18),
            color: AppColors.textSecondary,
            tooltip: '복사',
          ),
        ],
      ),
    );
  }
}

class PhpFunction {
  final String name;
  final String category;
  final String description;
  final List<String> keywords;
  final List<PhpExample> examples;
  final String? tips;
  final bool isImportant;

  PhpFunction({
    required this.name,
    required this.category,
    required this.description,
    required this.keywords,
    required this.examples,
    this.tips,
    this.isImportant = false,
  });
}

class PhpExample {
  final String code;
  final String result;

  PhpExample(this.code, this.result);
}
