import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';

class DockerService {
  String name;
  String image;
  List<String> ports;
  List<String> volumes;
  Map<String, String> environment;
  List<String> dependsOn;
  String? command;
  bool restart;

  DockerService({
    required this.name,
    required this.image,
    this.ports = const [],
    this.volumes = const [],
    this.environment = const {},
    this.dependsOn = const [],
    this.command,
    this.restart = true,
  });

  DockerService copyWith({
    String? name,
    String? image,
    List<String>? ports,
    List<String>? volumes,
    Map<String, String>? environment,
    List<String>? dependsOn,
    String? command,
    bool? restart,
  }) {
    return DockerService(
      name: name ?? this.name,
      image: image ?? this.image,
      ports: ports ?? List.from(this.ports),
      volumes: volumes ?? List.from(this.volumes),
      environment: environment ?? Map.from(this.environment),
      dependsOn: dependsOn ?? List.from(this.dependsOn),
      command: command ?? this.command,
      restart: restart ?? this.restart,
    );
  }
}

class ServiceTemplate {
  final String name;
  final String category;
  final IconData icon;
  final Color color;
  final DockerService service;

  const ServiceTemplate({
    required this.name,
    required this.category,
    required this.icon,
    required this.color,
    required this.service,
  });
}

class DockerComposeScreen extends StatefulWidget {
  const DockerComposeScreen({super.key});

  @override
  State<DockerComposeScreen> createState() => _DockerComposeScreenState();
}

class _DockerComposeScreenState extends State<DockerComposeScreen> {
  final List<DockerService> _services = [];
  String _generatedCompose = '';
  String _composeVersion = '3.8';
  bool _includeNetworks = false;
  String _networkName = 'app-network';

  final List<String> _composeVersions = ['3.8', '3.7', '3.6', '3.5', '3', '2.4', '2'];

  final List<ServiceTemplate> _templates = [
    // 데이터베이스
    ServiceTemplate(
      name: 'MySQL',
      category: '데이터베이스',
      icon: FontAwesomeIcons.database,
      color: Colors.blue,
      service: DockerService(
        name: 'mysql',
        image: 'mysql:8.0',
        ports: ['3306:3306'],
        volumes: ['mysql_data:/var/lib/mysql'],
        environment: {
          'MYSQL_ROOT_PASSWORD': 'rootpassword',
          'MYSQL_DATABASE': 'myapp',
          'MYSQL_USER': 'user',
          'MYSQL_PASSWORD': 'password',
        },
      ),
    ),
    ServiceTemplate(
      name: 'PostgreSQL',
      category: '데이터베이스',
      icon: FontAwesomeIcons.database,
      color: Colors.indigo,
      service: DockerService(
        name: 'postgres',
        image: 'postgres:15-alpine',
        ports: ['5432:5432'],
        volumes: ['postgres_data:/var/lib/postgresql/data'],
        environment: {
          'POSTGRES_DB': 'myapp',
          'POSTGRES_USER': 'user',
          'POSTGRES_PASSWORD': 'password',
        },
      ),
    ),
    ServiceTemplate(
      name: 'MongoDB',
      category: '데이터베이스',
      icon: FontAwesomeIcons.leaf,
      color: Colors.green,
      service: DockerService(
        name: 'mongodb',
        image: 'mongo:6.0',
        ports: ['27017:27017'],
        volumes: ['mongo_data:/data/db'],
        environment: {
          'MONGO_INITDB_ROOT_USERNAME': 'root',
          'MONGO_INITDB_ROOT_PASSWORD': 'password',
        },
      ),
    ),
    ServiceTemplate(
      name: 'MariaDB',
      category: '데이터베이스',
      icon: FontAwesomeIcons.database,
      color: Colors.brown,
      service: DockerService(
        name: 'mariadb',
        image: 'mariadb:10.11',
        ports: ['3306:3306'],
        volumes: ['mariadb_data:/var/lib/mysql'],
        environment: {
          'MYSQL_ROOT_PASSWORD': 'rootpassword',
          'MYSQL_DATABASE': 'myapp',
          'MYSQL_USER': 'user',
          'MYSQL_PASSWORD': 'password',
        },
      ),
    ),

    // 캐시/메시지 큐
    ServiceTemplate(
      name: 'Redis',
      category: '캐시/메시지 큐',
      icon: FontAwesomeIcons.bolt,
      color: Colors.red,
      service: DockerService(
        name: 'redis',
        image: 'redis:7-alpine',
        ports: ['6379:6379'],
        volumes: ['redis_data:/data'],
        command: 'redis-server --appendonly yes',
      ),
    ),
    ServiceTemplate(
      name: 'RabbitMQ',
      category: '캐시/메시지 큐',
      icon: FontAwesomeIcons.envelopesBulk,
      color: Colors.orange,
      service: DockerService(
        name: 'rabbitmq',
        image: 'rabbitmq:3-management-alpine',
        ports: ['5672:5672', '15672:15672'],
        volumes: ['rabbitmq_data:/var/lib/rabbitmq'],
        environment: {
          'RABBITMQ_DEFAULT_USER': 'user',
          'RABBITMQ_DEFAULT_PASS': 'password',
        },
      ),
    ),
    ServiceTemplate(
      name: 'Memcached',
      category: '캐시/메시지 큐',
      icon: FontAwesomeIcons.memory,
      color: Colors.teal,
      service: DockerService(
        name: 'memcached',
        image: 'memcached:1.6-alpine',
        ports: ['11211:11211'],
      ),
    ),

    // 웹 서버
    ServiceTemplate(
      name: 'Nginx',
      category: '웹 서버',
      icon: FontAwesomeIcons.server,
      color: Colors.green.shade700,
      service: DockerService(
        name: 'nginx',
        image: 'nginx:alpine',
        ports: ['80:80', '443:443'],
        volumes: ['./nginx.conf:/etc/nginx/nginx.conf:ro', './html:/usr/share/nginx/html:ro'],
      ),
    ),
    ServiceTemplate(
      name: 'Apache',
      category: '웹 서버',
      icon: FontAwesomeIcons.feather,
      color: Colors.red.shade700,
      service: DockerService(
        name: 'apache',
        image: 'httpd:2.4-alpine',
        ports: ['80:80'],
        volumes: ['./html:/usr/local/apache2/htdocs/'],
      ),
    ),
    ServiceTemplate(
      name: 'Traefik',
      category: '웹 서버',
      icon: FontAwesomeIcons.route,
      color: Colors.cyan,
      service: DockerService(
        name: 'traefik',
        image: 'traefik:v2.10',
        ports: ['80:80', '443:443', '8080:8080'],
        volumes: ['/var/run/docker.sock:/var/run/docker.sock:ro', './traefik.yml:/traefik.yml:ro'],
        command: '--api.insecure=true --providers.docker',
      ),
    ),

    // 애플리케이션
    ServiceTemplate(
      name: 'Node.js',
      category: '애플리케이션',
      icon: FontAwesomeIcons.nodeJs,
      color: Colors.green,
      service: DockerService(
        name: 'node-app',
        image: 'node:20-alpine',
        ports: ['3000:3000'],
        volumes: ['./app:/app', '/app/node_modules'],
        environment: {'NODE_ENV': 'development'},
        command: 'npm start',
      ),
    ),
    ServiceTemplate(
      name: 'Python/Django',
      category: '애플리케이션',
      icon: FontAwesomeIcons.python,
      color: Colors.blue.shade800,
      service: DockerService(
        name: 'django-app',
        image: 'python:3.11-slim',
        ports: ['8000:8000'],
        volumes: ['./app:/app'],
        environment: {'PYTHONUNBUFFERED': '1'},
        command: 'python manage.py runserver 0.0.0.0:8000',
      ),
    ),
    ServiceTemplate(
      name: 'Go',
      category: '애플리케이션',
      icon: FontAwesomeIcons.golang,
      color: Colors.cyan.shade700,
      service: DockerService(
        name: 'go-app',
        image: 'golang:1.21-alpine',
        ports: ['8080:8080'],
        volumes: ['./app:/app'],
        command: 'go run main.go',
      ),
    ),

    // 모니터링/로깅
    ServiceTemplate(
      name: 'Prometheus',
      category: '모니터링',
      icon: FontAwesomeIcons.fire,
      color: Colors.orange.shade700,
      service: DockerService(
        name: 'prometheus',
        image: 'prom/prometheus:latest',
        ports: ['9090:9090'],
        volumes: ['./prometheus.yml:/etc/prometheus/prometheus.yml', 'prometheus_data:/prometheus'],
      ),
    ),
    ServiceTemplate(
      name: 'Grafana',
      category: '모니터링',
      icon: FontAwesomeIcons.chartLine,
      color: Colors.orange,
      service: DockerService(
        name: 'grafana',
        image: 'grafana/grafana:latest',
        ports: ['3000:3000'],
        volumes: ['grafana_data:/var/lib/grafana'],
        environment: {
          'GF_SECURITY_ADMIN_USER': 'admin',
          'GF_SECURITY_ADMIN_PASSWORD': 'admin',
        },
      ),
    ),
    ServiceTemplate(
      name: 'Elasticsearch',
      category: '검색/로깅',
      icon: FontAwesomeIcons.magnifyingGlass,
      color: Colors.yellow.shade700,
      service: DockerService(
        name: 'elasticsearch',
        image: 'docker.elastic.co/elasticsearch/elasticsearch:8.11.0',
        ports: ['9200:9200', '9300:9300'],
        volumes: ['elasticsearch_data:/usr/share/elasticsearch/data'],
        environment: {
          'discovery.type': 'single-node',
          'xpack.security.enabled': 'false',
          'ES_JAVA_OPTS': '-Xms512m -Xmx512m',
        },
      ),
    ),

    // 관리 도구
    ServiceTemplate(
      name: 'phpMyAdmin',
      category: '관리 도구',
      icon: FontAwesomeIcons.database,
      color: Colors.orange.shade600,
      service: DockerService(
        name: 'phpmyadmin',
        image: 'phpmyadmin:latest',
        ports: ['8080:80'],
        environment: {
          'PMA_HOST': 'mysql',
          'PMA_USER': 'root',
          'PMA_PASSWORD': 'rootpassword',
        },
        dependsOn: ['mysql'],
      ),
    ),
    ServiceTemplate(
      name: 'Adminer',
      category: '관리 도구',
      icon: FontAwesomeIcons.tableColumns,
      color: Colors.blue.shade600,
      service: DockerService(
        name: 'adminer',
        image: 'adminer:latest',
        ports: ['8080:8080'],
      ),
    ),
    ServiceTemplate(
      name: 'Portainer',
      category: '관리 도구',
      icon: FontAwesomeIcons.docker,
      color: Colors.blue,
      service: DockerService(
        name: 'portainer',
        image: 'portainer/portainer-ce:latest',
        ports: ['9000:9000'],
        volumes: ['/var/run/docker.sock:/var/run/docker.sock', 'portainer_data:/data'],
      ),
    ),
  ];

  Map<String, List<ServiceTemplate>> get _groupedTemplates {
    final grouped = <String, List<ServiceTemplate>>{};
    for (var template in _templates) {
      grouped.putIfAbsent(template.category, () => []).add(template);
    }
    return grouped;
  }

  void _addService(ServiceTemplate template) {
    // 이름 중복 체크
    String baseName = template.service.name;
    String newName = baseName;
    int counter = 1;
    while (_services.any((s) => s.name == newName)) {
      newName = '${baseName}_$counter';
      counter++;
    }

    setState(() {
      _services.add(template.service.copyWith(name: newName));
    });
  }

  void _removeService(int index) {
    setState(() {
      _services.removeAt(index);
    });
  }

  void _editService(int index) {
    showDialog(
      context: context,
      builder: (context) => _ServiceEditDialog(
        service: _services[index],
        existingServices: _services.where((s) => s != _services[index]).map((s) => s.name).toList(),
        onSave: (service) {
          setState(() {
            _services[index] = service;
          });
        },
      ),
    );
  }

  void _generateCompose() {
    if (_services.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('최소 하나의 서비스를 추가하세요')),
      );
      return;
    }

    StringBuffer sb = StringBuffer();

    // Version
    sb.writeln('version: "$_composeVersion"');
    sb.writeln();

    // Services
    sb.writeln('services:');
    for (var service in _services) {
      sb.writeln('  ${service.name}:');
      sb.writeln('    image: ${service.image}');

      if (service.command != null && service.command!.isNotEmpty) {
        sb.writeln('    command: ${service.command}');
      }

      if (service.ports.isNotEmpty) {
        sb.writeln('    ports:');
        for (var port in service.ports) {
          sb.writeln('      - "$port"');
        }
      }

      if (service.volumes.isNotEmpty) {
        sb.writeln('    volumes:');
        for (var volume in service.volumes) {
          sb.writeln('      - $volume');
        }
      }

      if (service.environment.isNotEmpty) {
        sb.writeln('    environment:');
        service.environment.forEach((key, value) {
          sb.writeln('      $key: $value');
        });
      }

      if (service.dependsOn.isNotEmpty) {
        sb.writeln('    depends_on:');
        for (var dep in service.dependsOn) {
          sb.writeln('      - $dep');
        }
      }

      if (service.restart) {
        sb.writeln('    restart: unless-stopped');
      }

      if (_includeNetworks) {
        sb.writeln('    networks:');
        sb.writeln('      - $_networkName');
      }

      sb.writeln();
    }

    // Volumes
    final namedVolumes = <String>{};
    for (var service in _services) {
      for (var volume in service.volumes) {
        if (!volume.startsWith('./') && !volume.startsWith('/') && volume.contains(':')) {
          namedVolumes.add(volume.split(':').first);
        }
      }
    }

    if (namedVolumes.isNotEmpty) {
      sb.writeln('volumes:');
      for (var volume in namedVolumes) {
        sb.writeln('  $volume:');
      }
      sb.writeln();
    }

    // Networks
    if (_includeNetworks) {
      sb.writeln('networks:');
      sb.writeln('  $_networkName:');
      sb.writeln('    driver: bridge');
    }

    setState(() {
      _generatedCompose = sb.toString().trim();
    });
  }

  void _copyCompose() {
    if (_generatedCompose.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: _generatedCompose));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('docker-compose.yml이 클립보드에 복사되었습니다')),
      );
    }
  }

  void _clearAll() {
    setState(() {
      _services.clear();
      _generatedCompose = '';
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
                    color: Colors.blue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const FaIcon(
                    FontAwesomeIcons.docker,
                    color: Colors.blue,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Docker Compose 생성기',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '서비스를 선택하여 docker-compose.yml을 생성합니다',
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
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Text('Compose 버전:', style: TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 100,
                    child: DropdownButtonFormField<String>(
                      value: _composeVersion,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        filled: true,
                        fillColor: AppColors.background,
                      ),
                      items: _composeVersions.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                      onChanged: (v) => setState(() => _composeVersion = v!),
                    ),
                  ),
                  const SizedBox(width: 24),
                  Checkbox(
                    value: _includeNetworks,
                    onChanged: (v) => setState(() => _includeNetworks = v ?? false),
                    activeColor: Colors.blue,
                  ),
                  const Text('네트워크 포함', style: TextStyle(color: AppColors.textSecondary)),
                  if (_includeNetworks) ...[
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 150,
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: '네트워크 이름',
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          filled: true,
                          fillColor: AppColors.background,
                        ),
                        controller: TextEditingController(text: _networkName),
                        onChanged: (v) => _networkName = v,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 메인 콘텐츠
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: _buildServiceSelector()),
                  const SizedBox(width: 24),
                  Expanded(flex: 1, child: _buildOutputSection()),
                ],
              )
            else
              Column(
                children: [
                  _buildServiceSelector(),
                  const SizedBox(height: 24),
                  _buildOutputSection(),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 서비스 템플릿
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
                '서비스 템플릿',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              ..._groupedTemplates.entries.map((entry) => _buildCategorySection(entry.key, entry.value)),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // 추가된 서비스 목록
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '추가된 서비스 (${_services.length})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (_services.isNotEmpty)
                    TextButton.icon(
                      onPressed: _clearAll,
                      icon: const FaIcon(FontAwesomeIcons.trash, size: 14),
                      label: const Text('모두 삭제'),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (_services.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text(
                      '위 템플릿에서 서비스를 클릭하여 추가하세요',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              else
                ...List.generate(_services.length, (index) => _buildServiceItem(index)),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _services.isEmpty ? null : _generateCompose,
                  icon: const FaIcon(FontAwesomeIcons.fileCode, size: 16),
                  label: const Text('docker-compose.yml 생성'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey.shade300,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySection(String category, List<ServiceTemplate> templates) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            category,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: templates.map((template) => _buildTemplateChip(template)).toList(),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildTemplateChip(ServiceTemplate template) {
    return ActionChip(
      avatar: FaIcon(template.icon, size: 14, color: template.color),
      label: Text(template.name),
      onPressed: () => _addService(template),
      backgroundColor: template.color.withValues(alpha: 0.1),
      side: BorderSide(color: template.color.withValues(alpha: 0.3)),
      labelStyle: TextStyle(color: template.color, fontWeight: FontWeight.w500),
    );
  }

  Widget _buildServiceItem(int index) {
    final service = _services[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const FaIcon(FontAwesomeIcons.cube, size: 16, color: Colors.blue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
                Text(
                  service.image,
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          if (service.ports.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                service.ports.first,
                style: const TextStyle(fontSize: 11, color: Colors.blue),
              ),
            ),
          IconButton(
            icon: const FaIcon(FontAwesomeIcons.pen, size: 14),
            onPressed: () => _editService(index),
            color: Colors.grey,
            tooltip: '편집',
          ),
          IconButton(
            icon: const FaIcon(FontAwesomeIcons.trash, size: 14),
            onPressed: () => _removeService(index),
            color: Colors.red,
            tooltip: '삭제',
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
                'docker-compose.yml',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              if (_generatedCompose.isNotEmpty)
                TextButton.icon(
                  onPressed: _copyCompose,
                  icon: const FaIcon(FontAwesomeIcons.copy, size: 14),
                  label: const Text('복사'),
                  style: TextButton.styleFrom(foregroundColor: Colors.blue),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 500),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(8),
            ),
            child: SingleChildScrollView(
              child: SelectableText(
                _generatedCompose.isEmpty
                    ? '# 서비스를 추가하고 생성 버튼을 클릭하세요'
                    : _generatedCompose,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  color: _generatedCompose.isEmpty ? Colors.grey[600] : const Color(0xFFD4D4D4),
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

// 서비스 편집 다이얼로그
class _ServiceEditDialog extends StatefulWidget {
  final DockerService service;
  final List<String> existingServices;
  final Function(DockerService) onSave;

  const _ServiceEditDialog({
    required this.service,
    required this.existingServices,
    required this.onSave,
  });

  @override
  State<_ServiceEditDialog> createState() => _ServiceEditDialogState();
}

class _ServiceEditDialogState extends State<_ServiceEditDialog> {
  late TextEditingController _nameController;
  late TextEditingController _imageController;
  late TextEditingController _commandController;
  late TextEditingController _portsController;
  late TextEditingController _volumesController;
  late TextEditingController _envController;
  late bool _restart;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.service.name);
    _imageController = TextEditingController(text: widget.service.image);
    _commandController = TextEditingController(text: widget.service.command ?? '');
    _portsController = TextEditingController(text: widget.service.ports.join('\n'));
    _volumesController = TextEditingController(text: widget.service.volumes.join('\n'));
    _envController = TextEditingController(
      text: widget.service.environment.entries.map((e) => '${e.key}=${e.value}').join('\n'),
    );
    _restart = widget.service.restart;
  }

  void _save() {
    final ports = _portsController.text.split('\n').where((p) => p.trim().isNotEmpty).toList();
    final volumes = _volumesController.text.split('\n').where((v) => v.trim().isNotEmpty).toList();
    final envMap = <String, String>{};
    for (var line in _envController.text.split('\n')) {
      if (line.contains('=')) {
        final parts = line.split('=');
        envMap[parts[0].trim()] = parts.sublist(1).join('=').trim();
      }
    }

    widget.onSave(DockerService(
      name: _nameController.text.trim(),
      image: _imageController.text.trim(),
      command: _commandController.text.trim().isEmpty ? null : _commandController.text.trim(),
      ports: ports,
      volumes: volumes,
      environment: envMap,
      dependsOn: widget.service.dependsOn,
      restart: _restart,
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('서비스 편집', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: '서비스 이름', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _imageController,
                decoration: const InputDecoration(labelText: '이미지', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _commandController,
                decoration: const InputDecoration(labelText: '명령어 (선택)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _portsController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: '포트 (줄바꿈으로 구분)',
                  hintText: '8080:8080\n3000:3000',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _volumesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: '볼륨 (줄바꿈으로 구분)',
                  hintText: './data:/data\nmy_volume:/var/lib/data',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _envController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: '환경변수 (KEY=VALUE, 줄바꿈으로 구분)',
                  hintText: 'NODE_ENV=production\nPORT=3000',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Checkbox(
                    value: _restart,
                    onChanged: (v) => setState(() => _restart = v ?? true),
                  ),
                  const Text('자동 재시작 (restart: unless-stopped)'),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('취소')),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                    child: const Text('저장', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
