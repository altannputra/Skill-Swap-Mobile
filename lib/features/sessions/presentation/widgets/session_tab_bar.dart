import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/repositories/session_repository.dart';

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
        icon: Icons.event_rounded,
      ),
      _TabItem(
        filter: SessionTabFilter.completed,
        label: 'Selesai',
        count: completedCount,
        icon: Icons.check_circle_rounded,
      ),
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: SizedBox(
          height: 46,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: tabs.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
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
                  borderRadius: BorderRadius.circular(14),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color:
                            isSelected ? AppColors.primary : AppColors.border,
                        width: isSelected ? 1.5 : 1.2,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color:
                                    AppColors.primary.withValues(alpha: 0.24),
                                offset: const Offset(0, 2),
                                blurRadius: 8,
                              ),
                            ]
                          : null,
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
                        const SizedBox(width: 6),
                        Text(
                          tab.label,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight:
                                isSelected ? FontWeight.w800 : FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                        if (tab.count > 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.white.withValues(alpha: 0.22)
                                  : AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${tab.count}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textSecondary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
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
