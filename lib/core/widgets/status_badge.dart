import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

enum SessionStatusType {
  requested,
  confirmed,
  inProgress,
  awaitingReview,
  completed,
  disputed,
}

class StatusBadge extends StatelessWidget {
  final String label;
  final SessionStatusType type;
  final bool isSmall;

  const StatusBadge({
    super.key,
    required this.label,
    required this.type,
    this.isSmall = false,
  });

  @override
  Widget build(BuildContext context) {
    Color textColor;
    Color bgColor;
    Color borderColor;

    switch (type) {
      case SessionStatusType.inProgress:
        textColor = AppColors.primary;
        bgColor = AppColors.primary.withValues(alpha: 0.12);
        borderColor = AppColors.primary.withValues(alpha: 0.35);
        break;
      case SessionStatusType.confirmed:
        textColor = AppColors.success;
        bgColor = AppColors.success.withValues(alpha: 0.12);
        borderColor = AppColors.success.withValues(alpha: 0.35);
        break;
      case SessionStatusType.awaitingReview:
        textColor = AppColors.warning;
        bgColor = AppColors.warning.withValues(alpha: 0.12);
        borderColor = AppColors.warning.withValues(alpha: 0.35);
        break;
      case SessionStatusType.completed:
        textColor = AppColors.success;
        bgColor = AppColors.success.withValues(alpha: 0.12);
        borderColor = AppColors.success.withValues(alpha: 0.35);
        break;
      case SessionStatusType.disputed:
        textColor = AppColors.danger;
        bgColor = AppColors.danger.withValues(alpha: 0.12);
        borderColor = AppColors.danger.withValues(alpha: 0.35);
        break;
      case SessionStatusType.requested:
        textColor = AppColors.textSecondary;
        bgColor = AppColors.surfaceVariant;
        borderColor = AppColors.border;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmall ? 8 : 12,
        vertical: isSmall ? 3 : 6,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: isSmall ? 5 : 6,
            height: isSmall ? 5 : 6,
            decoration: BoxDecoration(
              color: textColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: isSmall
                ? AppTypography.caption.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w700,
                  )
                : AppTypography.caption.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
          ),
        ],
      ),
    );
  }
}
