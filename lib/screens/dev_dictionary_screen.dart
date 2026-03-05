import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class DevDictionaryScreen extends StatefulWidget {
  const DevDictionaryScreen({super.key});

  @override
  State<DevDictionaryScreen> createState() => _DevDictionaryScreenState();
}

class _DevDictionaryScreenState extends State<DevDictionaryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'all';
  List<DevTerm> _filteredTerms = [];

  final List<DevTerm> _terms = [
    // 웹 개발
    DevTerm(
      term: 'API',
      fullName: 'Application Programming Interface',
      category: '웹',
      definition: '소프트웨어 간의 통신을 위한 인터페이스. 다른 프로그램이나 서비스와 상호작용하기 위한 규약과 도구의 집합.',
      keywords: ['인터페이스', '통신', '연동'],
      related: ['REST API', 'GraphQL', 'SDK'],
      example: 'Twitter API를 사용하여 트윗 데이터를 가져올 수 있습니다.',
    ),
    DevTerm(
      term: 'REST',
      fullName: 'Representational State Transfer',
      category: '웹',
      definition: '웹 서비스 설계 아키텍처 스타일. HTTP 메서드(GET, POST, PUT, DELETE)를 사용하여 리소스를 조작합니다.',
      keywords: ['아키텍처', 'HTTP', '웹서비스'],
      related: ['API', 'HTTP', 'CRUD'],
      example: 'GET /users/123은 ID가 123인 사용자 정보를 조회합니다.',
    ),
    DevTerm(
      term: 'GraphQL',
      fullName: 'Graph Query Language',
      category: '웹',
      definition: 'Facebook이 개발한 API용 쿼리 언어. 클라이언트가 필요한 데이터만 정확히 요청할 수 있습니다.',
      keywords: ['쿼리', 'API', 'Facebook'],
      related: ['REST', 'API', 'Apollo'],
      example: '{ user(id: 1) { name, email } } 형태로 필요한 필드만 요청합니다.',
    ),
    DevTerm(
      term: 'HTTP',
      fullName: 'HyperText Transfer Protocol',
      category: '웹',
      definition: '웹에서 데이터를 전송하기 위한 프로토콜. 클라이언트와 서버 간의 요청-응답 통신을 담당합니다.',
      keywords: ['프로토콜', '웹', '통신', '요청', '응답'],
      related: ['HTTPS', 'REST', 'TCP/IP'],
      example: 'HTTP 200 OK는 요청이 성공했음을 의미합니다.',
    ),
    DevTerm(
      term: 'HTTPS',
      fullName: 'HTTP Secure',
      category: '웹',
      definition: 'HTTP에 SSL/TLS 암호화를 추가한 보안 프로토콜. 데이터를 암호화하여 전송합니다.',
      keywords: ['보안', '암호화', 'SSL', 'TLS'],
      related: ['HTTP', 'SSL', 'TLS'],
      example: 'https://로 시작하는 URL은 HTTPS를 사용합니다.',
    ),
    DevTerm(
      term: 'JSON',
      fullName: 'JavaScript Object Notation',
      category: '웹',
      definition: '가볍고 읽기 쉬운 데이터 교환 형식. 키-값 쌍으로 구성되며 대부분의 언어에서 지원됩니다.',
      keywords: ['데이터', '포맷', '교환'],
      related: ['XML', 'YAML', 'API'],
      example: '{"name": "John", "age": 30}',
    ),
    DevTerm(
      term: 'XML',
      fullName: 'eXtensible Markup Language',
      category: '웹',
      definition: '데이터를 구조화하고 저장하기 위한 마크업 언어. 태그를 사용하여 데이터를 표현합니다.',
      keywords: ['마크업', '데이터', '태그'],
      related: ['JSON', 'HTML', 'YAML'],
      example: '<user><name>John</name></user>',
    ),
    DevTerm(
      term: 'DOM',
      fullName: 'Document Object Model',
      category: '웹',
      definition: 'HTML/XML 문서를 프로그래밍적으로 접근할 수 있는 객체 모델. 트리 구조로 문서를 표현합니다.',
      keywords: ['문서', '객체', 'HTML', '트리'],
      related: ['HTML', 'JavaScript', 'Virtual DOM'],
      example: 'document.getElementById("myId")로 요소에 접근합니다.',
    ),
    DevTerm(
      term: 'AJAX',
      fullName: 'Asynchronous JavaScript and XML',
      category: '웹',
      definition: '페이지 새로고침 없이 서버와 비동기적으로 데이터를 교환하는 기술.',
      keywords: ['비동기', 'JavaScript', '통신'],
      related: ['Fetch API', 'XMLHttpRequest', 'JSON'],
      example: 'fetch()나 XMLHttpRequest를 사용하여 AJAX 요청을 보냅니다.',
    ),
    DevTerm(
      term: 'SPA',
      fullName: 'Single Page Application',
      category: '웹',
      definition: '단일 HTML 페이지에서 동적으로 콘텐츠를 업데이트하는 웹 애플리케이션 방식.',
      keywords: ['싱글페이지', '웹앱', '프론트엔드'],
      related: ['React', 'Vue', 'Angular', 'CSR'],
      example: 'React, Vue, Angular로 만든 앱이 대표적인 SPA입니다.',
    ),
    DevTerm(
      term: 'SSR',
      fullName: 'Server-Side Rendering',
      category: '웹',
      definition: '서버에서 HTML을 렌더링하여 클라이언트에 전송하는 방식. SEO와 초기 로딩 속도에 유리합니다.',
      keywords: ['서버', '렌더링', 'SEO'],
      related: ['CSR', 'Next.js', 'Nuxt.js'],
      example: 'Next.js는 React 기반의 SSR 프레임워크입니다.',
    ),
    DevTerm(
      term: 'CSR',
      fullName: 'Client-Side Rendering',
      category: '웹',
      definition: '클라이언트(브라우저)에서 JavaScript로 HTML을 렌더링하는 방식.',
      keywords: ['클라이언트', '렌더링', '브라우저'],
      related: ['SSR', 'SPA', 'React'],
      example: 'React의 기본 렌더링 방식이 CSR입니다.',
    ),
    DevTerm(
      term: 'CDN',
      fullName: 'Content Delivery Network',
      category: '웹',
      definition: '전 세계에 분산된 서버 네트워크를 통해 콘텐츠를 빠르게 제공하는 시스템.',
      keywords: ['캐시', '분산', '속도', '콘텐츠'],
      related: ['캐싱', 'CloudFlare', 'AWS CloudFront'],
      example: 'Cloudflare, AWS CloudFront가 대표적인 CDN 서비스입니다.',
    ),
    DevTerm(
      term: 'JWT',
      fullName: 'JSON Web Token',
      category: '웹',
      definition: '인증 정보를 JSON 형태로 인코딩한 토큰. 무상태(stateless) 인증에 주로 사용됩니다.',
      keywords: ['인증', '토큰', '보안'],
      related: ['OAuth', 'Session', 'Authentication'],
      example: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9... 형태의 문자열입니다.',
    ),
    DevTerm(
      term: 'OAuth',
      fullName: 'Open Authorization',
      category: '웹',
      definition: '제3자 애플리케이션에 비밀번호 없이 접근 권한을 부여하는 인증 표준.',
      keywords: ['인증', '권한', '소셜로그인'],
      related: ['JWT', 'Authentication', 'SSO'],
      example: '구글, 페이스북 로그인이 OAuth를 사용합니다.',
    ),
    DevTerm(
      term: 'CORS',
      fullName: 'Cross-Origin Resource Sharing',
      category: '웹',
      definition: '다른 도메인의 리소스에 접근할 수 있도록 허용하는 보안 메커니즘.',
      keywords: ['보안', '도메인', '크로스오리진'],
      related: ['Same-Origin Policy', 'HTTP 헤더'],
      example: 'Access-Control-Allow-Origin 헤더로 CORS를 설정합니다.',
    ),
    DevTerm(
      term: 'Webpack',
      fullName: 'Webpack',
      category: '웹',
      definition: 'JavaScript 모듈 번들러. 여러 파일을 하나로 묶고 최적화합니다.',
      keywords: ['번들러', '모듈', '빌드'],
      related: ['Vite', 'Parcel', 'Rollup'],
      example: 'webpack.config.js에서 번들링 설정을 합니다.',
    ),

    // 프로그래밍 일반
    DevTerm(
      term: 'OOP',
      fullName: 'Object-Oriented Programming',
      category: '프로그래밍',
      definition: '객체 지향 프로그래밍. 데이터와 기능을 객체라는 단위로 묶어 프로그래밍하는 패러다임.',
      keywords: ['객체지향', '클래스', '상속', '캡슐화'],
      related: ['Class', 'Inheritance', 'Polymorphism'],
      example: 'Java, Python, C++는 OOP를 지원하는 언어입니다.',
    ),
    DevTerm(
      term: 'FP',
      fullName: 'Functional Programming',
      category: '프로그래밍',
      definition: '함수형 프로그래밍. 순수 함수와 불변 데이터를 중심으로 프로그래밍하는 패러다임.',
      keywords: ['함수형', '순수함수', '불변성'],
      related: ['Pure Function', 'Immutability', 'Higher-Order Function'],
      example: 'Haskell, Clojure는 함수형 언어입니다. JavaScript도 FP를 지원합니다.',
    ),
    DevTerm(
      term: 'Algorithm',
      fullName: '알고리즘',
      category: '프로그래밍',
      definition: '문제를 해결하기 위한 단계적인 절차나 방법. 입력을 받아 원하는 출력을 생성합니다.',
      keywords: ['알고리즘', '절차', '문제해결', '로직'],
      related: ['자료구조', 'Big O', '시간복잡도'],
      example: '정렬 알고리즘, 검색 알고리즘 등이 있습니다.',
    ),
    DevTerm(
      term: 'Big O',
      fullName: 'Big O Notation',
      category: '프로그래밍',
      definition: '알고리즘의 시간/공간 복잡도를 표현하는 표기법. 입력 크기에 따른 성능을 나타냅니다.',
      keywords: ['복잡도', '성능', '분석'],
      related: ['Algorithm', '시간복잡도', '공간복잡도'],
      example: 'O(1), O(n), O(log n), O(n²) 등으로 표현합니다.',
    ),
    DevTerm(
      term: 'Recursion',
      fullName: '재귀',
      category: '프로그래밍',
      definition: '함수가 자기 자신을 호출하는 프로그래밍 기법. 종료 조건이 필요합니다.',
      keywords: ['재귀', '자기호출', '함수'],
      related: ['Stack', '기저조건', 'Iteration'],
      example: '팩토리얼, 피보나치 수열 계산에 자주 사용됩니다.',
    ),
    DevTerm(
      term: 'Callback',
      fullName: '콜백 함수',
      category: '프로그래밍',
      definition: '다른 함수에 인자로 전달되어 특정 시점에 호출되는 함수.',
      keywords: ['함수', '비동기', '이벤트'],
      related: ['Promise', 'async/await', '이벤트'],
      example: 'setTimeout(callback, 1000)에서 callback이 콜백 함수입니다.',
    ),
    DevTerm(
      term: 'Promise',
      fullName: '프로미스',
      category: '프로그래밍',
      definition: '비동기 작업의 최종 완료 또는 실패를 나타내는 객체.',
      keywords: ['비동기', 'then', 'catch', 'async'],
      related: ['Callback', 'async/await', '비동기'],
      example: 'fetch().then(res => res.json()).catch(err => console.error(err))',
    ),
    DevTerm(
      term: 'Closure',
      fullName: '클로저',
      category: '프로그래밍',
      definition: '함수와 그 함수가 선언된 렉시컬 환경의 조합. 외부 변수를 기억하고 접근할 수 있습니다.',
      keywords: ['함수', '스코프', '렉시컬'],
      related: ['Scope', 'Lexical Environment', 'Function'],
      example: '내부 함수가 외부 함수의 변수에 접근하는 것이 클로저입니다.',
    ),
    DevTerm(
      term: 'Refactoring',
      fullName: '리팩토링',
      category: '프로그래밍',
      definition: '기능은 유지하면서 코드의 구조와 가독성을 개선하는 작업.',
      keywords: ['개선', '코드정리', '유지보수'],
      related: ['Clean Code', 'Code Review', 'Technical Debt'],
      example: '중복 코드 제거, 함수 분리, 변수명 개선 등이 리팩토링입니다.',
    ),
    DevTerm(
      term: 'DRY',
      fullName: "Don't Repeat Yourself",
      category: '프로그래밍',
      definition: '코드 중복을 피하라는 소프트웨어 개발 원칙.',
      keywords: ['원칙', '중복', '재사용'],
      related: ['SOLID', 'Clean Code', 'Refactoring'],
      example: '같은 로직이 여러 곳에 있다면 함수로 추출합니다.',
    ),
    DevTerm(
      term: 'SOLID',
      fullName: 'SOLID Principles',
      category: '프로그래밍',
      definition: '객체 지향 설계의 5가지 원칙: 단일 책임, 개방-폐쇄, 리스코프 치환, 인터페이스 분리, 의존성 역전.',
      keywords: ['원칙', '설계', 'OOP'],
      related: ['OOP', 'Design Pattern', 'Clean Architecture'],
      example: 'S: Single Responsibility, O: Open-Closed, L: Liskov Substitution...',
    ),

    // 데이터베이스
    DevTerm(
      term: 'SQL',
      fullName: 'Structured Query Language',
      category: '데이터베이스',
      definition: '관계형 데이터베이스를 관리하고 조작하기 위한 표준 언어.',
      keywords: ['쿼리', '데이터베이스', '관계형'],
      related: ['MySQL', 'PostgreSQL', 'NoSQL'],
      example: 'SELECT * FROM users WHERE age > 20;',
    ),
    DevTerm(
      term: 'NoSQL',
      fullName: 'Not Only SQL',
      category: '데이터베이스',
      definition: '비관계형 데이터베이스. 유연한 스키마와 수평적 확장이 특징입니다.',
      keywords: ['비관계형', '문서', '확장'],
      related: ['MongoDB', 'Redis', 'Cassandra'],
      example: 'MongoDB, Redis, Cassandra가 대표적인 NoSQL입니다.',
    ),
    DevTerm(
      term: 'ORM',
      fullName: 'Object-Relational Mapping',
      category: '데이터베이스',
      definition: '객체와 관계형 데이터베이스를 매핑하는 기술. SQL 없이 데이터베이스를 조작할 수 있습니다.',
      keywords: ['매핑', '객체', '데이터베이스'],
      related: ['Hibernate', 'Sequelize', 'TypeORM'],
      example: 'User.findAll()로 모든 사용자를 조회합니다.',
    ),
    DevTerm(
      term: 'CRUD',
      fullName: 'Create, Read, Update, Delete',
      category: '데이터베이스',
      definition: '데이터의 기본적인 4가지 작업: 생성, 읽기, 수정, 삭제.',
      keywords: ['생성', '읽기', '수정', '삭제'],
      related: ['REST', 'Database', 'API'],
      example: 'POST(Create), GET(Read), PUT(Update), DELETE(Delete)로 매핑됩니다.',
    ),
    DevTerm(
      term: 'Transaction',
      fullName: '트랜잭션',
      category: '데이터베이스',
      definition: '데이터베이스의 상태를 변경하는 작업 단위. ACID 속성을 보장합니다.',
      keywords: ['작업단위', 'ACID', '무결성'],
      related: ['ACID', 'Commit', 'Rollback'],
      example: '은행 송금에서 출금과 입금은 하나의 트랜잭션으로 처리됩니다.',
    ),
    DevTerm(
      term: 'Index',
      fullName: '인덱스',
      category: '데이터베이스',
      definition: '데이터베이스 검색 속도를 향상시키는 자료구조. 책의 색인과 유사합니다.',
      keywords: ['검색', '성능', '색인'],
      related: ['B-Tree', 'Query Optimization'],
      example: 'CREATE INDEX idx_name ON users(name);',
    ),

    // DevOps
    DevTerm(
      term: 'DevOps',
      fullName: 'Development + Operations',
      category: 'DevOps',
      definition: '개발과 운영을 통합하여 소프트웨어 개발 생명주기를 단축하는 문화와 방법론.',
      keywords: ['개발', '운영', '자동화', '협업'],
      related: ['CI/CD', 'Docker', 'Kubernetes'],
      example: 'CI/CD 파이프라인 구축, 인프라 자동화 등이 DevOps 활동입니다.',
    ),
    DevTerm(
      term: 'CI/CD',
      fullName: 'Continuous Integration / Continuous Deployment',
      category: 'DevOps',
      definition: '지속적 통합과 지속적 배포. 코드 변경사항을 자동으로 빌드, 테스트, 배포합니다.',
      keywords: ['자동화', '배포', '통합', '파이프라인'],
      related: ['Jenkins', 'GitHub Actions', 'GitLab CI'],
      example: 'GitHub Actions, Jenkins, CircleCI로 CI/CD를 구현합니다.',
    ),
    DevTerm(
      term: 'Docker',
      fullName: 'Docker',
      category: 'DevOps',
      definition: '애플리케이션을 컨테이너로 패키징하여 어디서든 동일하게 실행할 수 있게 하는 플랫폼.',
      keywords: ['컨테이너', '가상화', '배포'],
      related: ['Kubernetes', 'Container', 'Image'],
      example: 'docker run nginx로 Nginx 컨테이너를 실행합니다.',
    ),
    DevTerm(
      term: 'Kubernetes',
      fullName: 'Kubernetes (K8s)',
      category: 'DevOps',
      definition: '컨테이너 오케스트레이션 플랫폼. 컨테이너의 배포, 확장, 관리를 자동화합니다.',
      keywords: ['오케스트레이션', '컨테이너', '자동화', '클러스터'],
      related: ['Docker', 'Pod', 'Service'],
      example: 'kubectl apply -f deployment.yaml로 배포합니다.',
    ),
    DevTerm(
      term: 'Microservices',
      fullName: '마이크로서비스',
      category: 'DevOps',
      definition: '애플리케이션을 작은 독립적인 서비스들로 분리하는 아키텍처 스타일.',
      keywords: ['아키텍처', '분산', '독립'],
      related: ['Monolith', 'API Gateway', 'Docker'],
      example: '사용자 서비스, 주문 서비스, 결제 서비스로 분리합니다.',
    ),
    DevTerm(
      term: 'Load Balancer',
      fullName: '로드 밸런서',
      category: 'DevOps',
      definition: '들어오는 트래픽을 여러 서버에 분산시키는 장치나 소프트웨어.',
      keywords: ['분산', '트래픽', '서버', '확장'],
      related: ['Nginx', 'HAProxy', 'AWS ELB'],
      example: 'Nginx, HAProxy, AWS ELB가 로드 밸런서 역할을 합니다.',
    ),

    // 버전 관리
    DevTerm(
      term: 'Git',
      fullName: 'Git',
      category: '버전관리',
      definition: '분산 버전 관리 시스템. 코드의 변경 이력을 추적하고 협업을 지원합니다.',
      keywords: ['버전관리', '협업', '소스코드'],
      related: ['GitHub', 'GitLab', 'Branch'],
      example: 'git commit -m "메시지"로 변경사항을 커밋합니다.',
    ),
    DevTerm(
      term: 'Branch',
      fullName: '브랜치',
      category: '버전관리',
      definition: '독립적인 개발 라인. 기능 개발이나 버그 수정을 분리하여 작업할 수 있습니다.',
      keywords: ['분기', '개발', '독립'],
      related: ['Git', 'Merge', 'Pull Request'],
      example: 'git checkout -b feature/login으로 새 브랜치를 생성합니다.',
    ),
    DevTerm(
      term: 'Merge',
      fullName: '머지',
      category: '버전관리',
      definition: '두 개의 브랜치를 하나로 합치는 작업.',
      keywords: ['병합', '합치기', '브랜치'],
      related: ['Branch', 'Rebase', 'Conflict'],
      example: 'git merge feature/login으로 브랜치를 병합합니다.',
    ),
    DevTerm(
      term: 'Pull Request',
      fullName: 'PR (Pull Request)',
      category: '버전관리',
      definition: '코드 변경사항을 검토하고 메인 브랜치에 병합을 요청하는 것.',
      keywords: ['코드리뷰', '병합', '협업'],
      related: ['Code Review', 'Merge', 'Branch'],
      example: 'GitHub에서 PR을 생성하여 코드 리뷰를 받습니다.',
    ),

    // 테스트
    DevTerm(
      term: 'Unit Test',
      fullName: '단위 테스트',
      category: '테스트',
      definition: '가장 작은 코드 단위(함수, 메서드)를 독립적으로 테스트하는 것.',
      keywords: ['테스트', '함수', '독립'],
      related: ['Integration Test', 'Jest', 'JUnit'],
      example: 'expect(add(1, 2)).toBe(3);',
    ),
    DevTerm(
      term: 'Integration Test',
      fullName: '통합 테스트',
      category: '테스트',
      definition: '여러 모듈이나 컴포넌트가 함께 작동하는지 테스트하는 것.',
      keywords: ['테스트', '통합', '모듈'],
      related: ['Unit Test', 'E2E Test'],
      example: 'API 엔드포인트와 데이터베이스 연동을 테스트합니다.',
    ),
    DevTerm(
      term: 'E2E Test',
      fullName: 'End-to-End Test',
      category: '테스트',
      definition: '사용자 관점에서 전체 애플리케이션 흐름을 테스트하는 것.',
      keywords: ['테스트', '전체', '사용자'],
      related: ['Cypress', 'Selenium', 'Playwright'],
      example: 'Cypress로 로그인부터 구매까지의 흐름을 테스트합니다.',
    ),
    DevTerm(
      term: 'TDD',
      fullName: 'Test-Driven Development',
      category: '테스트',
      definition: '테스트 주도 개발. 테스트 코드를 먼저 작성하고, 그 테스트를 통과하는 코드를 작성합니다.',
      keywords: ['개발방법론', '테스트우선', 'Red-Green-Refactor'],
      related: ['Unit Test', 'BDD', 'Refactoring'],
      example: 'Red(실패) → Green(성공) → Refactor(개선) 사이클을 반복합니다.',
    ),
    DevTerm(
      term: 'Mocking',
      fullName: '모킹',
      category: '테스트',
      definition: '테스트에서 실제 객체 대신 가짜 객체를 사용하는 기법.',
      keywords: ['테스트', '가짜', '대체'],
      related: ['Unit Test', 'Stub', 'Spy'],
      example: 'API 호출을 모킹하여 네트워크 없이 테스트합니다.',
    ),

    // 보안
    DevTerm(
      term: 'XSS',
      fullName: 'Cross-Site Scripting',
      category: '보안',
      definition: '악성 스크립트를 웹 페이지에 삽입하는 공격. 사용자 정보 탈취에 사용됩니다.',
      keywords: ['공격', '스크립트', '취약점'],
      related: ['CSRF', 'SQL Injection', 'Sanitization'],
      example: '<script>alert("XSS")</script>를 입력 필드에 삽입하는 공격입니다.',
    ),
    DevTerm(
      term: 'CSRF',
      fullName: 'Cross-Site Request Forgery',
      category: '보안',
      definition: '사용자가 의도하지 않은 요청을 보내도록 하는 공격.',
      keywords: ['공격', '요청위조', '취약점'],
      related: ['XSS', 'CSRF Token'],
      example: '로그인된 사용자가 악성 링크를 클릭하면 원치 않는 작업이 실행됩니다.',
    ),
    DevTerm(
      term: 'SQL Injection',
      fullName: 'SQL 인젝션',
      category: '보안',
      definition: '악의적인 SQL 코드를 삽입하여 데이터베이스를 조작하는 공격.',
      keywords: ['공격', 'SQL', '데이터베이스', '취약점'],
      related: ['XSS', 'Prepared Statement'],
      example: "' OR '1'='1을 입력하여 인증을 우회합니다.",
    ),
    DevTerm(
      term: 'Encryption',
      fullName: '암호화',
      category: '보안',
      definition: '데이터를 읽을 수 없는 형태로 변환하여 보호하는 기술.',
      keywords: ['보안', '암호', '변환'],
      related: ['Hashing', 'AES', 'RSA'],
      example: 'AES, RSA 알고리즘으로 데이터를 암호화합니다.',
    ),
    DevTerm(
      term: 'Hashing',
      fullName: '해싱',
      category: '보안',
      definition: '데이터를 고정 길이의 문자열로 변환하는 단방향 함수. 비밀번호 저장에 사용됩니다.',
      keywords: ['보안', '단방향', '비밀번호'],
      related: ['Encryption', 'bcrypt', 'SHA'],
      example: 'bcrypt로 비밀번호를 해시하여 저장합니다.',
    ),

    // 클라우드
    DevTerm(
      term: 'AWS',
      fullName: 'Amazon Web Services',
      category: '클라우드',
      definition: 'Amazon의 클라우드 컴퓨팅 플랫폼. 다양한 인프라 서비스를 제공합니다.',
      keywords: ['클라우드', 'Amazon', '인프라'],
      related: ['EC2', 'S3', 'Lambda'],
      example: 'EC2(서버), S3(스토리지), Lambda(서버리스) 등을 제공합니다.',
    ),
    DevTerm(
      term: 'Serverless',
      fullName: '서버리스',
      category: '클라우드',
      definition: '서버 관리 없이 코드를 실행하는 클라우드 컴퓨팅 모델.',
      keywords: ['클라우드', '함수', '자동확장'],
      related: ['AWS Lambda', 'Azure Functions', 'FaaS'],
      example: 'AWS Lambda, Azure Functions가 서버리스 서비스입니다.',
    ),
    DevTerm(
      term: 'IaaS',
      fullName: 'Infrastructure as a Service',
      category: '클라우드',
      definition: '가상 서버, 스토리지 등 인프라를 서비스로 제공하는 클라우드 모델.',
      keywords: ['클라우드', '인프라', '가상화'],
      related: ['PaaS', 'SaaS', 'AWS EC2'],
      example: 'AWS EC2, Google Compute Engine이 IaaS입니다.',
    ),
    DevTerm(
      term: 'PaaS',
      fullName: 'Platform as a Service',
      category: '클라우드',
      definition: '애플리케이션 개발 플랫폼을 서비스로 제공하는 클라우드 모델.',
      keywords: ['클라우드', '플랫폼', '개발'],
      related: ['IaaS', 'SaaS', 'Heroku'],
      example: 'Heroku, Google App Engine이 PaaS입니다.',
    ),
    DevTerm(
      term: 'SaaS',
      fullName: 'Software as a Service',
      category: '클라우드',
      definition: '소프트웨어를 인터넷을 통해 서비스로 제공하는 클라우드 모델.',
      keywords: ['클라우드', '소프트웨어', '구독'],
      related: ['IaaS', 'PaaS'],
      example: 'Gmail, Slack, Notion이 SaaS입니다.',
    ),

    // 기타
    DevTerm(
      term: 'IDE',
      fullName: 'Integrated Development Environment',
      category: '도구',
      definition: '통합 개발 환경. 코드 편집, 디버깅, 빌드 등 개발에 필요한 도구를 통합 제공합니다.',
      keywords: ['개발환경', '편집기', '도구'],
      related: ['VS Code', 'IntelliJ', 'Eclipse'],
      example: 'VS Code, IntelliJ IDEA, Eclipse가 대표적인 IDE입니다.',
    ),
    DevTerm(
      term: 'SDK',
      fullName: 'Software Development Kit',
      category: '도구',
      definition: '소프트웨어 개발에 필요한 도구, 라이브러리, 문서의 모음.',
      keywords: ['개발도구', '라이브러리', '키트'],
      related: ['API', 'Library', 'Framework'],
      example: 'Flutter SDK, Android SDK 등이 있습니다.',
    ),
    DevTerm(
      term: 'Framework',
      fullName: '프레임워크',
      category: '도구',
      definition: '애플리케이션 개발을 위한 구조와 규칙을 제공하는 소프트웨어 플랫폼.',
      keywords: ['구조', '뼈대', '개발'],
      related: ['Library', 'React', 'Django'],
      example: 'React, Django, Spring이 프레임워크입니다.',
    ),
    DevTerm(
      term: 'Library',
      fullName: '라이브러리',
      category: '도구',
      definition: '재사용 가능한 코드의 모음. 특정 기능을 쉽게 구현할 수 있게 도와줍니다.',
      keywords: ['재사용', '코드', '모듈'],
      related: ['Framework', 'npm', 'pip'],
      example: 'Lodash, Axios, Moment.js가 라이브러리입니다.',
    ),
    DevTerm(
      term: 'npm',
      fullName: 'Node Package Manager',
      category: '도구',
      definition: 'Node.js의 패키지 관리자. JavaScript 라이브러리를 설치하고 관리합니다.',
      keywords: ['패키지', 'Node.js', '설치'],
      related: ['yarn', 'pnpm', 'package.json'],
      example: 'npm install express로 Express를 설치합니다.',
    ),
    DevTerm(
      term: 'Debugging',
      fullName: '디버깅',
      category: '도구',
      definition: '프로그램의 오류(버그)를 찾아서 수정하는 과정.',
      keywords: ['오류', '버그', '수정'],
      related: ['Breakpoint', 'Console.log', 'IDE'],
      example: '브레이크포인트를 설정하고 변수 값을 확인합니다.',
    ),
    DevTerm(
      term: 'Agile',
      fullName: '애자일',
      category: '방법론',
      definition: '반복적이고 점진적인 소프트웨어 개발 방법론. 변화에 빠르게 대응합니다.',
      keywords: ['방법론', '반복', '유연'],
      related: ['Scrum', 'Kanban', 'Sprint'],
      example: 'Scrum, Kanban이 대표적인 애자일 방법론입니다.',
    ),
    DevTerm(
      term: 'Scrum',
      fullName: '스크럼',
      category: '방법론',
      definition: '애자일 프레임워크의 하나. Sprint라는 짧은 주기로 개발을 반복합니다.',
      keywords: ['애자일', '스프린트', '협업'],
      related: ['Agile', 'Sprint', 'Daily Standup'],
      example: '2주 스프린트로 기능을 개발하고 회고합니다.',
    ),
    DevTerm(
      term: 'Technical Debt',
      fullName: '기술 부채',
      category: '방법론',
      definition: '빠른 개발을 위해 타협한 코드 품질로 인해 미래에 지불해야 할 비용.',
      keywords: ['부채', '품질', '유지보수'],
      related: ['Refactoring', 'Code Review'],
      example: '나중에 고치려고 임시로 작성한 코드가 기술 부채입니다.',
    ),
    DevTerm(
      term: 'MVP',
      fullName: 'Minimum Viable Product',
      category: '방법론',
      definition: '최소 기능 제품. 핵심 기능만 구현하여 빠르게 시장에 출시하는 제품.',
      keywords: ['최소', '제품', '출시'],
      related: ['Agile', 'Lean', 'Prototype'],
      example: '기본 기능만 있는 앱을 먼저 출시하고 피드백을 받습니다.',
    ),
  ];

  final List<String> _categories = [
    'all', '웹', '프로그래밍', '데이터베이스', 'DevOps', '버전관리', '테스트', '보안', '클라우드', '도구', '방법론'
  ];

  @override
  void initState() {
    super.initState();
    _filteredTerms = _terms;
    _searchController.addListener(_filterTerms);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterTerms() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredTerms = _terms.where((term) {
        final matchesCategory = _selectedCategory == 'all' || term.category == _selectedCategory;
        if (query.isEmpty) return matchesCategory;

        final matchesQuery = term.term.toLowerCase().contains(query) ||
            term.fullName.toLowerCase().contains(query) ||
            term.definition.toLowerCase().contains(query) ||
            term.keywords.any((k) => k.toLowerCase().contains(query));

        return matchesCategory && matchesQuery;
      }).toList();
    });
  }

  void _copyTerm(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('클립보드에 복사되었습니다'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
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
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.menu_book, color: AppColors.primary, size: 24),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '개발 용어 사전',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            'IT/개발 용어를 쉽게 검색하세요',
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
                    hintText: '용어 검색 (예: API, REST, Docker, 객체지향...)',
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
                            _filterTerms();
                          },
                          selectedColor: AppColors.primary,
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
                  '${_filteredTerms.length}개 용어',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Terms List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              itemCount: _filteredTerms.length,
              itemBuilder: (context, index) {
                final term = _filteredTerms[index];
                return _buildTermCard(term);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTermCard(DevTerm term) {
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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            term.term,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ),
        title: Text(
          term.fullName,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          term.definition,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            term.category,
            style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
          ),
        ),
        children: [
          // Full definition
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
                  '정의',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  term.definition,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Example
          if (term.example.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '예시',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    term.example,
                    style: const TextStyle(
                      fontSize: 12,
                      fontFamily: 'monospace',
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),

          // Related terms
          if (term.related.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                const Text(
                  '관련:',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                ...term.related.map((r) => InkWell(
                  onTap: () {
                    _searchController.text = r;
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      r,
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                )),
              ],
            ),
        ],
      ),
    );
  }
}

class DevTerm {
  final String term;
  final String fullName;
  final String category;
  final String definition;
  final List<String> keywords;
  final List<String> related;
  final String example;

  DevTerm({
    required this.term,
    required this.fullName,
    required this.category,
    required this.definition,
    required this.keywords,
    required this.related,
    this.example = '',
  });
}
