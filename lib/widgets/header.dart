import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';

class AppHeader extends StatelessWidget {
  final VoidCallback? onMenuTap;

  const AppHeader({super.key, this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 900;

    return Container(
      height: 56,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        border: Border(
          bottom: BorderSide(
            color: AppColors.border,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Mobile menu button
          if (onMenuTap != null)
            IconButton(
              icon: const Icon(Icons.menu, size: 22),
              onPressed: onMenuTap,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            ),

          // Search bar - hidden on mobile, shown on tablet/desktop
          if (!isMobile) ...[
            Expanded(
              child: Container(
                constraints: BoxConstraints(maxWidth: isTablet ? 250 : 400),
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(19),
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: '검색 ...',
                    hintStyle: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.textMuted,
                      size: 18,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
            ),
          ] else ...[
            // Mobile: just show app title
            const Expanded(
              child: Text(
                'DevHub',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],

          // Icons - hide some on mobile
          if (!isMobile) ...[
            const SizedBox(width: 8),
            _buildIconButton(
              icon: FontAwesomeIcons.envelope,
              badgeCount: 3,
            ),
            _buildIconButton(
              icon: FontAwesomeIcons.bell,
              badgeCount: 4,
            ),
            if (!isTablet)
              _buildIconButton(
                icon: FontAwesomeIcons.layerGroup,
              ),
          ],

          const SizedBox(width: 4),
          // Profile section - simplified on mobile
          _buildProfileSection(isMobile),
        ],
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    int? badgeCount,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Stack(
        children: [
          IconButton(
            icon: FaIcon(
              icon,
              size: 16,
              color: AppColors.textMuted,
            ),
            onPressed: () {},
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          ),
          if (badgeCount != null)
            Positioned(
              right: 4,
              top: 4,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: AppColors.danger,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(
                  minWidth: 14,
                  minHeight: 14,
                ),
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProfileSection(bool isMobile) {
    return PopupMenuButton<String>(
      offset: const Offset(0, 45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: isMobile ? 16 : 18,
            backgroundColor: AppColors.primary,
            child: const Text(
              'H',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          if (!isMobile) ...[
            const SizedBox(width: 8),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '안녕하세요,',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
                const Text(
                  '관리자',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 2),
            const Icon(
              Icons.keyboard_arrow_down,
              color: AppColors.textMuted,
              size: 18,
            ),
          ],
        ],
      ),
      itemBuilder: (context) => [
        _buildPopupMenuItem(
          icon: FontAwesomeIcons.user,
          title: '내 프로필',
        ),
        _buildPopupMenuItem(
          icon: FontAwesomeIcons.wallet,
          title: '내 잔액',
        ),
        _buildPopupMenuItem(
          icon: FontAwesomeIcons.inbox,
          title: '받은편지함',
        ),
        const PopupMenuDivider(),
        _buildPopupMenuItem(
          icon: FontAwesomeIcons.gear,
          title: '계정 설정',
        ),
        const PopupMenuDivider(),
        _buildPopupMenuItem(
          icon: FontAwesomeIcons.rightFromBracket,
          title: '로그아웃',
        ),
      ],
    );
  }

  PopupMenuItem<String> _buildPopupMenuItem({
    required IconData icon,
    required String title,
  }) {
    return PopupMenuItem<String>(
      value: title,
      child: Row(
        children: [
          FaIcon(
            icon,
            size: 14,
            color: AppColors.textMuted,
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
