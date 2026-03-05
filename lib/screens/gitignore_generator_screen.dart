import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';

class GitignoreTemplate {
  final String name;
  final String category;
  final IconData icon;
  final List<String> patterns;

  const GitignoreTemplate({
    required this.name,
    required this.category,
    required this.icon,
    required this.patterns,
  });
}

class GitignoreGeneratorScreen extends StatefulWidget {
  const GitignoreGeneratorScreen({super.key});

  @override
  State<GitignoreGeneratorScreen> createState() => _GitignoreGeneratorScreenState();
}

class _GitignoreGeneratorScreenState extends State<GitignoreGeneratorScreen> {
  final Set<String> _selectedTemplates = {};
  final _customPatternsController = TextEditingController();
  String _generatedGitignore = '';

  final List<GitignoreTemplate> _templates = [
    // 언어/프레임워크
    const GitignoreTemplate(
      name: 'Flutter/Dart',
      category: '언어/프레임워크',
      icon: FontAwesomeIcons.mobile,
      patterns: [
        '# Flutter/Dart',
        '.dart_tool/',
        '.packages',
        'build/',
        '.flutter-plugins',
        '.flutter-plugins-dependencies',
        '*.iml',
        '.metadata',
        '.pub/',
        'pubspec.lock',
        '',
        '# Android',
        '**/android/.gradle/',
        '**/android/captures/',
        '**/android/local.properties',
        '**/android/**/GeneratedPluginRegistrant.java',
        '**/android/key.properties',
        '*.jks',
        '',
        '# iOS',
        '**/ios/**/*.mode1v3',
        '**/ios/**/*.mode2v3',
        '**/ios/**/*.moved-aside',
        '**/ios/**/*.pbxuser',
        '**/ios/**/*.perspectivev3',
        '**/ios/**/DerivedData/',
        '**/ios/.symlinks/',
        '**/ios/**/Pods/',
        '**/ios/**/.symlinks/',
        '**/ios/**/Flutter/Flutter.framework',
        '**/ios/**/Flutter/Flutter.podspec',
      ],
    ),
    const GitignoreTemplate(
      name: 'Node.js',
      category: '언어/프레임워크',
      icon: FontAwesomeIcons.nodeJs,
      patterns: [
        '# Node.js',
        'node_modules/',
        'npm-debug.log*',
        'yarn-debug.log*',
        'yarn-error.log*',
        '.npm',
        '.yarn-integrity',
        '.node_repl_history',
        '*.tgz',
        '.env',
        '.env.local',
        '.env.*.local',
        'dist/',
        'build/',
      ],
    ),
    const GitignoreTemplate(
      name: 'Python',
      category: '언어/프레임워크',
      icon: FontAwesomeIcons.python,
      patterns: [
        '# Python',
        '__pycache__/',
        '*.py[cod]',
        '*\$py.class',
        '*.so',
        '.Python',
        'build/',
        'develop-eggs/',
        'dist/',
        'downloads/',
        'eggs/',
        '.eggs/',
        'lib/',
        'lib64/',
        'parts/',
        'sdist/',
        'var/',
        'wheels/',
        '*.egg-info/',
        '.installed.cfg',
        '*.egg',
        '.venv/',
        'venv/',
        'ENV/',
        '.env',
        'pip-log.txt',
        '.pytest_cache/',
        '.coverage',
        'htmlcov/',
      ],
    ),
    const GitignoreTemplate(
      name: 'Java/Kotlin',
      category: '언어/프레임워크',
      icon: FontAwesomeIcons.java,
      patterns: [
        '# Java/Kotlin',
        '*.class',
        '*.log',
        '*.jar',
        '*.war',
        '*.nar',
        '*.ear',
        '*.zip',
        '*.tar.gz',
        '*.rar',
        'hs_err_pid*',
        '',
        '# Gradle',
        '.gradle/',
        '**/build/',
        '!src/**/build/',
        'gradle-app.setting',
        '!gradle-wrapper.jar',
        '.gradletasknamecache',
        '',
        '# Maven',
        'target/',
        'pom.xml.tag',
        'pom.xml.releaseBackup',
        'pom.xml.versionsBackup',
        'pom.xml.next',
      ],
    ),
    const GitignoreTemplate(
      name: 'Go',
      category: '언어/프레임워크',
      icon: FontAwesomeIcons.golang,
      patterns: [
        '# Go',
        '*.exe',
        '*.exe~',
        '*.dll',
        '*.so',
        '*.dylib',
        '*.test',
        '*.out',
        'vendor/',
        'go.work',
      ],
    ),
    const GitignoreTemplate(
      name: 'Rust',
      category: '언어/프레임워크',
      icon: FontAwesomeIcons.rust,
      patterns: [
        '# Rust',
        'debug/',
        'target/',
        '**/*.rs.bk',
        '*.pdb',
        'Cargo.lock',
      ],
    ),
    const GitignoreTemplate(
      name: 'Ruby',
      category: '언어/프레임워크',
      icon: FontAwesomeIcons.gem,
      patterns: [
        '# Ruby',
        '*.gem',
        '*.rbc',
        '/.config',
        '/coverage/',
        '/InstalledFiles',
        '/pkg/',
        '/spec/reports/',
        '/test/tmp/',
        '/test/version_tmp/',
        '/tmp/',
        '.byebug_history',
        '.bundle/',
        'vendor/bundle',
        'Gemfile.lock',
      ],
    ),
    const GitignoreTemplate(
      name: 'React/Next.js',
      category: '언어/프레임워크',
      icon: FontAwesomeIcons.react,
      patterns: [
        '# React/Next.js',
        'node_modules/',
        '/.next/',
        '/out/',
        '/build/',
        '.env*.local',
        'npm-debug.log*',
        'yarn-debug.log*',
        'yarn-error.log*',
        '.vercel',
      ],
    ),
    const GitignoreTemplate(
      name: 'Vue.js',
      category: '언어/프레임워크',
      icon: FontAwesomeIcons.vuejs,
      patterns: [
        '# Vue.js',
        'node_modules/',
        '/dist/',
        '.env.local',
        '.env.*.local',
        'npm-debug.log*',
        'yarn-debug.log*',
        'yarn-error.log*',
        '*.local',
      ],
    ),
    const GitignoreTemplate(
      name: 'Swift/iOS',
      category: '언어/프레임워크',
      icon: FontAwesomeIcons.apple,
      patterns: [
        '# Swift/iOS',
        '.DS_Store',
        '*.xcodeproj/*',
        '!*.xcodeproj/project.pbxproj',
        '!*.xcodeproj/xcshareddata/',
        '*.xcuserstate',
        'DerivedData/',
        '*.hmap',
        '*.ipa',
        '*.dSYM.zip',
        '*.dSYM',
        'Pods/',
        'Podfile.lock',
        'Carthage/Build/',
        '.swiftpm/',
      ],
    ),

    // IDE/에디터
    const GitignoreTemplate(
      name: 'Visual Studio Code',
      category: 'IDE/에디터',
      icon: FontAwesomeIcons.code,
      patterns: [
        '# VS Code',
        '.vscode/*',
        '!.vscode/settings.json',
        '!.vscode/tasks.json',
        '!.vscode/launch.json',
        '!.vscode/extensions.json',
        '*.code-workspace',
        '.history/',
      ],
    ),
    const GitignoreTemplate(
      name: 'IntelliJ IDEA',
      category: 'IDE/에디터',
      icon: FontAwesomeIcons.laptopCode,
      patterns: [
        '# IntelliJ IDEA',
        '.idea/',
        '*.iws',
        '*.iml',
        '*.ipr',
        'out/',
        '.idea_modules/',
      ],
    ),
    const GitignoreTemplate(
      name: 'Android Studio',
      category: 'IDE/에디터',
      icon: FontAwesomeIcons.android,
      patterns: [
        '# Android Studio',
        '.idea/',
        '*.iml',
        '.gradle/',
        'local.properties',
        '.DS_Store',
        '/build/',
        '/captures/',
        '.externalNativeBuild/',
        '.cxx/',
      ],
    ),
    const GitignoreTemplate(
      name: 'Xcode',
      category: 'IDE/에디터',
      icon: FontAwesomeIcons.apple,
      patterns: [
        '# Xcode',
        'build/',
        '*.pbxuser',
        '!default.pbxuser',
        '*.mode1v3',
        '!default.mode1v3',
        '*.mode2v3',
        '!default.mode2v3',
        '*.perspectivev3',
        '!default.perspectivev3',
        'xcuserdata/',
        '*.xccheckout',
        '*.moved-aside',
        'DerivedData/',
        '*.xcuserstate',
      ],
    ),
    const GitignoreTemplate(
      name: 'Visual Studio',
      category: 'IDE/에디터',
      icon: FontAwesomeIcons.microsoft,
      patterns: [
        '# Visual Studio',
        '.vs/',
        '*.suo',
        '*.user',
        '*.userosscache',
        '*.sln.docstates',
        '[Dd]ebug/',
        '[Dd]ebugPublic/',
        '[Rr]elease/',
        '[Rr]eleases/',
        'x64/',
        'x86/',
        '[Bb]in/',
        '[Oo]bj/',
        '*.cab',
        '*.msi',
        '*.msm',
        '*.msp',
      ],
    ),
    const GitignoreTemplate(
      name: 'Vim',
      category: 'IDE/에디터',
      icon: FontAwesomeIcons.terminal,
      patterns: [
        '# Vim',
        '[._]*.s[a-v][a-z]',
        '[._]*.sw[a-p]',
        '[._]s[a-rt-v][a-z]',
        '[._]ss[a-gi-z]',
        '[._]sw[a-p]',
        'Session.vim',
        'Sessionx.vim',
        '.netrwhist',
        '*~',
        'tags',
      ],
    ),

    // 운영체제
    const GitignoreTemplate(
      name: 'macOS',
      category: '운영체제',
      icon: FontAwesomeIcons.apple,
      patterns: [
        '# macOS',
        '.DS_Store',
        '.AppleDouble',
        '.LSOverride',
        '._*',
        '.DocumentRevisions-V100',
        '.fseventsd',
        '.Spotlight-V100',
        '.TemporaryItems',
        '.Trashes',
        '.VolumeIcon.icns',
        '.com.apple.timemachine.donotpresent',
        '.AppleDB',
        '.AppleDesktop',
        'Network Trash Folder',
        'Temporary Items',
        '.apdisk',
      ],
    ),
    const GitignoreTemplate(
      name: 'Windows',
      category: '운영체제',
      icon: FontAwesomeIcons.windows,
      patterns: [
        '# Windows',
        'Thumbs.db',
        'Thumbs.db:encryptable',
        'ehthumbs.db',
        'ehthumbs_vista.db',
        '*.stackdump',
        '[Dd]esktop.ini',
        '\$RECYCLE.BIN/',
        '*.cab',
        '*.msi',
        '*.msix',
        '*.msm',
        '*.msp',
        '*.lnk',
      ],
    ),
    const GitignoreTemplate(
      name: 'Linux',
      category: '운영체제',
      icon: FontAwesomeIcons.linux,
      patterns: [
        '# Linux',
        '*~',
        '.fuse_hidden*',
        '.directory',
        '.Trash-*',
        '.nfs*',
      ],
    ),

    // 기타
    const GitignoreTemplate(
      name: '환경 변수',
      category: '기타',
      icon: FontAwesomeIcons.key,
      patterns: [
        '# Environment Variables',
        '.env',
        '.env.local',
        '.env.development.local',
        '.env.test.local',
        '.env.production.local',
        '.env*.local',
        '*.env',
        'config.local.js',
        'secrets.json',
        'credentials.json',
      ],
    ),
    const GitignoreTemplate(
      name: '로그 파일',
      category: '기타',
      icon: FontAwesomeIcons.fileLines,
      patterns: [
        '# Logs',
        'logs/',
        '*.log',
        'npm-debug.log*',
        'yarn-debug.log*',
        'yarn-error.log*',
        'lerna-debug.log*',
        '.pnpm-debug.log*',
      ],
    ),
    const GitignoreTemplate(
      name: 'Docker',
      category: '기타',
      icon: FontAwesomeIcons.docker,
      patterns: [
        '# Docker',
        '.docker/',
        'docker-compose.override.yml',
        '.dockerignore',
      ],
    ),
    const GitignoreTemplate(
      name: 'Terraform',
      category: '기타',
      icon: FontAwesomeIcons.cloud,
      patterns: [
        '# Terraform',
        '.terraform/',
        '*.tfstate',
        '*.tfstate.*',
        'crash.log',
        '*.tfvars',
        'override.tf',
        'override.tf.json',
        '*_override.tf',
        '*_override.tf.json',
      ],
    ),
  ];

  Map<String, List<GitignoreTemplate>> get _groupedTemplates {
    final grouped = <String, List<GitignoreTemplate>>{};
    for (var template in _templates) {
      grouped.putIfAbsent(template.category, () => []).add(template);
    }
    return grouped;
  }

  void _generateGitignore() {
    final selectedTemplates = _templates.where((t) => _selectedTemplates.contains(t.name));

    StringBuffer sb = StringBuffer();
    sb.writeln('# Generated by DevHub .gitignore Generator');
    sb.writeln('# https://devhub.app');
    sb.writeln();

    for (var template in selectedTemplates) {
      for (var pattern in template.patterns) {
        sb.writeln(pattern);
      }
      sb.writeln();
    }

    // 커스텀 패턴 추가
    if (_customPatternsController.text.trim().isNotEmpty) {
      sb.writeln('# Custom patterns');
      sb.writeln(_customPatternsController.text.trim());
      sb.writeln();
    }

    setState(() {
      _generatedGitignore = sb.toString().trim();
    });
  }

  void _copyGitignore() {
    if (_generatedGitignore.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: _generatedGitignore));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('.gitignore가 클립보드에 복사되었습니다')),
      );
    }
  }

  void _clearAll() {
    setState(() {
      _selectedTemplates.clear();
      _customPatternsController.clear();
      _generatedGitignore = '';
    });
  }

  void _selectPreset(String preset) {
    setState(() {
      _selectedTemplates.clear();
      switch (preset) {
        case 'flutter':
          _selectedTemplates.addAll(['Flutter/Dart', 'Android Studio', 'Xcode', 'macOS', 'Windows', '환경 변수']);
          break;
        case 'node':
          _selectedTemplates.addAll(['Node.js', 'Visual Studio Code', 'macOS', 'Windows', '환경 변수', '로그 파일']);
          break;
        case 'python':
          _selectedTemplates.addAll(['Python', 'Visual Studio Code', 'macOS', 'Windows', '환경 변수']);
          break;
        case 'java':
          _selectedTemplates.addAll(['Java/Kotlin', 'IntelliJ IDEA', 'macOS', 'Windows', '환경 변수']);
          break;
      }
    });
  }

  @override
  void dispose() {
    _customPatternsController.dispose();
    super.dispose();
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
                    color: Colors.grey.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const FaIcon(
                    FontAwesomeIcons.fileCircleXmark,
                    color: Colors.grey,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '.gitignore 생성기',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '프로젝트에 맞는 .gitignore 파일을 생성합니다',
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

            // 프리셋 버튼
            Container(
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
                    '빠른 시작 프리셋',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildPresetButton('Flutter', 'flutter', Colors.blue),
                      _buildPresetButton('Node.js', 'node', Colors.green),
                      _buildPresetButton('Python', 'python', Colors.yellow.shade700),
                      _buildPresetButton('Java/Kotlin', 'java', Colors.orange),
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
                  Expanded(flex: 2, child: _buildTemplateSelector()),
                  const SizedBox(width: 24),
                  Expanded(flex: 1, child: _buildOutputSection()),
                ],
              )
            else
              Column(
                children: [
                  _buildTemplateSelector(),
                  const SizedBox(height: 24),
                  _buildOutputSection(),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPresetButton(String label, String preset, Color color) {
    return ElevatedButton(
      onPressed: () => _selectPreset(preset),
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.1),
        foregroundColor: color,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: color.withValues(alpha: 0.3)),
        ),
      ),
      child: Text(label),
    );
  }

  Widget _buildTemplateSelector() {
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
                '템플릿 선택 (${_selectedTemplates.length}개 선택됨)',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              TextButton.icon(
                onPressed: _clearAll,
                icon: const FaIcon(FontAwesomeIcons.trash, size: 14),
                label: const Text('초기화'),
                style: TextButton.styleFrom(foregroundColor: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 카테고리별 템플릿
          ..._groupedTemplates.entries.map((entry) => _buildCategorySection(entry.key, entry.value)),

          const SizedBox(height: 20),

          // 커스텀 패턴 입력
          const Text(
            '커스텀 패턴 (선택사항)',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _customPatternsController,
            maxLines: 4,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: '# 커스텀 패턴\nmy-folder/\n*.custom',
              hintStyle: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.5)),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
          const SizedBox(height: 16),

          // 생성 버튼
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _selectedTemplates.isEmpty ? null : _generateGitignore,
              icon: const FaIcon(FontAwesomeIcons.fileCode, size: 16),
              label: const Text('.gitignore 생성'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade700,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade300,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(String category, List<GitignoreTemplate> templates) {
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

  Widget _buildTemplateChip(GitignoreTemplate template) {
    final isSelected = _selectedTemplates.contains(template.name);

    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FaIcon(template.icon, size: 12, color: isSelected ? Colors.white : AppColors.textSecondary),
          const SizedBox(width: 6),
          Text(template.name),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          if (selected) {
            _selectedTemplates.add(template.name);
          } else {
            _selectedTemplates.remove(template.name);
          }
        });
      },
      selectedColor: Colors.grey.shade700,
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
        fontSize: 13,
      ),
      backgroundColor: AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: isSelected ? Colors.grey.shade700 : AppColors.border),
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
                '.gitignore',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              if (_generatedGitignore.isNotEmpty)
                TextButton.icon(
                  onPressed: _copyGitignore,
                  icon: const FaIcon(FontAwesomeIcons.copy, size: 14),
                  label: const Text('복사'),
                  style: TextButton.styleFrom(foregroundColor: Colors.grey.shade700),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 400, maxHeight: 600),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(8),
            ),
            child: SingleChildScrollView(
              child: SelectableText(
                _generatedGitignore.isEmpty
                    ? '# 템플릿을 선택하고 생성 버튼을 클릭하세요'
                    : _generatedGitignore,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  color: _generatedGitignore.isEmpty ? Colors.grey[600] : const Color(0xFFD4D4D4),
                  height: 1.5,
                ),
              ),
            ),
          ),
          if (_generatedGitignore.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                _buildStatBadge('줄 수', '${_generatedGitignore.split('\n').length}'),
                const SizedBox(width: 12),
                _buildStatBadge('크기', '${(_generatedGitignore.length / 1024).toStringAsFixed(2)} KB'),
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
        color: Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          const SizedBox(width: 6),
          Text(value, style: TextStyle(color: Colors.grey.shade700, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
