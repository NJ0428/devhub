import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';

class EnvVariable {
  String key;
  String value;
  String? comment;
  bool isSecret;

  EnvVariable({
    required this.key,
    required this.value,
    this.comment,
    this.isSecret = false,
  });
}

class EnvTemplate {
  final String name;
  final String category;
  final IconData icon;
  final Color color;
  final List<EnvVariable> variables;

  const EnvTemplate({
    required this.name,
    required this.category,
    required this.icon,
    required this.color,
    required this.variables,
  });
}

class EnvGeneratorScreen extends StatefulWidget {
  const EnvGeneratorScreen({super.key});

  @override
  State<EnvGeneratorScreen> createState() => _EnvGeneratorScreenState();
}

class _EnvGeneratorScreenState extends State<EnvGeneratorScreen> {
  final List<EnvVariable> _variables = [];
  String _generatedEnv = '';
  String _outputFormat = '.env';
  bool _includeComments = true;
  bool _maskSecrets = false;

  final List<String> _outputFormats = ['.env', 'Docker', 'Shell Export', 'JSON', 'YAML', 'Properties'];

  final List<EnvTemplate> _templates = [
    // 데이터베이스
    EnvTemplate(
      name: 'MySQL',
      category: '데이터베이스',
      icon: FontAwesomeIcons.database,
      color: Colors.blue,
      variables: [
        EnvVariable(key: 'DB_CONNECTION', value: 'mysql', comment: 'Database driver'),
        EnvVariable(key: 'DB_HOST', value: 'localhost', comment: 'Database host'),
        EnvVariable(key: 'DB_PORT', value: '3306', comment: 'Database port'),
        EnvVariable(key: 'DB_DATABASE', value: 'myapp', comment: 'Database name'),
        EnvVariable(key: 'DB_USERNAME', value: 'root', comment: 'Database user'),
        EnvVariable(key: 'DB_PASSWORD', value: 'password', comment: 'Database password', isSecret: true),
      ],
    ),
    EnvTemplate(
      name: 'PostgreSQL',
      category: '데이터베이스',
      icon: FontAwesomeIcons.database,
      color: Colors.indigo,
      variables: [
        EnvVariable(key: 'DB_CONNECTION', value: 'pgsql', comment: 'Database driver'),
        EnvVariable(key: 'DB_HOST', value: 'localhost', comment: 'Database host'),
        EnvVariable(key: 'DB_PORT', value: '5432', comment: 'Database port'),
        EnvVariable(key: 'DB_DATABASE', value: 'myapp', comment: 'Database name'),
        EnvVariable(key: 'DB_USERNAME', value: 'postgres', comment: 'Database user'),
        EnvVariable(key: 'DB_PASSWORD', value: 'password', comment: 'Database password', isSecret: true),
        EnvVariable(key: 'DB_SCHEMA', value: 'public', comment: 'Database schema'),
      ],
    ),
    EnvTemplate(
      name: 'MongoDB',
      category: '데이터베이스',
      icon: FontAwesomeIcons.leaf,
      color: Colors.green,
      variables: [
        EnvVariable(key: 'MONGO_URI', value: 'mongodb://localhost:27017/myapp', comment: 'MongoDB connection string'),
        EnvVariable(key: 'MONGO_DB_NAME', value: 'myapp', comment: 'Database name'),
        EnvVariable(key: 'MONGO_USERNAME', value: 'admin', comment: 'MongoDB user'),
        EnvVariable(key: 'MONGO_PASSWORD', value: 'password', comment: 'MongoDB password', isSecret: true),
      ],
    ),
    EnvTemplate(
      name: 'Redis',
      category: '데이터베이스',
      icon: FontAwesomeIcons.bolt,
      color: Colors.red,
      variables: [
        EnvVariable(key: 'REDIS_HOST', value: 'localhost', comment: 'Redis host'),
        EnvVariable(key: 'REDIS_PORT', value: '6379', comment: 'Redis port'),
        EnvVariable(key: 'REDIS_PASSWORD', value: '', comment: 'Redis password (optional)', isSecret: true),
        EnvVariable(key: 'REDIS_DB', value: '0', comment: 'Redis database number'),
      ],
    ),

    // 앱 설정
    EnvTemplate(
      name: 'Node.js 앱',
      category: '앱 설정',
      icon: FontAwesomeIcons.nodeJs,
      color: Colors.green.shade700,
      variables: [
        EnvVariable(key: 'NODE_ENV', value: 'development', comment: 'Node environment'),
        EnvVariable(key: 'PORT', value: '3000', comment: 'Application port'),
        EnvVariable(key: 'HOST', value: '0.0.0.0', comment: 'Application host'),
        EnvVariable(key: 'LOG_LEVEL', value: 'debug', comment: 'Logging level'),
      ],
    ),
    EnvTemplate(
      name: 'Django 앱',
      category: '앱 설정',
      icon: FontAwesomeIcons.python,
      color: Colors.green.shade800,
      variables: [
        EnvVariable(key: 'DJANGO_SECRET_KEY', value: 'your-secret-key-here', comment: 'Django secret key', isSecret: true),
        EnvVariable(key: 'DJANGO_DEBUG', value: 'True', comment: 'Debug mode'),
        EnvVariable(key: 'DJANGO_ALLOWED_HOSTS', value: 'localhost,127.0.0.1', comment: 'Allowed hosts'),
        EnvVariable(key: 'DJANGO_SETTINGS_MODULE', value: 'config.settings', comment: 'Settings module'),
      ],
    ),
    EnvTemplate(
      name: 'Laravel 앱',
      category: '앱 설정',
      icon: FontAwesomeIcons.laravel,
      color: Colors.red.shade600,
      variables: [
        EnvVariable(key: 'APP_NAME', value: 'MyApp', comment: 'Application name'),
        EnvVariable(key: 'APP_ENV', value: 'local', comment: 'Application environment'),
        EnvVariable(key: 'APP_KEY', value: 'base64:...', comment: 'Application key', isSecret: true),
        EnvVariable(key: 'APP_DEBUG', value: 'true', comment: 'Debug mode'),
        EnvVariable(key: 'APP_URL', value: 'http://localhost', comment: 'Application URL'),
      ],
    ),
    EnvTemplate(
      name: 'Next.js 앱',
      category: '앱 설정',
      icon: FontAwesomeIcons.react,
      color: Colors.grey.shade800,
      variables: [
        EnvVariable(key: 'NEXT_PUBLIC_API_URL', value: 'http://localhost:3001', comment: 'Public API URL'),
        EnvVariable(key: 'NEXT_PUBLIC_APP_NAME', value: 'MyApp', comment: 'Public app name'),
        EnvVariable(key: 'API_SECRET', value: 'secret', comment: 'Server-side API secret', isSecret: true),
      ],
    ),

    // 인증
    EnvTemplate(
      name: 'JWT 인증',
      category: '인증',
      icon: FontAwesomeIcons.key,
      color: Colors.amber,
      variables: [
        EnvVariable(key: 'JWT_SECRET', value: 'your-jwt-secret-key', comment: 'JWT signing secret', isSecret: true),
        EnvVariable(key: 'JWT_EXPIRES_IN', value: '7d', comment: 'Token expiration'),
        EnvVariable(key: 'JWT_REFRESH_EXPIRES_IN', value: '30d', comment: 'Refresh token expiration'),
        EnvVariable(key: 'JWT_ALGORITHM', value: 'HS256', comment: 'JWT algorithm'),
      ],
    ),
    EnvTemplate(
      name: 'OAuth (Google)',
      category: '인증',
      icon: FontAwesomeIcons.google,
      color: Colors.red,
      variables: [
        EnvVariable(key: 'GOOGLE_CLIENT_ID', value: 'your-client-id.apps.googleusercontent.com', comment: 'Google OAuth client ID'),
        EnvVariable(key: 'GOOGLE_CLIENT_SECRET', value: 'your-client-secret', comment: 'Google OAuth client secret', isSecret: true),
        EnvVariable(key: 'GOOGLE_CALLBACK_URL', value: 'http://localhost:3000/auth/google/callback', comment: 'OAuth callback URL'),
      ],
    ),
    EnvTemplate(
      name: 'OAuth (GitHub)',
      category: '인증',
      icon: FontAwesomeIcons.github,
      color: Colors.grey.shade900,
      variables: [
        EnvVariable(key: 'GITHUB_CLIENT_ID', value: 'your-client-id', comment: 'GitHub OAuth client ID'),
        EnvVariable(key: 'GITHUB_CLIENT_SECRET', value: 'your-client-secret', comment: 'GitHub OAuth client secret', isSecret: true),
        EnvVariable(key: 'GITHUB_CALLBACK_URL', value: 'http://localhost:3000/auth/github/callback', comment: 'OAuth callback URL'),
      ],
    ),

    // 외부 서비스
    EnvTemplate(
      name: 'AWS',
      category: '외부 서비스',
      icon: FontAwesomeIcons.aws,
      color: Colors.orange,
      variables: [
        EnvVariable(key: 'AWS_ACCESS_KEY_ID', value: 'your-access-key', comment: 'AWS access key', isSecret: true),
        EnvVariable(key: 'AWS_SECRET_ACCESS_KEY', value: 'your-secret-key', comment: 'AWS secret key', isSecret: true),
        EnvVariable(key: 'AWS_DEFAULT_REGION', value: 'ap-northeast-2', comment: 'AWS region'),
        EnvVariable(key: 'AWS_BUCKET', value: 'my-bucket', comment: 'S3 bucket name'),
      ],
    ),
    EnvTemplate(
      name: 'Stripe',
      category: '외부 서비스',
      icon: FontAwesomeIcons.stripe,
      color: Colors.purple,
      variables: [
        EnvVariable(key: 'STRIPE_PUBLIC_KEY', value: 'pk_test_...', comment: 'Stripe publishable key'),
        EnvVariable(key: 'STRIPE_SECRET_KEY', value: 'sk_test_...', comment: 'Stripe secret key', isSecret: true),
        EnvVariable(key: 'STRIPE_WEBHOOK_SECRET', value: 'whsec_...', comment: 'Stripe webhook secret', isSecret: true),
      ],
    ),
    EnvTemplate(
      name: 'SendGrid',
      category: '외부 서비스',
      icon: FontAwesomeIcons.envelope,
      color: Colors.blue,
      variables: [
        EnvVariable(key: 'SENDGRID_API_KEY', value: 'SG.xxx', comment: 'SendGrid API key', isSecret: true),
        EnvVariable(key: 'MAIL_FROM_ADDRESS', value: 'noreply@example.com', comment: 'Default from address'),
        EnvVariable(key: 'MAIL_FROM_NAME', value: 'MyApp', comment: 'Default from name'),
      ],
    ),
    EnvTemplate(
      name: 'OpenAI',
      category: '외부 서비스',
      icon: FontAwesomeIcons.robot,
      color: Colors.teal,
      variables: [
        EnvVariable(key: 'OPENAI_API_KEY', value: 'sk-...', comment: 'OpenAI API key', isSecret: true),
        EnvVariable(key: 'OPENAI_ORG_ID', value: 'org-...', comment: 'OpenAI organization ID'),
        EnvVariable(key: 'OPENAI_MODEL', value: 'gpt-4', comment: 'Default model'),
      ],
    ),
    EnvTemplate(
      name: 'Firebase',
      category: '외부 서비스',
      icon: FontAwesomeIcons.fire,
      color: Colors.amber.shade700,
      variables: [
        EnvVariable(key: 'FIREBASE_API_KEY', value: 'your-api-key', comment: 'Firebase API key', isSecret: true),
        EnvVariable(key: 'FIREBASE_AUTH_DOMAIN', value: 'your-app.firebaseapp.com', comment: 'Auth domain'),
        EnvVariable(key: 'FIREBASE_PROJECT_ID', value: 'your-project-id', comment: 'Project ID'),
        EnvVariable(key: 'FIREBASE_STORAGE_BUCKET', value: 'your-app.appspot.com', comment: 'Storage bucket'),
      ],
    ),

    // 이메일
    EnvTemplate(
      name: 'SMTP',
      category: '이메일',
      icon: FontAwesomeIcons.envelopeOpenText,
      color: Colors.cyan,
      variables: [
        EnvVariable(key: 'MAIL_MAILER', value: 'smtp', comment: 'Mail driver'),
        EnvVariable(key: 'MAIL_HOST', value: 'smtp.mailtrap.io', comment: 'SMTP host'),
        EnvVariable(key: 'MAIL_PORT', value: '587', comment: 'SMTP port'),
        EnvVariable(key: 'MAIL_USERNAME', value: 'username', comment: 'SMTP username'),
        EnvVariable(key: 'MAIL_PASSWORD', value: 'password', comment: 'SMTP password', isSecret: true),
        EnvVariable(key: 'MAIL_ENCRYPTION', value: 'tls', comment: 'Encryption type'),
      ],
    ),
  ];

  Map<String, List<EnvTemplate>> get _groupedTemplates {
    final grouped = <String, List<EnvTemplate>>{};
    for (var template in _templates) {
      grouped.putIfAbsent(template.category, () => []).add(template);
    }
    return grouped;
  }

  void _addTemplate(EnvTemplate template) {
    setState(() {
      for (var variable in template.variables) {
        // 중복 키 체크
        if (!_variables.any((v) => v.key == variable.key)) {
          _variables.add(EnvVariable(
            key: variable.key,
            value: variable.value,
            comment: variable.comment,
            isSecret: variable.isSecret,
          ));
        }
      }
    });
  }

  void _addCustomVariable() {
    showDialog(
      context: context,
      builder: (context) => _VariableDialog(
        existingKeys: _variables.map((v) => v.key).toList(),
        onSave: (variable) {
          setState(() {
            _variables.add(variable);
          });
        },
      ),
    );
  }

  void _editVariable(int index) {
    showDialog(
      context: context,
      builder: (context) => _VariableDialog(
        variable: _variables[index],
        existingKeys: _variables.where((v) => v != _variables[index]).map((v) => v.key).toList(),
        onSave: (variable) {
          setState(() {
            _variables[index] = variable;
          });
        },
      ),
    );
  }

  void _removeVariable(int index) {
    setState(() {
      _variables.removeAt(index);
    });
  }

  void _generateEnv() {
    if (_variables.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('최소 하나의 환경변수를 추가하세요')),
      );
      return;
    }

    String result;
    switch (_outputFormat) {
      case '.env':
        result = _generateDotEnv();
        break;
      case 'Docker':
        result = _generateDocker();
        break;
      case 'Shell Export':
        result = _generateShellExport();
        break;
      case 'JSON':
        result = _generateJson();
        break;
      case 'YAML':
        result = _generateYaml();
        break;
      case 'Properties':
        result = _generateProperties();
        break;
      default:
        result = _generateDotEnv();
    }

    setState(() {
      _generatedEnv = result;
    });
  }

  String _getValue(EnvVariable v) {
    if (_maskSecrets && v.isSecret) {
      return '********';
    }
    return v.value;
  }

  String _generateDotEnv() {
    StringBuffer sb = StringBuffer();
    sb.writeln('# Generated by DevHub Environment Variable Generator');
    sb.writeln();

    for (var v in _variables) {
      if (_includeComments && v.comment != null && v.comment!.isNotEmpty) {
        sb.writeln('# ${v.comment}');
      }
      final value = _getValue(v);
      // 값에 공백이나 특수문자가 있으면 따옴표로 감싸기
      if (value.contains(' ') || value.contains('#') || value.contains('"')) {
        sb.writeln('${v.key}="${value.replaceAll('"', '\\"')}"');
      } else {
        sb.writeln('${v.key}=$value');
      }
    }
    return sb.toString().trim();
  }

  String _generateDocker() {
    StringBuffer sb = StringBuffer();
    sb.writeln('# Docker environment variables');
    sb.writeln('# Use with: docker run --env-file .env');
    sb.writeln();

    for (var v in _variables) {
      if (_includeComments && v.comment != null && v.comment!.isNotEmpty) {
        sb.writeln('# ${v.comment}');
      }
      sb.writeln('${v.key}=${_getValue(v)}');
    }
    return sb.toString().trim();
  }

  String _generateShellExport() {
    StringBuffer sb = StringBuffer();
    sb.writeln('#!/bin/bash');
    sb.writeln('# Generated by DevHub Environment Variable Generator');
    sb.writeln();

    for (var v in _variables) {
      if (_includeComments && v.comment != null && v.comment!.isNotEmpty) {
        sb.writeln('# ${v.comment}');
      }
      final value = _getValue(v);
      sb.writeln('export ${v.key}="${value.replaceAll('"', '\\"')}"');
    }
    return sb.toString().trim();
  }

  String _generateJson() {
    StringBuffer sb = StringBuffer();
    sb.writeln('{');
    final entries = _variables.asMap().entries.toList();
    for (var entry in entries) {
      final v = entry.value;
      final isLast = entry.key == entries.length - 1;
      final value = _getValue(v);
      final escapedValue = value.replaceAll('\\', '\\\\').replaceAll('"', '\\"');
      sb.writeln('  "${v.key}": "$escapedValue"${isLast ? '' : ','}');
    }
    sb.writeln('}');
    return sb.toString().trim();
  }

  String _generateYaml() {
    StringBuffer sb = StringBuffer();
    sb.writeln('# Generated by DevHub Environment Variable Generator');
    sb.writeln();

    for (var v in _variables) {
      if (_includeComments && v.comment != null && v.comment!.isNotEmpty) {
        sb.writeln('# ${v.comment}');
      }
      final value = _getValue(v);
      // YAML에서 특수문자 처리
      if (value.contains(':') || value.contains('#') || value.startsWith(' ')) {
        sb.writeln('${v.key}: "$value"');
      } else {
        sb.writeln('${v.key}: $value');
      }
    }
    return sb.toString().trim();
  }

  String _generateProperties() {
    StringBuffer sb = StringBuffer();
    sb.writeln('# Generated by DevHub Environment Variable Generator');
    sb.writeln();

    for (var v in _variables) {
      if (_includeComments && v.comment != null && v.comment!.isNotEmpty) {
        sb.writeln('# ${v.comment}');
      }
      sb.writeln('${v.key}=${_getValue(v)}');
    }
    return sb.toString().trim();
  }

  void _copyEnv() {
    if (_generatedEnv.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: _generatedEnv));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('환경변수가 클립보드에 복사되었습니다')),
      );
    }
  }

  void _clearAll() {
    setState(() {
      _variables.clear();
      _generatedEnv = '';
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
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const FaIcon(
                    FontAwesomeIcons.fileShield,
                    color: Colors.green,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '환경변수 생성기',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '프로젝트의 환경변수 파일을 생성합니다',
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
              child: Wrap(
                spacing: 24,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('출력 형식:', style: TextStyle(color: AppColors.textSecondary)),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 140,
                        child: DropdownButtonFormField<String>(
                          value: _outputFormat,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            filled: true,
                            fillColor: AppColors.background,
                          ),
                          items: _outputFormats.map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
                          onChanged: (v) => setState(() => _outputFormat = v!),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Checkbox(
                        value: _includeComments,
                        onChanged: (v) => setState(() => _includeComments = v ?? true),
                        activeColor: Colors.green,
                      ),
                      const Text('주석 포함', style: TextStyle(color: AppColors.textSecondary)),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Checkbox(
                        value: _maskSecrets,
                        onChanged: (v) => setState(() => _maskSecrets = v ?? false),
                        activeColor: Colors.green,
                      ),
                      const Text('비밀값 마스킹', style: TextStyle(color: AppColors.textSecondary)),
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
                  Expanded(flex: 2, child: _buildVariableEditor()),
                  const SizedBox(width: 24),
                  Expanded(flex: 1, child: _buildOutputSection()),
                ],
              )
            else
              Column(
                children: [
                  _buildVariableEditor(),
                  const SizedBox(height: 24),
                  _buildOutputSection(),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildVariableEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 템플릿 선택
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
                '템플릿',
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

        // 변수 목록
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
                    '환경변수 (${_variables.length})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed: _addCustomVariable,
                        icon: const FaIcon(FontAwesomeIcons.plus, size: 14),
                        label: const Text('추가'),
                        style: TextButton.styleFrom(foregroundColor: Colors.green),
                      ),
                      if (_variables.isNotEmpty)
                        TextButton.icon(
                          onPressed: _clearAll,
                          icon: const FaIcon(FontAwesomeIcons.trash, size: 14),
                          label: const Text('초기화'),
                          style: TextButton.styleFrom(foregroundColor: Colors.red),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_variables.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text(
                      '템플릿을 선택하거나 직접 변수를 추가하세요',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              else
                ...List.generate(_variables.length, (index) => _buildVariableItem(index)),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _variables.isEmpty ? null : _generateEnv,
                  icon: const FaIcon(FontAwesomeIcons.fileCode, size: 16),
                  label: const Text('환경변수 파일 생성'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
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

  Widget _buildCategorySection(String category, List<EnvTemplate> templates) {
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

  Widget _buildTemplateChip(EnvTemplate template) {
    return ActionChip(
      avatar: FaIcon(template.icon, size: 14, color: template.color),
      label: Text(template.name),
      onPressed: () => _addTemplate(template),
      backgroundColor: template.color.withValues(alpha: 0.1),
      side: BorderSide(color: template.color.withValues(alpha: 0.3)),
      labelStyle: TextStyle(color: template.color, fontWeight: FontWeight.w500),
    );
  }

  Widget _buildVariableItem(int index) {
    final variable = _variables[index];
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
          if (variable.isSecret)
            Container(
              margin: const EdgeInsets.only(right: 8),
              child: const FaIcon(FontAwesomeIcons.lock, size: 12, color: Colors.amber),
            ),
          Expanded(
            flex: 2,
            child: Text(
              variable.key,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontFamily: 'monospace',
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              variable.isSecret && _maskSecrets ? '********' : variable.value,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                color: variable.isSecret ? Colors.amber.shade700 : AppColors.textSecondary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const FaIcon(FontAwesomeIcons.pen, size: 14),
            onPressed: () => _editVariable(index),
            color: Colors.grey,
            tooltip: '편집',
          ),
          IconButton(
            icon: const FaIcon(FontAwesomeIcons.trash, size: 14),
            onPressed: () => _removeVariable(index),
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
              Text(
                _outputFormat,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              if (_generatedEnv.isNotEmpty)
                TextButton.icon(
                  onPressed: _copyEnv,
                  icon: const FaIcon(FontAwesomeIcons.copy, size: 14),
                  label: const Text('복사'),
                  style: TextButton.styleFrom(foregroundColor: Colors.green),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 400),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(8),
            ),
            child: SingleChildScrollView(
              child: SelectableText(
                _generatedEnv.isEmpty
                    ? '# 환경변수를 추가하고 생성 버튼을 클릭하세요'
                    : _generatedEnv,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  color: _generatedEnv.isEmpty ? Colors.grey[600] : const Color(0xFFD4D4D4),
                  height: 1.5,
                ),
              ),
            ),
          ),
          if (_generatedEnv.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                _buildStatBadge('변수 수', '${_variables.length}'),
                const SizedBox(width: 12),
                _buildStatBadge('비밀값', '${_variables.where((v) => v.isSecret).length}'),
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
        color: Colors.green.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          const SizedBox(width: 6),
          Text(value, style: const TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// 변수 편집 다이얼로그
class _VariableDialog extends StatefulWidget {
  final EnvVariable? variable;
  final List<String> existingKeys;
  final Function(EnvVariable) onSave;

  const _VariableDialog({
    this.variable,
    required this.existingKeys,
    required this.onSave,
  });

  @override
  State<_VariableDialog> createState() => _VariableDialogState();
}

class _VariableDialogState extends State<_VariableDialog> {
  late TextEditingController _keyController;
  late TextEditingController _valueController;
  late TextEditingController _commentController;
  late bool _isSecret;

  @override
  void initState() {
    super.initState();
    _keyController = TextEditingController(text: widget.variable?.key ?? '');
    _valueController = TextEditingController(text: widget.variable?.value ?? '');
    _commentController = TextEditingController(text: widget.variable?.comment ?? '');
    _isSecret = widget.variable?.isSecret ?? false;
  }

  void _save() {
    final key = _keyController.text.trim().toUpperCase().replaceAll(' ', '_');
    if (key.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('키를 입력하세요')),
      );
      return;
    }

    if (widget.variable == null && widget.existingKeys.contains(key)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('이미 존재하는 키입니다')),
      );
      return;
    }

    widget.onSave(EnvVariable(
      key: key,
      value: _valueController.text,
      comment: _commentController.text.isEmpty ? null : _commentController.text,
      isSecret: _isSecret,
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
            Text(
              widget.variable == null ? '환경변수 추가' : '환경변수 편집',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _keyController,
              decoration: const InputDecoration(
                labelText: '키 (예: DATABASE_URL)',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _valueController,
              decoration: const InputDecoration(
                labelText: '값',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _commentController,
              decoration: const InputDecoration(
                labelText: '주석 (선택)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Checkbox(
                  value: _isSecret,
                  onChanged: (v) => setState(() => _isSecret = v ?? false),
                ),
                const Text('비밀값 (API 키, 비밀번호 등)'),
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
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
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
