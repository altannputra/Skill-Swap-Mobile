import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/gradient_card.dart';
import '../../domain/entities/wallet_summary.dart';

/// Closed-token Wallet Hero Card.
/// Primary visual moment on Home: displays tabular token balance,
/// proportional Available vs Escrow allocation bar, and session counts.
class WalletHeroCard extends StatelessWidget {
  final WalletSummary wallet;
  final VoidCallback? onLedgerTap;
  final VoidCallback? onSimulateZeroBalance;

  const WalletHeroCard({
    super.key,
    required this.wallet,
    this.onLedgerTap,
    this.onSimulateZeroBalance,
  });

  @override
  Widget build(BuildContext context) {
    final total = wallet.totalTokens;
    final availableRatio = total > 0 ? wallet.availableTokens / total : 0.0;
    final escrowRatio = total > 0 ? wallet.lockedInEscrow / total : 0.0;

    return GradientCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 20,
      backgroundColor: AppColors.surface,
      borderColor: AppColors.border,
      borderWidth: 1,
      shadows: AppColors.clayShadow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Header Bar
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.tokenGoldBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.tokenGold.withValues(alpha: 0.30),
                  ),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 18,
                  color: AppColors.tokenGoldDark,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dompet Token Belajar',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2),
                    Text(
                      '1 Token = 1 Jam · Barter tanpa uang',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (onSimulateZeroBalance != null) ...[
                const SizedBox(width: 8),
                Semantics(
                  button: true,
                  label: 'Simulasi saldo 0 untuk uji token bantuan',
                  child: Tooltip(
                    message: 'Simulasi saldo 0 untuk uji Token Bantuan',
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onSimulateZeroBalance!();
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 44),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.science_outlined,
                                  size: 14,
                                  color: AppColors.textSecondary,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Uji Saldo 0',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),

          const SizedBox(height: 20),

          // Hero Balance + Escrow Hold Pill
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        begin: 0,
                        end: wallet.availableTokens.toDouble(),
                      ),
                      duration: const Duration(milliseconds: 360),
                      curve: AppTypography.motionCurve,
                      builder: (_, value, _) => Text(
                        '${value.round()}',
                        style: AppTypography.mono(
                          fontSize: 36,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                          height: 1.0,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Flexible(
                      child: Text(
                        'Token tersedia',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.escrowPurpleBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.escrowPurple.withValues(alpha: 0.22),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 16,
                      color: AppColors.escrowPurpleDark,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${wallet.lockedInEscrow} Ditahan',
                      style: AppTypography.mono(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.escrowPurpleDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Visual Moment: Proportional Token Allocation Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Container(
              height: 8,
              width: double.infinity,
              color: AppColors.surfaceVariant,
              child: total == 0
                  ? const SizedBox.shrink()
                  : Row(
                      children: [
                        if (availableRatio > 0)
                          Expanded(
                            flex: (availableRatio * 100).round().clamp(1, 100),
                            child: Container(color: AppColors.primary),
                          ),
                        if (availableRatio > 0 && escrowRatio > 0)
                          Container(width: 2, color: AppColors.surface),
                        if (escrowRatio > 0)
                          Expanded(
                            flex: (escrowRatio * 100).round().clamp(1, 100),
                            child: Container(color: AppColors.escrowPurple),
                          ),
                      ],
                    ),
            ),
          ),

          const SizedBox(height: 8),

          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 12,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    _LegendItem(
                      color: AppColors.primary,
                      label: 'Tersedia ${wallet.availableTokens}',
                    ),
                    _LegendItem(
                      color: AppColors.escrowPurple,
                      label: 'Escrow ${wallet.lockedInEscrow}',
                    ),
                  ],
                ),
                Text(
                  'Total $total token',
                  style: AppTypography.mono(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Compact Barter Activity Strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                _MiniStat(
                  value: '${wallet.totalLearnedSessions}',
                  label: 'Sesi Belajar',
                ),
                const _StatDivider(),
                _MiniStat(
                  value: '${wallet.totalTaughtSessions}',
                  label: 'Sesi Mengajar',
                ),
                const _StatDivider(),
                _MiniStat(
                  value: '${wallet.totalLearnedSessions + wallet.totalTaughtSessions}',
                  label: 'Total Barter',
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Bottom Bar: Status + Riwayat Token CTA (>= 44dp touch target)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: wallet.availableTokens > 0
                            ? AppColors.dinusGreen
                            : AppColors.danger,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        wallet.availableTokens > 0
                            ? 'Saldo siap untuk booking sesi'
                            : 'Saldo habis, klaim token bantuan',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  onLedgerTap?.call();
                },
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryDark,
                  minimumSize: const Size(48, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Riwayat Token',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.chevron_right_rounded, size: 18),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTypography.mono(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String value;
  final String label;

  const _MiniStat({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            value,
            style: AppTypography.mono(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: AppColors.border,
    );
  }
}
