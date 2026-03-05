import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';

class SidebarItem {
  final String title;
  final IconData icon;
  final List<SidebarSubItem>? children;
  final String? badge;
  final Color? badgeColor;
  final VoidCallback? onTap;

  SidebarItem({
    required this.title,
    required this.icon,
    this.children,
    this.badge,
    this.badgeColor,
    this.onTap,
  });
}

class SidebarSubItem {
  final String title;
  final VoidCallback? onTap;

  SidebarSubItem({required this.title, this.onTap});
}

class Sidebar extends StatefulWidget {
  final bool isCollapsed;
  final VoidCallback onToggle;
  final int selectedIndex;
  final int selectedSubIndex;
  final Function(int, int, String) onSubItemSelected;
  final VoidCallback? onHomeTap;

  const Sidebar({
    super.key,
    required this.isCollapsed,
    required this.onToggle,
    required this.selectedIndex,
    required this.selectedSubIndex,
    required this.onSubItemSelected,
    this.onHomeTap,
  });

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  int? expandedIndex;

  final List<SidebarItem> menuItems = [
    SidebarItem(
      title: '기본도구',
      icon: FontAwesomeIcons.toolbox,
      children: [
        SidebarSubItem(title: 'JSON 뷰어'),
        SidebarSubItem(title: 'YAML 뷰어'),
        SidebarSubItem(title: 'Markdown 미리보기'),
      ],
    ),
    SidebarItem(
      title: '변환도구',
      icon: FontAwesomeIcons.arrowsRotate,
      children: [
        SidebarSubItem(title: 'XML → JSON 변환기'),
        SidebarSubItem(title: 'JSON → XML 변환기'),
        SidebarSubItem(title: 'URL 인코딩'),
        SidebarSubItem(title: 'URL 디코딩'),
        SidebarSubItem(title: 'Base64 인코딩'),
        SidebarSubItem(title: 'Base64 디코딩'),
        SidebarSubItem(title: 'Unix Timestamp 변환'),
        SidebarSubItem(title: 'CSV → JSON 변환'),
        SidebarSubItem(title: 'JSON → CSV 변환'),
        SidebarSubItem(title: 'HEX ↔ RGB 변환'),
        SidebarSubItem(title: 'YAML ↔ JSON 변환'),
        SidebarSubItem(title: 'cURL 변환기'),
        SidebarSubItem(title: '이미지 Base64 변환'),
      ],
    ),
    SidebarItem(
      title: '분석도구',
      icon: FontAwesomeIcons.chartLine,
      children: [
        SidebarSubItem(title: 'HTTP 헤더 파서'),
        SidebarSubItem(title: 'URL 파라미터 뷰어'),
        SidebarSubItem(title: 'HTML 태그 분석기'),
        SidebarSubItem(title: '정규식 테스터'),
        SidebarSubItem(title: 'JWT 디코더'),
        SidebarSubItem(title: 'Diff 비교기'),
      ],
    ),
    SidebarItem(
      title: '데이터 도구',
      icon: FontAwesomeIcons.database,
      children: [
        SidebarSubItem(title: 'SQL 포맷터'),
        SidebarSubItem(title: 'ERD 생성기'),
        SidebarSubItem(title: 'JSON Schema 생성기'),
      ],
    ),
    SidebarItem(
      title: '설정 생성기',
      icon: FontAwesomeIcons.gears,
      children: [
        SidebarSubItem(title: '.gitignore 생성기'),
        SidebarSubItem(title: 'Docker Compose 생성기'),
        SidebarSubItem(title: '환경변수 생성기'),
        SidebarSubItem(title: 'API 설계기'),
      ],
    ),
    SidebarItem(
      title: '유틸리티',
      icon: FontAwesomeIcons.screwdriverWrench,
      children: [
        SidebarSubItem(title: '변수 추천기'),
        SidebarSubItem(title: '개발자 단가'),
        SidebarSubItem(title: 'UUID 생성기'),
        SidebarSubItem(title: '해시 생성기'),
        SidebarSubItem(title: 'Lorem Ipsum 생성기'),
        SidebarSubItem(title: '문자열 계산기'),
        SidebarSubItem(title: 'QR 코드 생성기'),
        SidebarSubItem(title: '공백/줄바꿈 정리기'),
        SidebarSubItem(title: '대소문자 변환기'),
        SidebarSubItem(title: '텍스트 반복 생성기'),
        SidebarSubItem(title: '줄 정렬/중복 제거'),
        SidebarSubItem(title: 'Cron 표현식 생성기'),
        SidebarSubItem(title: '색상 팔레트 생성기'),
        SidebarSubItem(title: 'Markdown 테이블 생성기'),
        SidebarSubItem(title: 'ASCII 아트 생성기'),
      ],
    ),
    SidebarItem(
      title: '보안도구',
      icon: FontAwesomeIcons.shield,
      children: [
        SidebarSubItem(title: '비밀번호 강도 체커'),
        SidebarSubItem(title: '비밀번호 생성기'),
      ],
    ),
    SidebarItem(
      title: 'AI 도구',
      icon: FontAwesomeIcons.robot,
      children: [
        SidebarSubItem(title: 'AI API 테스터'),
        SidebarSubItem(title: '토큰 카운터'),
        SidebarSubItem(title: '프롬프트 빌더'),
        SidebarSubItem(title: 'AI 응답 비교기'),
        SidebarSubItem(title: 'Function Calling 생성기'),
        SidebarSubItem(title: 'PRD 생성기'),
        SidebarSubItem(title: '커밋 메시지 생성기'),
        SidebarSubItem(title: 'README 생성기'),
        SidebarSubItem(title: '유저 스토리 생성기'),
        SidebarSubItem(title: '에러 메시지 생성기'),
      ],
    ),
    SidebarItem(
      title: '레퍼런스',
      icon: FontAwesomeIcons.book,
      children: [
        SidebarSubItem(title: '리눅스 명령어'),
        SidebarSubItem(title: 'Git 명령어'),
        SidebarSubItem(title: 'HTTP 상태 코드'),
        SidebarSubItem(title: '개발 용어 사전'),
        SidebarSubItem(title: '단축키 모음'),
        SidebarSubItem(title: 'Java 레퍼런스'),
        SidebarSubItem(title: 'PHP 레퍼런스'),
        SidebarSubItem(title: 'Spring Boot 레퍼런스'),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: widget.isCollapsed ? 80 : 260,
      decoration: const BoxDecoration(
        color: AppColors.sidebarDark,
      ),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 10),
              children: [
                _buildHomeItem(),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  child: Divider(color: AppColors.sidebarDarkSecondary, height: 1),
                ),
                ...menuItems.asMap().entries.map((entry) =>
                    _buildMenuItem(entry.value, entry.key)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: AppColors.sidebarDark,
        border: Border(
          bottom: BorderSide(color: AppColors.sidebarDarkSecondary, width: 1),
        ),
      ),
      child: Row(
        children: [
          if (!widget.isCollapsed) ...[
            GestureDetector(
              onTap: () => widget.onHomeTap?.call(),
              child: const MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Text(
                  'DevHub',
                  style: TextStyle(
                    color: AppColors.textLight,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const Spacer(),
          ],
          IconButton(
            icon: Icon(
              widget.isCollapsed ? Icons.menu : Icons.menu_open,
              color: AppColors.textLight,
            ),
            onPressed: widget.onToggle,
          ),
        ],
      ),
    );
  }

  Widget _buildHomeItem() {
    final isSelected = widget.selectedIndex == -1;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => widget.onHomeTap?.call(),
        child: Container(
          height: 45,
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: widget.isCollapsed ? 0 : 16,
          ),
          child: Row(
            mainAxisAlignment: widget.isCollapsed
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              FaIcon(
                FontAwesomeIcons.house,
                size: 16,
                color: isSelected ? AppColors.primary : AppColors.textMuted,
              ),
              if (!widget.isCollapsed) ...[
                const SizedBox(width: 12),
                Text(
                  '홈',
                  style: TextStyle(
                    color: isSelected ? AppColors.primary : AppColors.textLight,
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem(SidebarItem item, int index) {
    final isSelected = widget.selectedIndex == index;
    final isExpanded = expandedIndex == index;
    final hasChildren = item.children != null && item.children!.isNotEmpty;

    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              if (hasChildren) {
                setState(() {
                  expandedIndex = isExpanded ? null : index;
                });
              }
            },
            child: Container(
              height: 45,
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withValues(alpha: 0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: widget.isCollapsed ? 0 : 16,
              ),
              child: Row(
                mainAxisAlignment: widget.isCollapsed
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                children: [
                  FaIcon(
                    item.icon,
                    size: 16,
                    color: isSelected ? AppColors.primary : AppColors.textMuted,
                  ),
                  if (!widget.isCollapsed) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.title,
                        style: TextStyle(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textLight,
                          fontSize: 14,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ),
                    if (item.badge != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: item.badgeColor ?? AppColors.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          item.badge!,
                          style: const TextStyle(
                            color: AppColors.textLight,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    if (hasChildren)
                      Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_down
                            : Icons.keyboard_arrow_right,
                        size: 18,
                        color: AppColors.textMuted,
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (hasChildren && isExpanded && !widget.isCollapsed)
          ...item.children!.asMap().entries.map((entry) =>
            _buildSubMenuItem(entry.value, index, entry.key)),
      ],
    );
  }

  Widget _buildSubMenuItem(SidebarSubItem item, int parentIndex, int subIndex) {
    final isSelected = widget.selectedIndex == parentIndex &&
        widget.selectedSubIndex == subIndex;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          widget.onSubItemSelected(parentIndex, subIndex, item.title);
        },
        child: Container(
          height: 36,
          margin: const EdgeInsets.only(left: 30, right: 10),
          padding: const EdgeInsets.only(left: 24),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textMuted.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                item.title,
                style: TextStyle(
                  color: isSelected ? AppColors.primary : AppColors.textMuted,
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
