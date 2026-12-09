import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/repositories/session_repository.dart';

/// Status filter tabs for SessionAttendancePage.
/// Quiet chrome: Dinus Navy active pill (zero glow shadow), 4px spacing grid,
/// >=44dp touch targets, and tabular mono count badges.
class SessionTabBar extends StatelessWidget {
  final SessionTabFilter activeFilter;
  final ValueChanged<SessionTabFilter> onFilterChanged;
  final int inProgressCount;
  final int scheduledCount;
  final int completedCount;
  final int totalCount;

  const SessionTabBar({
    super.key,
    required this.activeFilter,
    required this.onFilterChanged,
    this.inProgressCount = 0,
    this.scheduledCount = 0,
    this.completedCount = 0,
    this.totalCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final tabs = [
      _TabItem(
        filter: SessionTabFilter.all,
        label: 'Semua',
        count: totalCount,
        icon: Icons.list_alt_rounded,
      ),
      _TabItem(
        filter: SessionTabFilter.inProgress,
        label: 'Berlangsung',
        count: inProgressCount,
        icon: Icons.timelapse_rounded,
      ),
      _TabItem(
        filter: SessionTabFilter.scheduled,
        label: 'Mendatang',
        count: scheduledCount,
        icon: Icons.event_outlined,
      ),
      _TabItem(
        filter: SessionTabFilter.completed,
        label: 'Selesai',
        count: completedCount,
        icon: Icons.check_circle_outline_rounded,
      ),
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: tabs.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final tab = tabs[index];
              final isSelected = tab.filter == activeFilter;

              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onFilterChanged(tab.filter);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: AppTypography.motionCurve,
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color:
                          isSelected ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            isSelected ? AppColors.primary : AppColors.border,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          tab.icon,
                          size: 16,
                          color: isSelected
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          tab.label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                        if (tab.count > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.white.withValues(alpha: 0.18)
                                  : AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${tab.count}',
                              style: AppTypography.mono(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TabItem {
  final SessionTabFilter filter;
  final String label;
  final int count;
  final IconData icon;

  const _TabItem({
    required this.filter,
    required this.label,
    required this.count,
    required this.icon,
  });
}
