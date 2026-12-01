import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/token_transaction.dart';

class WalletBalanceHero extends StatelessWidget {
  final WalletSummary summary;

  const WalletBalanceHero({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final total = summary.totalBalance;
    final availableRatio =
        total > 0 ? (summary.availableBalance / total).clamp(0.0, 1.0) : 0.0;
    final heldRatio =
        total > 0 ? (summary.escrowHoldBalance / total).clamp(0.0, 1.0) : 0.0;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.clayShadow,
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Title & Trust Score
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.tokenGold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.toll_rounded,
                  size: 20,
                  color: AppColors.tokenGoldDark,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Saldo Token Kamu',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Tooltip(
                message: 'Skor kepercayaan akun dari kehadiran dan ulasan sesi.',
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.dinusGreen.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.dinusGreen.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.verified_user_rounded,
                        size: 13,
                        color: AppColors.dinusGreen,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Kepercayaan ${summary.trustScore}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.dinusGreen,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Main Counter
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            runSpacing: 8,
            spacing: 12,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '${summary.availableBalance}',
                    style: const TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                      height: 1.0,
                      letterSpacing: -1.2,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Token Siap Pakai',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primaryFill,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.18),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 13,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Setara ${summary.availableBalance} Jam Belajar',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Allocation Bar
          _TokenAllocationBar(
            availableRatio: availableRatio,
            heldRatio: heldRatio,
            availableCount: summary.availableBalance,
            heldCount: summary.escrowHoldBalance,
          ),

          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 14),

          // Bottom Breakdown Tiles
          Row(
            children: [
              Expanded(
                child: _BreakdownTile(
                  icon: Icons.lock_clock_rounded,
                  accentColor: AppColors.escrowPurple,
                  backgroundColor: AppColors.escrowPurple.withValues(alpha: 0.08),
                  borderColor: AppColors.escrowPurple.withValues(alpha: 0.22),
                  title: 'Token Ditahan',
                  value: '${summary.escrowHoldBalance} Token',
                  subtitle: 'Untuk sesi terjadwal',
                  onTap: () {
                    HapticFeedback.selectionClick();
                    _showHeldTokenInfo(context);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _BreakdownTile(
                  icon: Icons.account_balance_wallet_rounded,
                  accentColor: AppColors.textSecondary,
                  backgroundColor: AppColors.surfaceVariant,
                  borderColor: AppColors.border,
                  title: 'Total Token',
                  value: '${summary.totalBalance} Token',
                  subtitle: 'Siap pakai + ditahan',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showHeldTokenInfo(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.escrowPurple.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.lock_clock_rounded,
                      color: AppColors.escrowPurple,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Tentang Token Ditahan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Saat kamu memesan sesi belajar, 1 token disimpan sementara oleh sistem agar aman untuk kedua pihak.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
              _InfoBullet(
                icon: Icons.check_circle_outline_rounded,
                color: AppColors.dinusGreen,
                text: 'Token diteruskan ke tutor setelah presensi dan ulasan selesai.',
              ),
              const SizedBox(height: 8),
              _InfoBullet(
                icon: Icons.replay_rounded,
                color: AppColors.primary,
                text: 'Jika sesi dibatalkan atau tutor tidak merespons, 1 token kembali utuh.',
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Mengerti'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TokenAllocationBar extends StatelessWidget {
  final double availableRatio;
  final double heldRatio;
  final int availableCount;
  final int heldCount;

  const _TokenAllocationBar({
    required this.availableRatio,
    required this.heldRatio,
    required this.availableCount,
    required this.heldCount,
  });

  @override
  Widget build(BuildContext context) {
    final availableFlex = (availableRatio * 100).round();
    final heldFlex = (heldRatio * 100).round();
    final hasAny = availableFlex + heldFlex > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 8,
            child: hasAny
                ? Row(
                    children: [
                      if (availableFlex > 0)
                        Expanded(
                          flex: availableFlex,
                          child: Container(color: AppColors.primary),
                        ),
                      if (availableFlex > 0 && heldFlex > 0)
                        const SizedBox(width: 2),
                      if (heldFlex > 0)
                        Expanded(
                          flex: heldFlex,
                          child: Container(color: AppColors.escrowPurple),
                        ),
                    ],
                  )
                : Container(color: AppColors.surfaceVariant),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 14,
          runSpacing: 4,
          children: [
            _LegendDot(
              color: AppColors.primary,
              label: 'Siap pakai: $availableCount',
            ),
            _LegendDot(
              color: AppColors.escrowPurple,
              label: 'Ditahan sesi: $heldCount',
            ),
          ],
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _BreakdownTile extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final Color backgroundColor;
  final Color borderColor;
  final String title;
  final String value;
  final String subtitle;
  final VoidCallback? onTap;

  const _BreakdownTile({
    required this.icon,
    required this.accentColor,
    required this.backgroundColor,
    required this.borderColor,
    required this.title,
    required this.value,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(minHeight: 62),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: accentColor),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: accentColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (onTap != null) ...[
                          const SizedBox(width: 3),
                          Icon(
                            Icons.info_outline_rounded,
                            size: 12,
                            color: accentColor,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 1),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoBullet extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _InfoBullet({
    required this.icon,
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textPrimary,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
