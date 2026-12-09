import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/gradient_card.dart';

/// Emergency Faucet Banner.
/// Displayed when token balance is zero to prevent token starvation.
/// Uses neutral clay shadow, >= 4.5:1 text contrast, and 4px grid spacing.
class EmergencyFaucetBanner extends StatelessWidget {
  final bool hasOfferedSkill;
  final VoidCallback onClaimFaucet;

  const EmergencyFaucetBanner({
    super.key,
    required this.hasOfferedSkill,
    required this.onClaimFaucet,
  });

  @override
  Widget build(BuildContext context) {
    return GradientCard(
      borderRadius: 20,
      padding: const EdgeInsets.all(20),
      borderColor: AppColors.tokenGold.withValues(alpha: 0.45),
      borderWidth: 1,
      backgroundColor: AppColors.surface,
      shadows: AppColors.clayShadow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.tokenGoldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.tokenGold.withValues(alpha: 0.35),
                  ),
                ),
                child: const Icon(
                  Icons.volunteer_activism_outlined,
                  color: AppColors.tokenGoldDark,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Token Bantuan Darurat',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.tokenGoldDark,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Bantuan 1 token saat saldo habis',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Saldo token belajar kamu telah habis. Klaim 1 Token Darurat Komunitas agar dapat kembali memesan sesi belajar dengan tutor.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: onClaimFaucet,
              icon: const Icon(Icons.toll_rounded, size: 18),
              label: const Text(
                'Klaim +1 Token Bantuan',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.tokenGold,
                foregroundColor: AppColors.textPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
