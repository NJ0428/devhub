import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class JavaReferenceScreen extends StatefulWidget {
  const JavaReferenceScreen({super.key});

  @override
  State<JavaReferenceScreen> createState() => _JavaReferenceScreenState();
}

class _JavaReferenceScreenState extends State<JavaReferenceScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'all';
  List<JavaMethod> _filteredMethods = [];

  final List<JavaMethod> _methods = [
    // String 메서드
    JavaMethod(
      name: 'String.length()',
      category: 'String',
      description: '문자열의 길이를 반환합니다.',
      keywords: ['문자열', '길이', 'length', 'size'],
      examples: [
        JavaExample('String str = "Hello";\nint len = str.length();', 'len = 5'),
        JavaExample('"".length()', '0 (빈 문자열)'),
      ],
      tips: '배열은 length 속성, 컬렉션은 size() 메서드를 사용합니다.',
    ),
    JavaMethod(
      name: 'String.substring()',
      category: 'String',
      description: '문자열의 일부분을 추출합니다.',
      keywords: ['부분문자열', '추출', 'substring', '자르기'],
      examples: [
        JavaExample('"Hello".substring(0, 3)', '"Hel"'),
        JavaExample('"Hello".substring(2)', '"llo" (2번 인덱스부터 끝까지)'),
      ],
      tips: '시작 인덱스는 포함, 끝 인덱스는 미포함입니다.',
    ),
    JavaMethod(
      name: 'String.split()',
      category: 'String',
      description: '구분자를 기준으로 문자열을 분리합니다.',
      keywords: ['분리', '나누기', 'split', '구분'],
      examples: [
        JavaExample('"a,b,c".split(",")', '["a", "b", "c"]'),
        JavaExample('"Hello World".split(" ")', '["Hello", "World"]'),
        JavaExample('"a,,b".split(",", -1)', '["a", "", "b"] (빈 문자열 포함)'),
      ],
      tips: '정규식을 사용할 수 있습니다. 특수문자는 이스케이프 필요.',
    ),
    JavaMethod(
      name: 'String.replace() / replaceAll()',
      category: 'String',
      description: '문자열 내 특정 문자나 패턴을 치환합니다.',
      keywords: ['치환', '교체', 'replace', '바꾸기'],
      examples: [
        JavaExample('"Hello".replace("l", "L")', '"HeLLo"'),
        JavaExample('"Hello".replaceFirst("l", "L")', '"HeLlo"'),
        JavaExample('"a1b2".replaceAll("\\\\d", "")', '"ab" (숫자 제거)'),
      ],
      tips: 'replaceAll은 정규식, replace는 리터럴 문자열을 사용합니다.',
    ),
    JavaMethod(
      name: 'String.trim()',
      category: 'String',
      description: '문자열 양 끝의 공백을 제거합니다.',
      keywords: ['공백', '제거', 'trim', '정리'],
      examples: [
        JavaExample('"  Hello  ".trim()', '"Hello"'),
        JavaExample('"  Hello  ".strip()', '"Hello" (Java 11+, 유니코드 공백 포함)'),
      ],
      tips: 'Java 11부터 strip(), stripLeading(), stripTrailing() 사용 가능.',
    ),
    JavaMethod(
      name: 'String.equals() / equalsIgnoreCase()',
      category: 'String',
      description: '두 문자열의 내용을 비교합니다.',
      keywords: ['비교', '같음', 'equals', '동등'],
      examples: [
        JavaExample('"Hello".equals("Hello")', 'true'),
        JavaExample('"Hello".equals("hello")', 'false'),
        JavaExample('"Hello".equalsIgnoreCase("hello")', 'true'),
      ],
      tips: '== 연산자는 참조 비교이므로 문자열 비교에 사용하지 마세요.',
      isImportant: true,
    ),
    JavaMethod(
      name: 'String.contains()',
      category: 'String',
      description: '문자열에 특정 문자열이 포함되어 있는지 확인합니다.',
      keywords: ['포함', '검색', 'contains', '존재'],
      examples: [
        JavaExample('"Hello World".contains("World")', 'true'),
        JavaExample('"Hello".contains("x")', 'false'),
      ],
    ),
    JavaMethod(
      name: 'String.format()',
      category: 'String',
      description: '포맷 문자열을 사용하여 문자열을 생성합니다.',
      keywords: ['포맷', '형식', 'format', '서식'],
      examples: [
        JavaExample('String.format("Hello, %s!", "World")', '"Hello, World!"'),
        JavaExample('String.format("%d + %d = %d", 1, 2, 3)', '"1 + 2 = 3"'),
        JavaExample('String.format("%.2f", 3.14159)', '"3.14"'),
        JavaExample('String.format("%05d", 42)', '"00042" (5자리, 0으로 채움)'),
      ],
      tips: '%s: 문자열, %d: 정수, %f: 실수, %n: 줄바꿈',
    ),
    JavaMethod(
      name: 'String.join()',
      category: 'String',
      description: '구분자를 사용하여 여러 문자열을 결합합니다.',
      keywords: ['결합', '합치기', 'join', '연결'],
      examples: [
        JavaExample('String.join(", ", "a", "b", "c")', '"a, b, c"'),
        JavaExample('String.join("-", list)', '리스트 요소를 -로 연결'),
      ],
    ),
    JavaMethod(
      name: 'String.valueOf()',
      category: 'String',
      description: '다양한 타입을 문자열로 변환합니다.',
      keywords: ['변환', '문자열', 'valueOf', 'toString'],
      examples: [
        JavaExample('String.valueOf(123)', '"123"'),
        JavaExample('String.valueOf(true)', '"true"'),
        JavaExample('String.valueOf(3.14)', '"3.14"'),
      ],
    ),

    // 컬렉션 메서드
    JavaMethod(
      name: 'List.add() / addAll()',
      category: 'Collection',
      description: '리스트에 요소를 추가합니다.',
      keywords: ['추가', '삽입', 'add', '넣기'],
      examples: [
        JavaExample('list.add("item")', '리스트 끝에 추가'),
        JavaExample('list.add(0, "item")', '인덱스 0에 삽입'),
        JavaExample('list.addAll(otherList)', '다른 리스트의 모든 요소 추가'),
      ],
    ),
    JavaMethod(
      name: 'List.remove() / removeIf()',
      category: 'Collection',
      description: '리스트에서 요소를 제거합니다.',
      keywords: ['제거', '삭제', 'remove', '빼기'],
      examples: [
        JavaExample('list.remove("item")', '특정 요소 제거'),
        JavaExample('list.remove(0)', '인덱스 0의 요소 제거'),
        JavaExample('list.removeIf(s -> s.isEmpty())', '조건에 맞는 요소 제거'),
        JavaExample('list.clear()', '모든 요소 제거'),
      ],
    ),
    JavaMethod(
      name: 'List.get() / set()',
      category: 'Collection',
      description: '리스트의 요소를 조회하거나 수정합니다.',
      keywords: ['조회', '수정', 'get', 'set', '접근'],
      examples: [
        JavaExample('list.get(0)', '인덱스 0의 요소 반환'),
        JavaExample('list.set(0, "new")', '인덱스 0의 요소를 "new"로 변경'),
      ],
    ),
    JavaMethod(
      name: 'Collections.sort() / List.sort()',
      category: 'Collection',
      description: '리스트를 정렬합니다.',
      keywords: ['정렬', 'sort', '순서', '오름차순', '내림차순'],
      examples: [
        JavaExample('Collections.sort(list)', '오름차순 정렬'),
        JavaExample('Collections.sort(list, Collections.reverseOrder())', '내림차순 정렬'),
        JavaExample('list.sort(Comparator.comparing(User::getName))', '객체 필드 기준 정렬'),
        JavaExample('list.sort((a, b) -> b.compareTo(a))', '람다로 내림차순'),
      ],
    ),
    JavaMethod(
      name: 'Map.put() / get() / getOrDefault()',
      category: 'Collection',
      description: 'Map에 값을 저장하거나 조회합니다.',
      keywords: ['맵', '저장', '조회', 'put', 'get', '해시맵'],
      examples: [
        JavaExample('map.put("key", "value")', '키-값 저장'),
        JavaExample('map.get("key")', '키로 값 조회 (없으면 null)'),
        JavaExample('map.getOrDefault("key", "default")', '키가 없으면 기본값 반환'),
        JavaExample('map.putIfAbsent("key", "value")', '키가 없을 때만 저장'),
      ],
    ),
    JavaMethod(
      name: 'Map.containsKey() / containsValue()',
      category: 'Collection',
      description: 'Map에 특정 키나 값이 존재하는지 확인합니다.',
      keywords: ['존재', '확인', 'contains', '검색'],
      examples: [
        JavaExample('map.containsKey("key")', '키 존재 여부'),
        JavaExample('map.containsValue("value")', '값 존재 여부'),
      ],
    ),
    JavaMethod(
      name: 'Map.keySet() / values() / entrySet()',
      category: 'Collection',
      description: 'Map의 키, 값, 엔트리를 조회합니다.',
      keywords: ['키', '값', '엔트리', 'keySet', 'values'],
      examples: [
        JavaExample('map.keySet()', '모든 키 Set 반환'),
        JavaExample('map.values()', '모든 값 Collection 반환'),
        JavaExample('for (Map.Entry<K,V> e : map.entrySet())', '키-값 쌍 순회'),
      ],
    ),

    // Stream API
    JavaMethod(
      name: 'Stream.filter()',
      category: 'Stream',
      description: '조건에 맞는 요소만 필터링합니다.',
      keywords: ['필터', '거르기', 'filter', '조건'],
      examples: [
        JavaExample('list.stream().filter(s -> s.length() > 3)', '길이가 3 초과인 요소만'),
        JavaExample('list.stream().filter(Objects::nonNull)', 'null이 아닌 요소만'),
      ],
    ),
    JavaMethod(
      name: 'Stream.map()',
      category: 'Stream',
      description: '각 요소를 변환합니다.',
      keywords: ['변환', '매핑', 'map', '변경'],
      examples: [
        JavaExample('list.stream().map(String::toUpperCase)', '대문자로 변환'),
        JavaExample('list.stream().map(s -> s.length())', '문자열 길이로 변환'),
        JavaExample('list.stream().mapToInt(Integer::parseInt)', 'int 스트림으로 변환'),
      ],
    ),
    JavaMethod(
      name: 'Stream.collect()',
      category: 'Stream',
      description: '스트림 결과를 컬렉션으로 수집합니다.',
      keywords: ['수집', '변환', 'collect', '리스트'],
      examples: [
        JavaExample('stream.collect(Collectors.toList())', 'List로 수집'),
        JavaExample('stream.collect(Collectors.toSet())', 'Set으로 수집'),
        JavaExample('stream.collect(Collectors.joining(", "))', '문자열로 결합'),
        JavaExample('stream.collect(Collectors.groupingBy(User::getCity))', '그룹핑'),
      ],
      isImportant: true,
    ),
    JavaMethod(
      name: 'Stream.reduce()',
      category: 'Stream',
      description: '요소들을 하나의 값으로 줄입니다.',
      keywords: ['축소', '합계', 'reduce', '집계'],
      examples: [
        JavaExample('list.stream().reduce("", (a, b) -> a + b)', '문자열 연결'),
        JavaExample('numbers.stream().reduce(0, Integer::sum)', '합계 계산'),
        JavaExample('numbers.stream().reduce(Math::max)', '최댓값'),
      ],
    ),
    JavaMethod(
      name: 'Stream.sorted() / distinct()',
      category: 'Stream',
      description: '스트림을 정렬하거나 중복을 제거합니다.',
      keywords: ['정렬', '중복제거', 'sorted', 'distinct'],
      examples: [
        JavaExample('stream.sorted()', '자연 순서로 정렬'),
        JavaExample('stream.sorted(Comparator.reverseOrder())', '역순 정렬'),
        JavaExample('stream.distinct()', '중복 제거'),
      ],
    ),
    JavaMethod(
      name: 'Stream.forEach()',
      category: 'Stream',
      description: '각 요소에 대해 동작을 수행합니다.',
      keywords: ['반복', '순회', 'forEach', '루프'],
      examples: [
        JavaExample('list.stream().forEach(System.out::println)', '각 요소 출력'),
        JavaExample('list.forEach(item -> process(item))', '각 요소 처리'),
      ],
    ),
    JavaMethod(
      name: 'Stream.findFirst() / findAny()',
      category: 'Stream',
      description: '스트림에서 요소를 찾습니다.',
      keywords: ['찾기', '검색', 'find', 'first'],
      examples: [
        JavaExample('stream.findFirst()', '첫 번째 요소 (Optional)'),
        JavaExample('stream.findAny()', '아무 요소나 (병렬 처리에 유리)'),
        JavaExample('stream.filter(x -> x > 5).findFirst().orElse(0)', '조건에 맞는 첫 요소'),
      ],
    ),
    JavaMethod(
      name: 'Stream.anyMatch() / allMatch() / noneMatch()',
      category: 'Stream',
      description: '조건을 만족하는 요소가 있는지 확인합니다.',
      keywords: ['매칭', '확인', 'match', '조건'],
      examples: [
        JavaExample('list.stream().anyMatch(s -> s.startsWith("A"))', '하나라도 A로 시작?'),
        JavaExample('list.stream().allMatch(s -> s.length() > 0)', '모두 길이가 0 초과?'),
        JavaExample('list.stream().noneMatch(s -> s.isEmpty())', '빈 문자열이 하나도 없음?'),
      ],
    ),
    JavaMethod(
      name: 'Stream.count() / sum() / average()',
      category: 'Stream',
      description: '스트림의 집계 연산을 수행합니다.',
      keywords: ['개수', '합계', '평균', 'count', 'sum'],
      examples: [
        JavaExample('list.stream().count()', '요소 개수'),
        JavaExample('intStream.sum()', '합계'),
        JavaExample('intStream.average().orElse(0)', '평균'),
        JavaExample('intStream.max().orElse(0)', '최댓값'),
      ],
    ),

    // Optional
    JavaMethod(
      name: 'Optional.of() / ofNullable()',
      category: 'Optional',
      description: 'Optional 객체를 생성합니다.',
      keywords: ['옵셔널', '생성', 'Optional', 'null'],
      examples: [
        JavaExample('Optional.of(value)', '값이 반드시 존재 (null이면 NPE)'),
        JavaExample('Optional.ofNullable(value)', 'null일 수 있는 값'),
        JavaExample('Optional.empty()', '빈 Optional'),
      ],
      tips: 'null이 가능하면 ofNullable, 확실하면 of를 사용하세요.',
    ),
    JavaMethod(
      name: 'Optional.orElse() / orElseGet() / orElseThrow()',
      category: 'Optional',
      description: '값이 없을 때 대체 값을 제공합니다.',
      keywords: ['기본값', '대체', 'orElse', '예외'],
      examples: [
        JavaExample('opt.orElse("default")', '값 없으면 "default"'),
        JavaExample('opt.orElseGet(() -> computeDefault())', '값 없으면 함수 호출'),
        JavaExample('opt.orElseThrow(() -> new RuntimeException())', '값 없으면 예외'),
      ],
      tips: 'orElse는 항상 평가, orElseGet은 필요할 때만 평가됩니다.',
      isImportant: true,
    ),
    JavaMethod(
      name: 'Optional.map() / flatMap()',
      category: 'Optional',
      description: 'Optional 값을 변환합니다.',
      keywords: ['변환', '매핑', 'map', 'flatMap'],
      examples: [
        JavaExample('opt.map(String::toUpperCase)', '대문자로 변환'),
        JavaExample('opt.flatMap(s -> Optional.of(s.length()))', '중첩 Optional 방지'),
      ],
    ),
    JavaMethod(
      name: 'Optional.isPresent() / isEmpty()',
      category: 'Optional',
      description: '값의 존재 여부를 확인합니다.',
      keywords: ['존재', '확인', 'isPresent', 'isEmpty'],
      examples: [
        JavaExample('opt.isPresent()', '값이 있으면 true'),
        JavaExample('opt.isEmpty()', '값이 없으면 true (Java 11+)'),
        JavaExample('opt.ifPresent(System.out::println)', '값이 있으면 출력'),
      ],
    ),

    // Date/Time API
    JavaMethod(
      name: 'LocalDate.now() / of()',
      category: 'DateTime',
      description: '날짜를 생성합니다.',
      keywords: ['날짜', '오늘', 'LocalDate', 'date'],
      examples: [
        JavaExample('LocalDate.now()', '오늘 날짜'),
        JavaExample('LocalDate.of(2024, 1, 15)', '2024년 1월 15일'),
        JavaExample('LocalDate.parse("2024-01-15")', '문자열에서 파싱'),
      ],
    ),
    JavaMethod(
      name: 'LocalDateTime.now()',
      category: 'DateTime',
      description: '날짜와 시간을 생성합니다.',
      keywords: ['날짜시간', '현재', 'LocalDateTime', 'datetime'],
      examples: [
        JavaExample('LocalDateTime.now()', '현재 날짜시간'),
        JavaExample('LocalDateTime.of(2024, 1, 15, 10, 30)', '특정 날짜시간'),
        JavaExample('localDate.atTime(10, 30)', '날짜에 시간 추가'),
      ],
    ),
    JavaMethod(
      name: 'DateTimeFormatter',
      category: 'DateTime',
      description: '날짜/시간을 포맷팅하거나 파싱합니다.',
      keywords: ['포맷', '형식', 'format', 'parse', '날짜형식'],
      examples: [
        JavaExample('DateTimeFormatter.ofPattern("yyyy-MM-dd")', '날짜 포맷터 생성'),
        JavaExample('localDate.format(formatter)', '날짜를 문자열로'),
        JavaExample('LocalDate.parse("2024-01-15", formatter)', '문자열을 날짜로'),
      ],
      tips: 'yyyy: 연도, MM: 월, dd: 일, HH: 시, mm: 분, ss: 초',
    ),
    JavaMethod(
      name: 'Period / Duration',
      category: 'DateTime',
      description: '날짜/시간 간의 차이를 계산합니다.',
      keywords: ['기간', '차이', 'Period', 'Duration', '경과'],
      examples: [
        JavaExample('Period.between(date1, date2)', '날짜 간 차이 (년, 월, 일)'),
        JavaExample('Duration.between(time1, time2)', '시간 간 차이'),
        JavaExample('ChronoUnit.DAYS.between(date1, date2)', '일 수 차이'),
      ],
    ),
    JavaMethod(
      name: 'LocalDate.plusDays() / minusDays()',
      category: 'DateTime',
      description: '날짜를 더하거나 뺍니다.',
      keywords: ['더하기', '빼기', 'plus', 'minus', '날짜계산'],
      examples: [
        JavaExample('localDate.plusDays(7)', '7일 후'),
        JavaExample('localDate.minusMonths(1)', '1개월 전'),
        JavaExample('localDate.plusYears(1)', '1년 후'),
      ],
    ),

    // 파일 I/O
    JavaMethod(
      name: 'Files.readString() / readAllLines()',
      category: 'File',
      description: '파일 내용을 읽습니다.',
      keywords: ['파일', '읽기', 'read', 'file'],
      examples: [
        JavaExample('Files.readString(Path.of("file.txt"))', '파일 전체를 문자열로 (Java 11+)'),
        JavaExample('Files.readAllLines(Path.of("file.txt"))', '파일을 줄 단위로 List로'),
        JavaExample('Files.lines(path)', '파일을 Stream으로'),
      ],
    ),
    JavaMethod(
      name: 'Files.writeString() / write()',
      category: 'File',
      description: '파일에 내용을 씁니다.',
      keywords: ['파일', '쓰기', 'write', 'file'],
      examples: [
        JavaExample('Files.writeString(path, "content")', '문자열을 파일에 (Java 11+)'),
        JavaExample('Files.write(path, lines)', '줄 리스트를 파일에'),
        JavaExample('Files.write(path, data, StandardOpenOption.APPEND)', '파일에 추가'),
      ],
    ),
    JavaMethod(
      name: 'Files.exists() / isDirectory()',
      category: 'File',
      description: '파일이나 디렉토리의 존재 여부를 확인합니다.',
      keywords: ['존재', '확인', 'exists', '파일확인'],
      examples: [
        JavaExample('Files.exists(path)', '파일 존재 여부'),
        JavaExample('Files.isDirectory(path)', '디렉토리인지 확인'),
        JavaExample('Files.isReadable(path)', '읽기 가능한지'),
      ],
    ),
    JavaMethod(
      name: 'Files.createDirectory() / delete()',
      category: 'File',
      description: '디렉토리를 생성하거나 파일을 삭제합니다.',
      keywords: ['생성', '삭제', 'create', 'delete', '디렉토리'],
      examples: [
        JavaExample('Files.createDirectory(path)', '디렉토리 생성'),
        JavaExample('Files.createDirectories(path)', '중간 디렉토리 포함 생성'),
        JavaExample('Files.delete(path)', '파일/디렉토리 삭제'),
        JavaExample('Files.deleteIfExists(path)', '존재하면 삭제'),
      ],
    ),

    // 유틸리티
    JavaMethod(
      name: 'Arrays.asList() / List.of()',
      category: 'Utility',
      description: '배열이나 값들로 리스트를 생성합니다.',
      keywords: ['배열', '리스트', 'asList', 'of'],
      examples: [
        JavaExample('Arrays.asList("a", "b", "c")', '고정 크기 리스트 (수정 가능)'),
        JavaExample('List.of("a", "b", "c")', '불변 리스트 (Java 9+)'),
        JavaExample('new ArrayList<>(Arrays.asList(...))', '수정 가능한 리스트'),
      ],
      tips: 'List.of()는 불변이므로 add/remove 불가능합니다.',
    ),
    JavaMethod(
      name: 'Objects.equals() / requireNonNull()',
      category: 'Utility',
      description: 'null-safe 비교 및 검증을 수행합니다.',
      keywords: ['null', '비교', 'equals', '검증'],
      examples: [
        JavaExample('Objects.equals(a, b)', 'null-safe 비교'),
        JavaExample('Objects.requireNonNull(obj, "msg")', 'null이면 NPE 발생'),
        JavaExample('Objects.isNull(obj) / nonNull(obj)', 'null 체크'),
      ],
    ),
    JavaMethod(
      name: 'Integer.parseInt() / valueOf()',
      category: 'Utility',
      description: '문자열을 숫자로 변환합니다.',
      keywords: ['변환', '파싱', 'parseInt', '숫자'],
      examples: [
        JavaExample('Integer.parseInt("123")', '문자열을 int로'),
        JavaExample('Integer.valueOf("123")', '문자열을 Integer로'),
        JavaExample('Double.parseDouble("3.14")', '문자열을 double로'),
      ],
      tips: 'parseInt는 기본형, valueOf는 래퍼 클래스를 반환합니다.',
    ),
    JavaMethod(
      name: 'Math.max() / min() / abs()',
      category: 'Utility',
      description: '수학 연산을 수행합니다.',
      keywords: ['수학', '최대', '최소', '절대값', 'Math'],
      examples: [
        JavaExample('Math.max(a, b)', '둘 중 큰 값'),
        JavaExample('Math.min(a, b)', '둘 중 작은 값'),
        JavaExample('Math.abs(-5)', '절대값 (5)'),
        JavaExample('Math.pow(2, 3)', '거듭제곱 (8.0)'),
        JavaExample('Math.sqrt(16)', '제곱근 (4.0)'),
        JavaExample('Math.round(3.7)', '반올림 (4)'),
      ],
    ),
    JavaMethod(
      name: 'System.currentTimeMillis()',
      category: 'Utility',
      description: '현재 시간을 밀리초로 반환합니다.',
      keywords: ['시간', '타임스탬프', 'time', 'millis'],
      examples: [
        JavaExample('System.currentTimeMillis()', '현재 시간 (밀리초)'),
        JavaExample('System.nanoTime()', '나노초 (성능 측정용)'),
      ],
      tips: '성능 측정에는 nanoTime()이 더 정확합니다.',
    ),
    JavaMethod(
      name: 'Arrays.sort() / Arrays.binarySearch()',
      category: 'Utility',
      description: '배열을 정렬하거나 검색합니다.',
      keywords: ['배열', '정렬', '검색', 'sort', 'search'],
      examples: [
        JavaExample('Arrays.sort(arr)', '배열 오름차순 정렬'),
        JavaExample('Arrays.sort(arr, Collections.reverseOrder())', '내림차순 정렬'),
        JavaExample('Arrays.binarySearch(arr, key)', '이진 검색 (정렬된 배열)'),
      ],
      tips: 'binarySearch는 정렬된 배열에서만 사용하세요.',
    ),
    JavaMethod(
      name: 'StringBuilder',
      category: 'Utility',
      description: '문자열을 효율적으로 조합합니다.',
      keywords: ['문자열', '빌더', 'StringBuilder', '연결'],
      examples: [
        JavaExample('new StringBuilder().append("a").append("b").toString()', '"ab"'),
        JavaExample('sb.insert(0, "prefix")', '앞에 삽입'),
        JavaExample('sb.reverse()', '문자열 뒤집기'),
      ],
      tips: '반복문에서 문자열 연결시 + 대신 StringBuilder 사용하세요.',
      isImportant: true,
    ),

    // 추천
    JavaMethod(
      name: 'try-with-resources',
      category: '추천',
      description: '리소스를 자동으로 닫습니다.',
      keywords: ['자원', '닫기', 'try', 'close', '리소스'],
      examples: [
        JavaExample('try (FileReader fr = new FileReader("file.txt")) {\n    // 사용\n}', '자동으로 close() 호출'),
        JavaExample('try (var is = new FileInputStream(f);\n     var os = new FileOutputStream(f2)) {\n}', '여러 리소스'),
      ],
      tips: 'AutoCloseable 인터페이스를 구현한 모든 객체에 사용 가능합니다.',
      isImportant: true,
    ),
    JavaMethod(
      name: 'var (지역 변수 타입 추론)',
      category: '추천',
      description: '지역 변수의 타입을 자동 추론합니다. (Java 10+)',
      keywords: ['var', '타입추론', '변수', 'local'],
      examples: [
        JavaExample('var list = new ArrayList<String>()', 'ArrayList<String>로 추론'),
        JavaExample('var map = Map.of("a", 1)', 'Map<String, Integer>로 추론'),
        JavaExample('for (var item : list) { }', '향상된 for문에서 사용'),
      ],
      tips: '필드, 메서드 파라미터, 반환 타입에는 사용 불가.',
    ),
    JavaMethod(
      name: 'record (레코드 클래스)',
      category: '추천',
      description: '불변 데이터 클래스를 간단히 정의합니다. (Java 14+)',
      keywords: ['record', '레코드', 'DTO', '불변'],
      examples: [
        JavaExample('record Point(int x, int y) {}', 'getter, equals, hashCode, toString 자동 생성'),
        JavaExample('var p = new Point(1, 2);\np.x();', 'getter는 필드명과 동일'),
      ],
      tips: 'DTO, 값 객체에 적합합니다. 모든 필드가 final입니다.',
    ),
    JavaMethod(
      name: 'switch 표현식',
      category: '추천',
      description: 'switch문을 표현식으로 사용합니다. (Java 14+)',
      keywords: ['switch', '표현식', 'arrow', '화살표'],
      examples: [
        JavaExample('int result = switch (day) {\n    case MONDAY -> 1;\n    case TUESDAY -> 2;\n    default -> 0;\n};', '화살표 문법'),
        JavaExample('String s = switch (num) {\n    case 1, 2 -> "소수";\n    default -> "기타";\n};', '여러 케이스 매칭'),
      ],
    ),
    JavaMethod(
      name: 'Text Block (텍스트 블록)',
      category: '추천',
      description: '여러 줄 문자열을 간편하게 작성합니다. (Java 15+)',
      keywords: ['텍스트', '블록', 'multiline', '여러줄'],
      examples: [
        JavaExample('String json = """\n    {\n        "name": "test"\n    }\n    """;', '여러 줄 JSON'),
        JavaExample('String sql = """\n    SELECT *\n    FROM users\n    WHERE id = 1\n    """;', '여러 줄 SQL'),
      ],
      tips: '들여쓰기는 닫는 """의 위치를 기준으로 정리됩니다.',
    ),
  ];

  final List<String> _categories = [
    'all', 'String', 'Collection', 'Stream', 'Optional', 'DateTime', 'File', 'Utility', '추천'
  ];

  @override
  void initState() {
    super.initState();
    _filteredMethods = _methods;
    _searchController.addListener(_filterMethods);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterMethods() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredMethods = _methods.where((method) {
        final matchesCategory = _selectedCategory == 'all' || method.category == _selectedCategory;
        if (query.isEmpty) return matchesCategory;

        final matchesQuery = method.name.toLowerCase().contains(query) ||
            method.description.toLowerCase().contains(query) ||
            method.keywords.any((k) => k.toLowerCase().contains(query));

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
                        color: Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.coffee, color: Colors.orange, size: 24),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Java 레퍼런스',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            '자주 사용하는 Java 메서드와 사용법',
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
                    hintText: '메서드명 또는 기능 검색 (예: 문자열, 정렬, Stream...)',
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
                            _filterMethods();
                          },
                          selectedColor: Colors.orange,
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
                  '${_filteredMethods.length}개 메서드',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              itemCount: _filteredMethods.length,
              itemBuilder: (context, index) {
                final method = _filteredMethods[index];
                return _buildMethodCard(method);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMethodCard(JavaMethod method) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: method.isImportant ? Colors.orange.withValues(alpha: 0.5) : AppColors.border,
        ),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getCategoryColor(method.category).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            method.category,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: _getCategoryColor(method.category),
            ),
          ),
        ),
        title: Text(
          method.name,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          method.description,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (method.isImportant)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: Colors.orange,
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
          if (method.tips != null)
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
                      method.tips!,
                      style: const TextStyle(color: Colors.blue, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ...method.examples.map((ex) => _buildExampleRow(ex)),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'String':
        return Colors.blue;
      case 'Collection':
        return Colors.green;
      case 'Stream':
        return Colors.purple;
      case 'Optional':
        return Colors.teal;
      case 'DateTime':
        return Colors.indigo;
      case 'File':
        return Colors.brown;
      case 'Utility':
        return Colors.orange;
      case '추천':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildExampleRow(JavaExample example) {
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

class JavaMethod {
  final String name;
  final String category;
  final String description;
  final List<String> keywords;
  final List<JavaExample> examples;
  final String? tips;
  final bool isImportant;

  JavaMethod({
    required this.name,
    required this.category,
    required this.description,
    required this.keywords,
    required this.examples,
    this.tips,
    this.isImportant = false,
  });
}

class JavaExample {
  final String code;
  final String result;

  JavaExample(this.code, this.result);
}
