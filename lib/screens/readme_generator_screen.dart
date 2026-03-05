import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';

class BadgeInfo {
  final String name;
  final String label;
  final String color;
  bool isSelected;

  BadgeInfo({
    required this.name,
    required this.label,
    required this.color,
    this.isSelected = false,
  });
}

class ReadmeGeneratorScreen extends StatefulWidget {
  const ReadmeGeneratorScreen({super.key});

  @override
  State<ReadmeGeneratorScreen> createState() => _ReadmeGeneratorScreenState();
}

class _ReadmeGeneratorScreenState extends State<ReadmeGeneratorScreen> {
  final _projectNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _techStackController = TextEditingController();
  final _installationController = TextEditingController();
  final _usageController = TextEditingController();
  final _featuresController = TextEditingController();
  final _contributingController = TextEditingController();
  final _authorController = TextEditingController();
  final _githubUrlController = TextEditingController();

  String _selectedLicense = 'MIT';
  String _generatedReadme = '';

  final List<String> _licenses = [
    'MIT',
    'Apache 2.0',
    'GPL 3.0',
    'BSD 3-Clause',
    'ISC',
    'None',
  ];

  late List<BadgeInfo> _badges;

  @override
  void initState() {
    super.initState();
    _badges = [
      BadgeInfo(name: 'license', label: 'License', color: 'blue'),
      BadgeInfo(name: 'version', label: 'Version', color: 'green'),
      BadgeInfo(name: 'build', label: 'Build', color: 'brightgreen'),
      BadgeInfo(name: 'coverage', label: 'Coverage', color: 'yellow'),
      BadgeInfo(name: 'downloads', label: 'Downloads', color: 'purple'),
      BadgeInfo(name: 'stars', label: 'Stars', color: 'orange'),
    ];
  }

  @override
  void dispose() {
    _projectNameController.dispose();
    _descriptionController.dispose();
    _techStackController.dispose();
    _installationController.dispose();
    _usageController.dispose();
    _featuresController.dispose();
    _contributingController.dispose();
    _authorController.dispose();
    _githubUrlController.dispose();
    super.dispose();
  }

  final List<Map<String, dynamic>> _templates = [
    {
      'name': '기본 프로젝트',
      'data': {
        'projectName': 'My Project',
        'description': '프로젝트에 대한 간단한 설명을 입력하세요.',
        'techStack': 'JavaScript, React, Node.js',
        'installation': 'npm install',
        'usage': 'npm start',
        'features': '• 주요 기능 1\n• 주요 기능 2\n• 주요 기능 3',
        'contributing': '1. Fork the Project\n2. Create your Feature Branch\n3. Commit your Changes\n4. Push to the Branch\n5. Open a Pull Request',
        'author': 'Your Name',
      },
    },
    {
      'name': 'npm 패키지',
      'data': {
        'projectName': 'my-npm-package',
        'description': 'A lightweight and powerful npm package for...',
        'techStack': 'TypeScript, Node.js',
        'installation': 'npm install my-npm-package\n# or\nyarn add my-npm-package',
        'usage': 'import { myFunction } from \'my-npm-package\';\n\nconst result = myFunction();',
        'features': '• Zero dependencies\n• TypeScript support\n• Tree-shakeable\n• Fully tested',
        'contributing': 'Contributions are welcome! Please read our contributing guidelines.',
        'author': 'Your Name',
      },
    },
    {
      'name': 'Flutter 앱',
      'data': {
        'projectName': 'My Flutter App',
        'description': 'A beautiful Flutter application for...',
        'techStack': 'Flutter, Dart, Firebase',
        'installation': 'flutter pub get',
        'usage': 'flutter run',
        'features': '• 반응형 UI\n• 다크 모드 지원\n• 오프라인 모드\n• 푸시 알림',
        'contributing': '1. Fork the repository\n2. Create a feature branch\n3. Submit a pull request',
        'author': 'Your Name',
      },
    },
  ];

  void _loadTemplate(Map<String, dynamic> template) {
    final data = template['data'] as Map<String, dynamic>;
    setState(() {
      _projectNameController.text = data['projectName'] ?? '';
      _descriptionController.text = data['description'] ?? '';
      _techStackController.text = data['techStack'] ?? '';
      _installationController.text = data['installation'] ?? '';
      _usageController.text = data['usage'] ?? '';
      _featuresController.text = data['features'] ?? '';
      _contributingController.text = data['contributing'] ?? '';
      _authorController.text = data['author'] ?? '';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('템플릿 "${template['name']}" 로드됨'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _generateReadme() {
    if (_projectNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('프로젝트명을 입력해주세요')),
      );
      return;
    }

    final buffer = StringBuffer();
    final projectName = _projectNameController.text;

    // Title
    buffer.writeln('# $projectName');
    buffer.writeln();

    // Badges
    final selectedBadges = _badges.where((b) => b.isSelected).toList();
    if (selectedBadges.isNotEmpty) {
      for (final badge in selectedBadges) {
        buffer.write('![${badge.label}](https://img.shields.io/badge/${badge.label}-${badge.color})');
        buffer.write(' ');
      }
      buffer.writeln();
      buffer.writeln();
    }

    // Description
    if (_descriptionController.text.isNotEmpty) {
      buffer.writeln(_descriptionController.text);
      buffer.writeln();
    }

    // Table of Contents
    buffer.writeln('## 목차');
    buffer.writeln();
    buffer.writeln('- [기능](#기능)');
    buffer.writeln('- [기술 스택](#기술-스택)');
    buffer.writeln('- [설치 방법](#설치-방법)');
    buffer.writeln('- [사용법](#사용법)');
    buffer.writeln('- [기여하기](#기여하기)');
    buffer.writeln('- [라이선스](#라이선스)');
    buffer.writeln();

    // Features
    buffer.writeln('## 기능');
    buffer.writeln();
    if (_featuresController.text.isNotEmpty) {
      buffer.writeln(_featuresController.text);
    } else {
      buffer.writeln('(기능을 입력해주세요)');
    }
    buffer.writeln();

    // Tech Stack
    buffer.writeln('## 기술 스택');
    buffer.writeln();
    if (_techStackController.text.isNotEmpty) {
      final techs = _techStackController.text.split(',').map((e) => e.trim());
      for (final tech in techs) {
        buffer.writeln('- $tech');
      }
    } else {
      buffer.writeln('(기술 스택을 입력해주세요)');
    }
    buffer.writeln();

    // Installation
    buffer.writeln('## 설치 방법');
    buffer.writeln();
    if (_installationController.text.isNotEmpty) {
      buffer.writeln('```bash');
      buffer.writeln(_installationController.text);
      buffer.writeln('```');
    } else {
      buffer.writeln('(설치 방법을 입력해주세요)');
    }
    buffer.writeln();

    // Usage
    buffer.writeln('## 사용법');
    buffer.writeln();
    if (_usageController.text.isNotEmpty) {
      buffer.writeln('```bash');
      buffer.writeln(_usageController.text);
      buffer.writeln('```');
    } else {
      buffer.writeln('(사용법을 입력해주세요)');
    }
    buffer.writeln();

    // Contributing
    buffer.writeln('## 기여하기');
    buffer.writeln();
    if (_contributingController.text.isNotEmpty) {
      buffer.writeln(_contributingController.text);
    } else {
      buffer.writeln('프로젝트에 기여하고 싶으시다면 Pull Request를 보내주세요!');
    }
    buffer.writeln();

    // License
    buffer.writeln('## 라이선스');
    buffer.writeln();
    if (_selectedLicense != 'None') {
      buffer.writeln('이 프로젝트는 $_selectedLicense 라이선스로 배포됩니다. 자세한 내용은 [LICENSE](LICENSE) 파일을 참조하세요.');
    } else {
      buffer.writeln('(라이선스 정보 없음)');
    }
    buffer.writeln();

    // Author
    if (_authorController.text.isNotEmpty) {
      buffer.writeln('---');
      buffer.writeln();
      buffer.writeln('Made with ❤️ by ${_authorController.text}');
    }

    setState(() {
      _generatedReadme = buffer.toString();
    });
  }

  void _copyReadme() {
    if (_generatedReadme.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('먼저 README를 생성해주세요')),
      );
      return;
    }
    Clipboard.setData(ClipboardData(text: _generatedReadme));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('README가 복사되었습니다')),
    );
  }

  void _clearAll() {
    setState(() {
      _projectNameController.clear();
      _descriptionController.clear();
      _techStackController.clear();
      _installationController.clear();
      _usageController.clear();
      _featuresController.clear();
      _contributingController.clear();
      _authorController.clear();
      _githubUrlController.clear();
      _selectedLicense = 'MIT';
      _generatedReadme = '';
      for (final badge in _badges) {
        badge.isSelected = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1024;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            _buildTemplateBar(),
            const SizedBox(height: 16),
            Expanded(
              child: isDesktop
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildInputSection()),
                        const SizedBox(width: 16),
                        Expanded(child: _buildOutputSection()),
                      ],
                    )
                  : SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildInputSection(),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 500,
                            child: _buildOutputSection(),
                          ),
                        ],
                      ),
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
            color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const FaIcon(FontAwesomeIcons.readme, color: Color(0xFF3B82F6), size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('README 생성기', style: AppTextStyles.heading3),
              Text(
                '프로젝트 정보를 입력하면 README.md 파일을 생성합니다',
                style: TextStyle(color: AppColors.textMuted, fontSize: 14),
              ),
            ],
          ),
        ),
        OutlinedButton.icon(
          onPressed: _clearAll,
          icon: const FaIcon(FontAwesomeIcons.trashCan, size: 14),
          label: const Text('초기화'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textMuted,
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton.icon(
          onPressed: _generateReadme,
          icon: const FaIcon(FontAwesomeIcons.wandMagicSparkles, size: 14),
          label: const Text('생성'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF3B82F6),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildTemplateBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const FaIcon(FontAwesomeIcons.bookmark, size: 12, color: AppColors.textMuted),
          const SizedBox(width: 10),
          Text('템플릿:', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
          const SizedBox(width: 12),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _templates.map((template) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(template['name'], style: const TextStyle(fontSize: 12)),
                      onPressed: () => _loadTemplate(template),
                      backgroundColor: AppColors.background,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const FaIcon(FontAwesomeIcons.penToSquare, size: 14, color: Color(0xFF3B82F6)),
                const SizedBox(width: 8),
                Text('프로젝트 정보 입력', style: AppTextStyles.heading4),
              ],
            ),
            const Divider(height: 24),

            _buildInputField(
              label: '프로젝트명 *',
              controller: _projectNameController,
              hint: '예: My Awesome Project',
              icon: FontAwesomeIcons.folder,
            ),
            _buildInputField(
              label: '프로젝트 설명',
              controller: _descriptionController,
              hint: '프로젝트에 대한 간단한 설명',
              icon: FontAwesomeIcons.alignLeft,
              maxLines: 2,
            ),
            _buildInputField(
              label: '기술 스택',
              controller: _techStackController,
              hint: '쉼표로 구분 (예: React, Node.js, PostgreSQL)',
              icon: FontAwesomeIcons.layerGroup,
            ),
            _buildInputField(
              label: '설치 방법',
              controller: _installationController,
              hint: '예: npm install\nflutter pub get',
              icon: FontAwesomeIcons.download,
              maxLines: 3,
            ),
            _buildInputField(
              label: '사용법',
              controller: _usageController,
              hint: '예: npm start\nflutter run',
              icon: FontAwesomeIcons.play,
              maxLines: 3,
            ),
            _buildInputField(
              label: '주요 기능',
              controller: _featuresController,
              hint: '• 기능 1\n• 기능 2\n• 기능 3',
              icon: FontAwesomeIcons.listCheck,
              maxLines: 4,
            ),
            _buildInputField(
              label: '기여 가이드',
              controller: _contributingController,
              hint: '기여 방법에 대한 안내',
              icon: FontAwesomeIcons.handshake,
              maxLines: 3,
            ),
            _buildInputField(
              label: '작성자',
              controller: _authorController,
              hint: '이름 또는 닉네임',
              icon: FontAwesomeIcons.user,
            ),

            // License Selection
            const SizedBox(height: 8),
            Row(
              children: [
                FaIcon(FontAwesomeIcons.scaleBalanced, size: 12, color: AppColors.textMuted),
                const SizedBox(width: 8),
                const Text(
                  '라이선스',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _licenses.map((license) {
                      final isSelected = _selectedLicense == license;
                      return ChoiceChip(
                        label: Text(license, style: const TextStyle(fontSize: 12)),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => _selectedLicense = license);
                          }
                        },
                        selectedColor: const Color(0xFF3B82F6).withValues(alpha: 0.2),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),

            // Badge Selection
            const SizedBox(height: 20),
            Row(
              children: [
                const FaIcon(FontAwesomeIcons.certificate, size: 12, color: AppColors.textMuted),
                const SizedBox(width: 8),
                const Text(
                  '뱃지 (선택)',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _badges.map((badge) {
                return FilterChip(
                  label: Text(badge.label, style: const TextStyle(fontSize: 12)),
                  selected: badge.isSelected,
                  onSelected: (selected) {
                    setState(() => badge.isSelected = selected);
                  },
                  selectedColor: const Color(0xFF3B82F6).withValues(alpha: 0.2),
                  checkmarkColor: const Color(0xFF3B82F6),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FaIcon(icon, size: 12, color: AppColors.textMuted),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            maxLines: maxLines,
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: AppColors.textMuted.withValues(alpha: 0.6),
                fontSize: 13,
              ),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFF3B82F6)),
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutputSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                const FaIcon(FontAwesomeIcons.fileCode, size: 14, color: Color(0xFF3B82F6)),
                const SizedBox(width: 8),
                Text('생성된 README.md', style: AppTextStyles.heading4),
                const Spacer(),
                if (_generatedReadme.isNotEmpty)
                  IconButton(
                    onPressed: _copyReadme,
                    icon: const FaIcon(FontAwesomeIcons.copy, size: 14),
                    color: AppColors.textMuted,
                    tooltip: '복사',
                  ),
              ],
            ),
          ),
          Expanded(
            child: _generatedReadme.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(
                          FontAwesomeIcons.fileCirclePlus,
                          size: 48,
                          color: AppColors.textMuted.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'README가 여기에 표시됩니다',
                          style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '정보를 입력하고 "생성" 버튼을 클릭하세요',
                          style: TextStyle(
                            color: AppColors.textMuted.withValues(alpha: 0.7),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E1E),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: SelectableText(
                        _generatedReadme,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 13,
                          color: Color(0xFFD4D4D4),
                          height: 1.6,
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
