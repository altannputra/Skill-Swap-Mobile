import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/gradient_card.dart';

/// Upgraded Emergency Faucet Banner.
/// Displayed when token balance is zero to prevent token starvation.
/// 100% Real Material Icons (zero emojis).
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
      borderRadius: 18,
      padding: const EdgeInsets.all(18),
      borderColor: AppColors.tokenGold.withValues(alpha: 0.5),
      borderWidth: 1.0,
      backgroundColor: AppColors.surface,
      shadows: const [
        BoxShadow(
          color: Color(0x12F59E0B),
          offset: Offset(0, 4),
          blurRadius: 14,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.tokenGold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.volunteer_activism_rounded,
                  color: AppColors.tokenGold,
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
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.tokenGoldDark,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Bantuan 1 token saat saldo habis',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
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
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: onClaimFaucet,
              icon: const Icon(Icons.stars_rounded, size: 18),
              label: const Text(
                'Klaim +1 Token Bantuan',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.tokenGold,
                foregroundColor: Colors.black,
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
