import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class TrustScoreCard extends StatelessWidget {
  final int trustScore;

  const TrustScoreCard({super.key, required this.trustScore});

  @override
  Widget build(BuildContext context) {
    final normalized = (trustScore / 100).clamp(0.0, 1.0);
    final Color statusTextColor;
    final Color statusBarColor;
    final Color statusBgColor;
    final String statusLabel;

    if (trustScore >= 90) {
      statusTextColor = AppColors.dinusGreenDark;
      statusBarColor = AppColors.dinusGreen;
      statusBgColor = AppColors.dinusGreenBg;
      statusLabel = 'Sangat Baik';
    } else if (trustScore >= 75) {
      statusTextColor = AppColors.primaryDark;
      statusBarColor = AppColors.primary;
      statusBgColor = AppColors.primaryFill;
      statusLabel = 'Baik';
    } else {
      statusTextColor = AppColors.tokenGoldDark;
      statusBarColor = AppColors.tokenGold;
      statusBgColor = AppColors.tokenGoldBg;
      statusLabel = 'Perlu Ditingkatkan';
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: statusBarColor.withValues(alpha: 0.28),
        ),
        boxShadow: AppColors.clayShadow,
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: statusBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.shield_rounded,
                  size: 18,
                  color: statusTextColor,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Skor Kepercayaan',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusBgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: statusTextColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '$trustScore',
                    style: AppTypography.mono(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: statusTextColor,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '/ 100 Poin',
                    style: AppTypography.mono(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 14,
                    color: statusTextColor,
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    '0 Catatan Pelanggaran',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: normalized,
              backgroundColor: AppColors.surfaceVariant,
              valueColor: AlwaysStoppedAnimation<Color>(statusBarColor),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Skor diperbarui otomatis dari ketepatan waktu presensi dan ulasan teman belajar',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
