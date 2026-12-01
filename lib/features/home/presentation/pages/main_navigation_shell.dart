import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/udinus_logo_badge.dart';
import '../../../explore/presentation/pages/explore_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../sessions/presentation/pages/session_attendance_page.dart';
import '../../../wallet/presentation/pages/wallet_ledger_page.dart';
import 'home_page.dart';

/// Adaptive Main Navigation Shell.
/// - Mobile / Tablet (< 1024px): 5-tab bottom NavigationBar.
/// - Desktop / Web (>= 1024px): Left NavigationRail sidebar.
class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;

  void _switchTab(int index) {
    if (_currentIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
  }

  static const _destinations = [
    (
      label: 'Beranda',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      activeColor: AppColors.primary,
    ),
    (
      label: 'Presensi',
      icon: Icons.qr_code_scanner_outlined,
      activeIcon: Icons.qr_code_scanner_rounded,
      activeColor: AppColors.dinusGreen,
    ),
    (
      label: 'Eksplor',
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore_rounded,
      activeColor: AppColors.primary,
    ),
    (
      label: 'Dompet',
      icon: Icons.toll_outlined,
      activeIcon: Icons.toll_rounded,
      activeColor: AppColors.tokenGoldDark,
    ),
    (
      label: 'Profil',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      activeColor: AppColors.primary,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(onSwitchTab: _switchTab),
      const SessionAttendancePage(),
      const ExplorePage(),
      const WalletLedgerPage(),
      const ProfilePage(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= 1024;

        if (useRail) {
          final extended = constraints.maxWidth >= 1220;
          return Scaffold(
            backgroundColor: AppColors.background,
            body: Row(
              children: [
                Container(
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(
                      right: BorderSide(color: AppColors.border),
                    ),
                  ),
                  child: NavigationRail(
                    selectedIndex: _currentIndex,
                    extended: extended,
                    backgroundColor: Colors.transparent,
                    indicatorColor: AppColors.primary.withValues(alpha: 0.14),
                    indicatorShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    leading: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 20, 12, 20),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const UdinusLogoBadge(size: 40),
                          if (extended) ...[
                            const SizedBox(width: 10),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'SkillSwap',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Universitas Dian Nuswantoro',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    onDestinationSelected: _switchTab,
                    destinations: _destinations
                        .map(
                          (d) => NavigationRailDestination(
                            icon: Icon(
                              d.icon,
                              color: AppColors.textSecondary,
                              size: 22,
                            ),
                            selectedIcon: Icon(
                              d.activeIcon,
                              color: d.activeColor,
                              size: 22,
                            ),
                            label: Text(
                              d.label,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                Expanded(
                  child: IndexedStack(
                    index: _currentIndex,
                    children: pages,
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          body: IndexedStack(
            index: _currentIndex,
            children: pages,
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(color: AppColors.border, width: 1.0),
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0x12000000),
                  offset: Offset(0, -4),
                  blurRadius: 16,
                ),
              ],
            ),
            padding: const EdgeInsets.only(top: 4, bottom: 4),
            child: NavigationBar(
              selectedIndex: _currentIndex,
              backgroundColor: Colors.transparent,
              elevation: 0,
              indicatorColor: AppColors.primary.withValues(alpha: 0.14),
              indicatorShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: _switchTab,
              destinations: _destinations
                  .map(
                    (d) => NavigationDestination(
                      icon: Icon(
                        d.icon,
                        color: AppColors.textSecondary,
                        size: 22,
                      ),
                      selectedIcon: Icon(
                        d.activeIcon,
                        color: d.activeColor,
                        size: 22,
                      ),
                      label: d.label,
                    ),
                  )
                  .toList(),
            ),
          ),
        );
      },
    );
  }
}
