import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/token_transaction.dart';

class EmergencyFaucetCard extends StatelessWidget {
  final WalletSummary summary;
  final bool isClaiming;
  final VoidCallback onClaim;

  const EmergencyFaucetCard({
    super.key,
    required this.summary,
    required this.isClaiming,
    required this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    final canClaim = summary.canClaimEmergencyFaucet;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: canClaim ? const Color(0xFFFFFBEB) : AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: canClaim ? const Color(0xFFFDE68A) : AppColors.border,
        ),
        boxShadow: AppColors.clayShadow,
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: canClaim
                      ? AppColors.tokenGold.withValues(alpha: 0.2)
                      : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  Icons.health_and_safety_rounded,
                  size: 20,
                  color: canClaim
                      ? AppColors.tokenGoldDark
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bantuan Token Darurat',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Khusus saat saldo 0 token',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: canClaim
                      ? AppColors.tokenGoldDark.withValues(alpha: 0.12)
                      : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  canClaim ? 'Siap Diambil' : 'Siaga',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: canClaim
                        ? AppColors.tokenGoldDark
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            canClaim
                ? 'Saldo kamu sedang 0 token. Karena keahlianmu aktif, kamu bisa mengambil 1 token bantuan agar tetap bisa memesan sesi belajar.'
                : 'Jika suatu saat saldomu mencapai 0 token dan kamu memiliki minimal 1 keahlian aktif, tombol klaim 1 token bantuan otomatis aktif di sini.',
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          if (canClaim) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: isClaiming ? null : onClaim,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.tokenGoldDark,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                icon: isClaiming
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.volunteer_activism_rounded, size: 18),
                label: Text(
                  isClaiming ? 'Memproses...' : 'Ambil 1 Token Bantuan',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
