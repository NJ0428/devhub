import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class SpringBootReferenceScreen extends StatefulWidget {
  const SpringBootReferenceScreen({super.key});

  @override
  State<SpringBootReferenceScreen> createState() => _SpringBootReferenceScreenState();
}

class _SpringBootReferenceScreenState extends State<SpringBootReferenceScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'all';
  List<SpringBootItem> _filteredItems = [];

  final List<SpringBootItem> _items = [
    // Core 어노테이션
    SpringBootItem(
      name: '@SpringBootApplication',
      category: 'Core',
      description: '스프링 부트 애플리케이션의 시작점을 정의합니다.',
      keywords: ['시작', '메인', 'main', 'application', '부트'],
      examples: [
        SpringBootExample(
          '@SpringBootApplication\npublic class MyApplication {\n    public static void main(String[] args) {\n        SpringApplication.run(MyApplication.class, args);\n    }\n}',
          '기본 애플리케이션 클래스',
        ),
      ],
      tips: '@Configuration + @EnableAutoConfiguration + @ComponentScan의 조합입니다.',
      isImportant: true,
    ),
    SpringBootItem(
      name: '@Component',
      category: 'Core',
      description: '스프링 빈으로 등록할 클래스를 표시합니다.',
      keywords: ['빈', 'bean', '컴포넌트', '등록'],
      examples: [
        SpringBootExample('@Component\npublic class MyComponent {\n    // 스프링이 관리하는 빈\n}', '기본 컴포넌트'),
        SpringBootExample('@Component("customName")\npublic class MyComponent { }', '빈 이름 지정'),
      ],
      tips: '@Service, @Repository, @Controller는 @Component의 특수화입니다.',
    ),
    SpringBootItem(
      name: '@Service',
      category: 'Core',
      description: '비즈니스 로직을 처리하는 서비스 클래스를 표시합니다.',
      keywords: ['서비스', 'service', '비즈니스', '로직'],
      examples: [
        SpringBootExample('@Service\npublic class UserService {\n    public User findById(Long id) {\n        // 비즈니스 로직\n    }\n}', '서비스 클래스'),
      ],
    ),
    SpringBootItem(
      name: '@Repository',
      category: 'Core',
      description: '데이터 접근 계층(DAO)을 표시합니다.',
      keywords: ['저장소', 'repository', 'DAO', '데이터'],
      examples: [
        SpringBootExample('@Repository\npublic class UserRepository {\n    // 데이터베이스 접근 로직\n}', '리포지토리 클래스'),
      ],
      tips: '데이터베이스 예외를 스프링의 DataAccessException으로 변환합니다.',
    ),
    SpringBootItem(
      name: '@Autowired',
      category: 'Core',
      description: '의존성을 자동으로 주입합니다.',
      keywords: ['주입', 'injection', 'DI', '의존성'],
      examples: [
        SpringBootExample('@Autowired\nprivate UserService userService;', '필드 주입 (비권장)'),
        SpringBootExample('private final UserService userService;\n\n@Autowired\npublic UserController(UserService userService) {\n    this.userService = userService;\n}', '생성자 주입 (권장)'),
        SpringBootExample('private final UserService userService;\n\npublic UserController(UserService userService) {\n    this.userService = userService;\n}', '생성자가 1개면 @Autowired 생략 가능'),
      ],
      tips: '생성자 주입을 권장합니다. 테스트와 불변성에 유리합니다.',
      isImportant: true,
    ),
    SpringBootItem(
      name: '@Configuration',
      category: 'Core',
      description: '설정 클래스임을 표시합니다.',
      keywords: ['설정', 'config', '구성', '빈설정'],
      examples: [
        SpringBootExample('@Configuration\npublic class AppConfig {\n    @Bean\n    public RestTemplate restTemplate() {\n        return new RestTemplate();\n    }\n}', '설정 클래스'),
      ],
    ),
    SpringBootItem(
      name: '@Bean',
      category: 'Core',
      description: '메서드의 반환값을 스프링 빈으로 등록합니다.',
      keywords: ['빈', 'bean', '등록', '메서드'],
      examples: [
        SpringBootExample('@Bean\npublic ObjectMapper objectMapper() {\n    return new ObjectMapper();\n}', '빈 등록'),
        SpringBootExample('@Bean(name = "customMapper")\npublic ObjectMapper objectMapper() { }', '빈 이름 지정'),
        SpringBootExample('@Bean(initMethod = "init", destroyMethod = "cleanup")\npublic MyBean myBean() { }', '초기화/소멸 메서드'),
      ],
    ),
    SpringBootItem(
      name: '@Value',
      category: 'Core',
      description: '프로퍼티 값을 주입합니다.',
      keywords: ['프로퍼티', 'property', '설정값', '환경변수'],
      examples: [
        SpringBootExample('@Value("\${app.name}")\nprivate String appName;', '프로퍼티 주입'),
        SpringBootExample('@Value("\${app.timeout:30}")\nprivate int timeout;', '기본값 설정'),
        SpringBootExample('@Value("#{systemProperties[\'user.name\']}")\nprivate String userName;', 'SpEL 표현식'),
      ],
    ),
    SpringBootItem(
      name: '@ConfigurationProperties',
      category: 'Core',
      description: '프로퍼티를 클래스에 바인딩합니다.',
      keywords: ['프로퍼티', 'property', '바인딩', '설정'],
      examples: [
        SpringBootExample('@ConfigurationProperties(prefix = "app")\npublic class AppProperties {\n    private String name;\n    private int timeout;\n    // getters, setters\n}', '프로퍼티 클래스'),
        SpringBootExample('# application.yml\napp:\n  name: MyApp\n  timeout: 30', 'YAML 설정'),
      ],
      tips: '@EnableConfigurationProperties로 활성화하거나 @Component를 추가하세요.',
    ),
    SpringBootItem(
      name: '@Profile',
      category: 'Core',
      description: '특정 프로파일에서만 빈을 활성화합니다.',
      keywords: ['프로파일', 'profile', '환경', 'dev', 'prod'],
      examples: [
        SpringBootExample('@Profile("dev")\n@Component\npublic class DevDataLoader { }', '개발 환경에서만 활성화'),
        SpringBootExample('@Profile("!prod")\n@Component\npublic class TestComponent { }', '프로덕션 아닐 때 활성화'),
        SpringBootExample('@Profile({"dev", "test"})\npublic class Config { }', '여러 프로파일'),
      ],
    ),

    // Web 어노테이션
    SpringBootItem(
      name: '@RestController',
      category: 'Web',
      description: 'REST API 컨트롤러를 정의합니다.',
      keywords: ['컨트롤러', 'controller', 'REST', 'API'],
      examples: [
        SpringBootExample('@RestController\n@RequestMapping("/api/users")\npublic class UserController {\n    @GetMapping("/{id}")\n    public User getUser(@PathVariable Long id) {\n        return userService.findById(id);\n    }\n}', 'REST 컨트롤러'),
      ],
      tips: '@Controller + @ResponseBody의 조합입니다.',
      isImportant: true,
    ),
    SpringBootItem(
      name: '@Controller',
      category: 'Web',
      description: 'MVC 컨트롤러를 정의합니다 (뷰 반환).',
      keywords: ['컨트롤러', 'controller', 'MVC', '뷰'],
      examples: [
        SpringBootExample('@Controller\npublic class HomeController {\n    @GetMapping("/")\n    public String home(Model model) {\n        model.addAttribute("message", "Hello");\n        return "home"; // home.html 반환\n    }\n}', 'MVC 컨트롤러'),
      ],
    ),
    SpringBootItem(
      name: '@RequestMapping',
      category: 'Web',
      description: 'URL 매핑을 정의합니다.',
      keywords: ['매핑', 'mapping', 'URL', '경로'],
      examples: [
        SpringBootExample('@RequestMapping("/api")\npublic class ApiController { }', '클래스 레벨 매핑'),
        SpringBootExample('@RequestMapping(value = "/users", method = RequestMethod.GET)\npublic List<User> getUsers() { }', '메서드 지정'),
        SpringBootExample('@RequestMapping(value = "/data", produces = "application/json")\npublic Data getData() { }', '응답 타입 지정'),
      ],
    ),
    SpringBootItem(
      name: '@GetMapping / @PostMapping',
      category: 'Web',
      description: 'HTTP 메서드별 매핑을 정의합니다.',
      keywords: ['GET', 'POST', 'PUT', 'DELETE', 'HTTP'],
      examples: [
        SpringBootExample('@GetMapping("/users")\npublic List<User> getUsers() { }', 'GET 요청'),
        SpringBootExample('@PostMapping("/users")\npublic User createUser(@RequestBody User user) { }', 'POST 요청'),
        SpringBootExample('@PutMapping("/users/{id}")\npublic User updateUser(@PathVariable Long id, @RequestBody User user) { }', 'PUT 요청'),
        SpringBootExample('@DeleteMapping("/users/{id}")\npublic void deleteUser(@PathVariable Long id) { }', 'DELETE 요청'),
        SpringBootExample('@PatchMapping("/users/{id}")\npublic User patchUser(@PathVariable Long id, @RequestBody Map<String, Object> updates) { }', 'PATCH 요청'),
      ],
      isImportant: true,
    ),
    SpringBootItem(
      name: '@PathVariable',
      category: 'Web',
      description: 'URL 경로 변수를 바인딩합니다.',
      keywords: ['경로', 'path', '변수', 'URL'],
      examples: [
        SpringBootExample('@GetMapping("/users/{id}")\npublic User getUser(@PathVariable Long id) { }', '기본 사용'),
        SpringBootExample('@GetMapping("/users/{userId}/orders/{orderId}")\npublic Order getOrder(\n    @PathVariable Long userId,\n    @PathVariable Long orderId) { }', '여러 변수'),
        SpringBootExample('@GetMapping("/users/{id}")\npublic User getUser(@PathVariable("id") Long userId) { }', '변수명 지정'),
      ],
    ),
    SpringBootItem(
      name: '@RequestParam',
      category: 'Web',
      description: '쿼리 파라미터를 바인딩합니다.',
      keywords: ['파라미터', 'param', '쿼리', 'query'],
      examples: [
        SpringBootExample('@GetMapping("/search")\npublic List<User> search(@RequestParam String keyword) { }', '필수 파라미터'),
        SpringBootExample('@GetMapping("/search")\npublic List<User> search(\n    @RequestParam(required = false) String keyword,\n    @RequestParam(defaultValue = "10") int size) { }', '선택적 파라미터'),
        SpringBootExample('@GetMapping("/filter")\npublic List<User> filter(@RequestParam Map<String, String> params) { }', '모든 파라미터'),
      ],
    ),
    SpringBootItem(
      name: '@RequestBody',
      category: 'Web',
      description: '요청 본문을 객체로 바인딩합니다.',
      keywords: ['바디', 'body', 'JSON', '요청'],
      examples: [
        SpringBootExample('@PostMapping("/users")\npublic User createUser(@RequestBody User user) { }', 'JSON -> 객체'),
        SpringBootExample('@PostMapping("/users")\npublic User createUser(@RequestBody @Valid User user) { }', '유효성 검증 포함'),
      ],
      isImportant: true,
    ),
    SpringBootItem(
      name: '@ResponseBody',
      category: 'Web',
      description: '반환값을 HTTP 응답 본문으로 직렬화합니다.',
      keywords: ['응답', 'response', 'JSON', '반환'],
      examples: [
        SpringBootExample('@Controller\npublic class ApiController {\n    @GetMapping("/api/data")\n    @ResponseBody\n    public Data getData() {\n        return new Data();\n    }\n}', '객체 -> JSON'),
      ],
      tips: '@RestController를 사용하면 자동 적용됩니다.',
    ),
    SpringBootItem(
      name: '@ResponseStatus',
      category: 'Web',
      description: 'HTTP 응답 상태 코드를 지정합니다.',
      keywords: ['상태코드', 'status', 'HTTP', '응답'],
      examples: [
        SpringBootExample('@PostMapping("/users")\n@ResponseStatus(HttpStatus.CREATED)\npublic User createUser(@RequestBody User user) { }', '201 반환'),
        SpringBootExample('@ResponseStatus(HttpStatus.NOT_FOUND)\npublic class ResourceNotFoundException extends RuntimeException { }', '예외에 상태코드 지정'),
      ],
    ),
    SpringBootItem(
      name: '@ExceptionHandler',
      category: 'Web',
      description: '예외 처리 메서드를 정의합니다.',
      keywords: ['예외', 'exception', '에러', '처리'],
      examples: [
        SpringBootExample('@ExceptionHandler(ResourceNotFoundException.class)\npublic ResponseEntity<ErrorResponse> handleNotFound(ResourceNotFoundException ex) {\n    return ResponseEntity.status(HttpStatus.NOT_FOUND)\n        .body(new ErrorResponse(ex.getMessage()));\n}', '예외 처리'),
      ],
    ),
    SpringBootItem(
      name: '@ControllerAdvice',
      category: 'Web',
      description: '전역 예외 처리기를 정의합니다.',
      keywords: ['전역', 'global', '예외', 'advice'],
      examples: [
        SpringBootExample('@RestControllerAdvice\npublic class GlobalExceptionHandler {\n    @ExceptionHandler(Exception.class)\n    public ResponseEntity<ErrorResponse> handleAll(Exception ex) {\n        return ResponseEntity.status(500)\n            .body(new ErrorResponse(ex.getMessage()));\n    }\n}', '전역 예외 처리'),
      ],
      isImportant: true,
    ),
    SpringBootItem(
      name: '@CrossOrigin',
      category: 'Web',
      description: 'CORS를 설정합니다.',
      keywords: ['CORS', '크로스오리진', '도메인', '허용'],
      examples: [
        SpringBootExample('@CrossOrigin(origins = "http://localhost:3000")\n@RestController\npublic class ApiController { }', '특정 오리진 허용'),
        SpringBootExample('@CrossOrigin(origins = "*", maxAge = 3600)\n@GetMapping("/data")\npublic Data getData() { }', '메서드 레벨'),
      ],
    ),

    // JPA 어노테이션
    SpringBootItem(
      name: '@Entity',
      category: 'JPA',
      description: 'JPA 엔티티 클래스를 정의합니다.',
      keywords: ['엔티티', 'entity', '테이블', 'ORM'],
      examples: [
        SpringBootExample('@Entity\n@Table(name = "users")\npublic class User {\n    @Id\n    @GeneratedValue(strategy = GenerationType.IDENTITY)\n    private Long id;\n    \n    private String name;\n}', '엔티티 클래스'),
      ],
      isImportant: true,
    ),
    SpringBootItem(
      name: '@Id / @GeneratedValue',
      category: 'JPA',
      description: '기본키와 생성 전략을 정의합니다.',
      keywords: ['기본키', 'primary key', 'ID', '자동생성'],
      examples: [
        SpringBootExample('@Id\n@GeneratedValue(strategy = GenerationType.IDENTITY)\nprivate Long id;', 'AUTO_INCREMENT'),
        SpringBootExample('@Id\n@GeneratedValue(strategy = GenerationType.UUID)\nprivate UUID id;', 'UUID 생성'),
        SpringBootExample('@Id\n@GeneratedValue(strategy = GenerationType.SEQUENCE)\nprivate Long id;', '시퀀스 사용'),
      ],
    ),
    SpringBootItem(
      name: '@Column',
      category: 'JPA',
      description: '컬럼 매핑을 정의합니다.',
      keywords: ['컬럼', 'column', '필드', '매핑'],
      examples: [
        SpringBootExample('@Column(name = "user_name", nullable = false, length = 100)\nprivate String name;', '컬럼 설정'),
        SpringBootExample('@Column(unique = true)\nprivate String email;', '유니크 제약'),
        SpringBootExample('@Column(columnDefinition = "TEXT")\nprivate String content;', '컬럼 타입 지정'),
      ],
    ),
    SpringBootItem(
      name: '@OneToMany / @ManyToOne',
      category: 'JPA',
      description: '1:N 관계를 매핑합니다.',
      keywords: ['관계', 'relation', '일대다', '다대일'],
      examples: [
        SpringBootExample('@Entity\npublic class User {\n    @OneToMany(mappedBy = "user")\n    private List<Order> orders;\n}\n\n@Entity\npublic class Order {\n    @ManyToOne\n    @JoinColumn(name = "user_id")\n    private User user;\n}', '양방향 관계'),
        SpringBootExample('@OneToMany(cascade = CascadeType.ALL, orphanRemoval = true)\nprivate List<Order> orders;', '영속성 전이'),
      ],
      isImportant: true,
    ),
    SpringBootItem(
      name: '@ManyToMany',
      category: 'JPA',
      description: 'N:M 관계를 매핑합니다.',
      keywords: ['관계', 'relation', '다대다'],
      examples: [
        SpringBootExample('@ManyToMany\n@JoinTable(\n    name = "user_roles",\n    joinColumns = @JoinColumn(name = "user_id"),\n    inverseJoinColumns = @JoinColumn(name = "role_id")\n)\nprivate Set<Role> roles;', 'N:M 관계'),
      ],
      tips: '중간 테이블에 추가 컬럼이 필요하면 별도 엔티티로 분리하세요.',
    ),
    SpringBootItem(
      name: '@Query',
      category: 'JPA',
      description: 'JPQL 또는 네이티브 쿼리를 정의합니다.',
      keywords: ['쿼리', 'query', 'JPQL', 'SQL'],
      examples: [
        SpringBootExample('@Query("SELECT u FROM User u WHERE u.email = :email")\nOptional<User> findByEmail(@Param("email") String email);', 'JPQL'),
        SpringBootExample('@Query(value = "SELECT * FROM users WHERE email = ?1", nativeQuery = true)\nUser findByEmailNative(String email);', '네이티브 쿼리'),
        SpringBootExample('@Modifying\n@Query("UPDATE User u SET u.name = :name WHERE u.id = :id")\nint updateName(@Param("id") Long id, @Param("name") String name);', '수정 쿼리'),
      ],
      isImportant: true,
    ),
    SpringBootItem(
      name: '@Transactional',
      category: 'JPA',
      description: '트랜잭션을 관리합니다.',
      keywords: ['트랜잭션', 'transaction', '롤백', 'commit'],
      examples: [
        SpringBootExample('@Transactional\npublic void updateUser(User user) {\n    // 메서드 끝에 자동 커밋\n}', '기본 트랜잭션'),
        SpringBootExample('@Transactional(readOnly = true)\npublic List<User> findAll() { }', '읽기 전용'),
        SpringBootExample('@Transactional(rollbackFor = Exception.class)\npublic void process() { }', '예외시 롤백'),
        SpringBootExample('@Transactional(propagation = Propagation.REQUIRES_NEW)\npublic void separate() { }', '새 트랜잭션'),
      ],
      isImportant: true,
    ),
    SpringBootItem(
      name: 'JpaRepository',
      category: 'JPA',
      description: 'JPA 기본 CRUD 메서드를 제공합니다.',
      keywords: ['리포지토리', 'repository', 'CRUD', '인터페이스'],
      examples: [
        SpringBootExample('public interface UserRepository extends JpaRepository<User, Long> {\n    List<User> findByName(String name);\n    Optional<User> findByEmail(String email);\n    List<User> findByAgeGreaterThan(int age);\n    List<User> findByNameContaining(String keyword);\n}', '쿼리 메서드'),
        SpringBootExample('// 사용 예시\nuserRepository.save(user);\nuserRepository.findById(id);\nuserRepository.findAll();\nuserRepository.delete(user);', '기본 CRUD'),
      ],
      isImportant: true,
    ),

    // Validation 어노테이션
    SpringBootItem(
      name: '@Valid / @Validated',
      category: 'Validation',
      description: '유효성 검증을 활성화합니다.',
      keywords: ['검증', 'validation', '유효성', '체크'],
      examples: [
        SpringBootExample('@PostMapping("/users")\npublic User createUser(@Valid @RequestBody User user) { }', '요청 본문 검증'),
        SpringBootExample('@GetMapping("/search")\npublic List<User> search(@Valid SearchRequest request) { }', '파라미터 검증'),
      ],
    ),
    SpringBootItem(
      name: '@NotNull / @NotEmpty / @NotBlank',
      category: 'Validation',
      description: 'null, 빈 값 검증을 수행합니다.',
      keywords: ['필수', 'required', '널', 'null'],
      examples: [
        SpringBootExample('@NotNull\nprivate String name;', 'null 불가'),
        SpringBootExample('@NotEmpty\nprivate String name;', 'null, 빈 문자열 불가'),
        SpringBootExample('@NotBlank\nprivate String name;', 'null, 빈 문자열, 공백만 불가'),
      ],
      tips: 'String은 @NotBlank, Collection은 @NotEmpty를 권장합니다.',
      isImportant: true,
    ),
    SpringBootItem(
      name: '@Size / @Min / @Max',
      category: 'Validation',
      description: '크기나 값의 범위를 검증합니다.',
      keywords: ['크기', 'size', '범위', 'range'],
      examples: [
        SpringBootExample('@Size(min = 2, max = 50)\nprivate String name;', '문자열 길이'),
        SpringBootExample('@Min(0) @Max(100)\nprivate int age;', '숫자 범위'),
        SpringBootExample('@Size(max = 10)\nprivate List<String> tags;', '컬렉션 크기'),
      ],
    ),
    SpringBootItem(
      name: '@Email / @Pattern',
      category: 'Validation',
      description: '형식 검증을 수행합니다.',
      keywords: ['이메일', 'email', '패턴', 'pattern'],
      examples: [
        SpringBootExample('@Email\nprivate String email;', '이메일 형식'),
        SpringBootExample('@Pattern(regexp = "^[0-9]{3}-[0-9]{4}-[0-9]{4}\$")\nprivate String phone;', '전화번호 패턴'),
      ],
    ),

    // 설정
    SpringBootItem(
      name: 'application.yml 기본 설정',
      category: '설정',
      description: '주요 설정 예시입니다.',
      keywords: ['설정', 'config', 'yaml', 'yml'],
      examples: [
        SpringBootExample('server:\n  port: 8080\n  servlet:\n    context-path: /api\n\nspring:\n  application:\n    name: my-app', '서버 설정'),
        SpringBootExample('spring:\n  datasource:\n    url: jdbc:mysql://localhost:3306/mydb\n    username: root\n    password: password\n    driver-class-name: com.mysql.cj.jdbc.Driver', 'DB 설정'),
        SpringBootExample('spring:\n  jpa:\n    hibernate:\n      ddl-auto: update\n    show-sql: true\n    properties:\n      hibernate:\n        format_sql: true', 'JPA 설정'),
      ],
    ),
    SpringBootItem(
      name: '프로파일 설정',
      category: '설정',
      description: '환경별 설정을 분리합니다.',
      keywords: ['프로파일', 'profile', '환경', 'dev', 'prod'],
      examples: [
        SpringBootExample('# application.yml\nspring:\n  profiles:\n    active: dev\n\n---\nspring:\n  config:\n    activate:\n      on-profile: dev\nserver:\n  port: 8080\n\n---\nspring:\n  config:\n    activate:\n      on-profile: prod\nserver:\n  port: 80', '프로파일 분리'),
        SpringBootExample('# 실행 시\njava -jar app.jar --spring.profiles.active=prod', '프로파일 지정'),
      ],
    ),
    SpringBootItem(
      name: '로깅 설정',
      category: '설정',
      description: '로깅 레벨을 설정합니다.',
      keywords: ['로깅', 'logging', '로그', 'log'],
      examples: [
        SpringBootExample('logging:\n  level:\n    root: INFO\n    com.myapp: DEBUG\n    org.hibernate.SQL: DEBUG\n  file:\n    name: app.log', '로깅 설정'),
        SpringBootExample('@Slf4j\n@Service\npublic class UserService {\n    public void process() {\n        log.info("Processing...");\n        log.debug("Debug info: {}", data);\n    }\n}', 'Lombok @Slf4j 사용'),
      ],
    ),

    // 추천
    SpringBootItem(
      name: 'ResponseEntity 사용',
      category: '추천',
      description: 'HTTP 응답을 세밀하게 제어합니다.',
      keywords: ['응답', 'response', 'HTTP', '상태코드'],
      examples: [
        SpringBootExample('@GetMapping("/{id}")\npublic ResponseEntity<User> getUser(@PathVariable Long id) {\n    return userService.findById(id)\n        .map(ResponseEntity::ok)\n        .orElse(ResponseEntity.notFound().build());\n}', 'Optional 처리'),
        SpringBootExample('@PostMapping\npublic ResponseEntity<User> createUser(@RequestBody User user) {\n    User saved = userService.save(user);\n    URI location = URI.create("/users/" + saved.getId());\n    return ResponseEntity.created(location).body(saved);\n}', 'Location 헤더 포함'),
      ],
      isImportant: true,
    ),
    SpringBootItem(
      name: 'DTO 패턴',
      category: '추천',
      description: '엔티티 대신 DTO를 사용합니다.',
      keywords: ['DTO', '변환', 'mapper', '패턴'],
      examples: [
        SpringBootExample('public record UserResponse(\n    Long id,\n    String name,\n    String email\n) {\n    public static UserResponse from(User user) {\n        return new UserResponse(\n            user.getId(),\n            user.getName(),\n            user.getEmail()\n        );\n    }\n}', 'Record DTO'),
        SpringBootExample('@GetMapping("/{id}")\npublic UserResponse getUser(@PathVariable Long id) {\n    return userService.findById(id)\n        .map(UserResponse::from)\n        .orElseThrow();\n}', 'DTO 반환'),
      ],
      tips: '엔티티를 직접 노출하지 마세요. 순환 참조, 불필요한 데이터 노출 문제가 있습니다.',
      isImportant: true,
    ),
    SpringBootItem(
      name: 'Builder 패턴',
      category: '추천',
      description: '객체 생성에 빌더 패턴을 사용합니다.',
      keywords: ['빌더', 'builder', 'Lombok', '생성'],
      examples: [
        SpringBootExample('@Getter\n@Builder\n@NoArgsConstructor\n@AllArgsConstructor\npublic class User {\n    private Long id;\n    private String name;\n    private String email;\n}', 'Lombok Builder'),
        SpringBootExample('User user = User.builder()\n    .name("Kim")\n    .email("kim@example.com")\n    .build();', '빌더 사용'),
      ],
    ),
    SpringBootItem(
      name: 'Pageable 사용',
      category: '추천',
      description: '페이징 처리를 간편하게 합니다.',
      keywords: ['페이징', 'paging', 'pagination', '정렬'],
      examples: [
        SpringBootExample('public interface UserRepository extends JpaRepository<User, Long> {\n    Page<User> findByNameContaining(String name, Pageable pageable);\n}', '리포지토리'),
        SpringBootExample('@GetMapping\npublic Page<UserResponse> getUsers(\n    @RequestParam(defaultValue = "0") int page,\n    @RequestParam(defaultValue = "10") int size,\n    @RequestParam(defaultValue = "id") String sort) {\n    Pageable pageable = PageRequest.of(page, size, Sort.by(sort));\n    return userService.findAll(pageable).map(UserResponse::from);\n}', '컨트롤러'),
      ],
      isImportant: true,
    ),
    SpringBootItem(
      name: '@Scheduled',
      category: '추천',
      description: '스케줄링 작업을 정의합니다.',
      keywords: ['스케줄', 'schedule', 'cron', '배치'],
      examples: [
        SpringBootExample('@EnableScheduling // Application 클래스에\n@SpringBootApplication\npublic class MyApp { }', '스케줄링 활성화'),
        SpringBootExample('@Scheduled(fixedRate = 5000)\npublic void runEvery5Seconds() {\n    log.info("Running...");\n}', '5초마다 실행'),
        SpringBootExample('@Scheduled(cron = "0 0 2 * * *")\npublic void runAt2AM() {\n    log.info("Running at 2 AM");\n}', '매일 새벽 2시'),
      ],
    ),
    SpringBootItem(
      name: '@Async',
      category: '추천',
      description: '비동기 메서드를 정의합니다.',
      keywords: ['비동기', 'async', '병렬', 'thread'],
      examples: [
        SpringBootExample('@EnableAsync // Application 클래스에\n@SpringBootApplication\npublic class MyApp { }', '비동기 활성화'),
        SpringBootExample('@Async\npublic CompletableFuture<String> asyncMethod() {\n    // 비동기 처리\n    return CompletableFuture.completedFuture("Done");\n}', '비동기 메서드'),
      ],
      tips: '같은 클래스 내부 호출은 @Async가 동작하지 않습니다.',
    ),
    SpringBootItem(
      name: 'RestTemplate / WebClient',
      category: '추천',
      description: '외부 API를 호출합니다.',
      keywords: ['HTTP', '클라이언트', 'API', '호출'],
      examples: [
        SpringBootExample('@Bean\npublic RestTemplate restTemplate() {\n    return new RestTemplate();\n}\n\n// 사용\nUser user = restTemplate.getForObject(\n    "https://api.example.com/users/1",\n    User.class\n);', 'RestTemplate (동기)'),
        SpringBootExample('WebClient client = WebClient.create("https://api.example.com");\n\nMono<User> user = client.get()\n    .uri("/users/1")\n    .retrieve()\n    .bodyToMono(User.class);', 'WebClient (비동기)'),
      ],
      tips: 'Spring 5부터는 WebClient를 권장합니다.',
    ),
  ];

  final List<String> _categories = [
    'all', 'Core', 'Web', 'JPA', 'Validation', '설정', '추천'
  ];

  @override
  void initState() {
    super.initState();
    _filteredItems = _items;
    _searchController.addListener(_filterItems);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterItems() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredItems = _items.where((item) {
        final matchesCategory = _selectedCategory == 'all' || item.category == _selectedCategory;
        if (query.isEmpty) return matchesCategory;

        final matchesQuery = item.name.toLowerCase().contains(query) ||
            item.description.toLowerCase().contains(query) ||
            item.keywords.any((k) => k.toLowerCase().contains(query));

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
                        color: Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.eco, color: Colors.green, size: 24),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Spring Boot 레퍼런스',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            '어노테이션, 설정, 패턴 가이드',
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
                    hintText: '어노테이션 또는 기능 검색 (예: Controller, JPA, 트랜잭션...)',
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
                            _filterItems();
                          },
                          selectedColor: Colors.green,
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
                  '${_filteredItems.length}개 항목',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              itemCount: _filteredItems.length,
              itemBuilder: (context, index) {
                final item = _filteredItems[index];
                return _buildItemCard(item);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemCard(SpringBootItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: item.isImportant ? Colors.green.withValues(alpha: 0.5) : AppColors.border,
        ),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getCategoryColor(item.category).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            item.category,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: _getCategoryColor(item.category),
            ),
          ),
        ),
        title: Text(
          item.name,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          item.description,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.isImportant)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: Colors.green,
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
          if (item.tips != null)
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
                      item.tips!,
                      style: const TextStyle(color: Colors.blue, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ...item.examples.map((ex) => _buildExampleRow(ex)),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Core':
        return Colors.blue;
      case 'Web':
        return Colors.orange;
      case 'JPA':
        return Colors.purple;
      case 'Validation':
        return Colors.teal;
      case '설정':
        return Colors.brown;
      case '추천':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildExampleRow(SpringBootExample example) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                  '// ${example.description}',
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

class SpringBootItem {
  final String name;
  final String category;
  final String description;
  final List<String> keywords;
  final List<SpringBootExample> examples;
  final String? tips;
  final bool isImportant;

  SpringBootItem({
    required this.name,
    required this.category,
    required this.description,
    required this.keywords,
    required this.examples,
    this.tips,
    this.isImportant = false,
  });
}

class SpringBootExample {
  final String code;
  final String description;

  SpringBootExample(this.code, this.description);
}
