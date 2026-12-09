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
        textColor = AppColors.primaryDark;
        bgColor = AppColors.primaryFill;
        borderColor = AppColors.primary.withValues(alpha: 0.25);
        break;
      case SessionStatusType.confirmed:
        textColor = AppColors.dinusGreenDark;
        bgColor = AppColors.dinusGreenBg;
        borderColor = AppColors.dinusGreen.withValues(alpha: 0.30);
        break;
      case SessionStatusType.awaitingReview:
        textColor = AppColors.tokenGoldDark;
        bgColor = AppColors.tokenGoldBg;
        borderColor = AppColors.tokenGold.withValues(alpha: 0.35);
        break;
      case SessionStatusType.completed:
        textColor = AppColors.dinusGreenDark;
        bgColor = AppColors.dinusGreenBg;
        borderColor = AppColors.dinusGreen.withValues(alpha: 0.30);
        break;
      case SessionStatusType.disputed:
        textColor = AppColors.dangerDark;
        bgColor = AppColors.danger.withValues(alpha: 0.10);
        borderColor = AppColors.danger.withValues(alpha: 0.28);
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
        vertical: isSmall ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: textColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: textColor,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
