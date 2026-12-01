import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';

/// Menu Layanan Sesi ("Quick Actions Grid").
/// Claymorphism-lite squircle tiles with Material ripple & haptic feedback.
/// Adapts between 2x2 (mobile/column) and 4-in-row (wide single column).
class QuickActionsGrid extends StatelessWidget {
  final VoidCallback? onScanQrTap;
  final VoidCallback? onExploreTutorsTap;
  final VoidCallback? onRequestSkillTap;
  final VoidCallback? onScheduleTap;

  const QuickActionsGrid({
    super.key,
    this.onScanQrTap,
    this.onExploreTutorsTap,
    this.onRequestSkillTap,
    this.onScheduleTap,
  });

  @override
  Widget build(BuildContext context) {
    final tiles = [
      _DinusMenuTile(
        title: 'Scan QR Sesi',
        subtitle: 'Presensi layar Learner',
        icon: Icons.qr_code_scanner_rounded,
        squircleColor: AppColors.dinusGreen,
        onTap: onScanQrTap,
      ),
      _DinusMenuTile(
        title: 'Cari Tutor',
        subtitle: 'Eksplorasi keahlian',
        icon: Icons.person_search_rounded,
        squircleColor: AppColors.dinusBlue,
        onTap: onExploreTutorsTap,
      ),
      _DinusMenuTile(
        title: 'Minta Diajari',
        subtitle: 'Post kebutuhan belajar',
        icon: Icons.post_add_rounded,
        squircleColor: AppColors.dinusAmber,
        onTap: onRequestSkillTap,
      ),
      _DinusMenuTile(
        title: 'Jadwal Sesi',
        subtitle: 'Kalender barter',
        icon: Icons.calendar_month_rounded,
        squircleColor: AppColors.dinusPurple,
        onTap: onScheduleTap,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(
              Icons.grid_view_rounded,
              size: 17,
              color: AppColors.primary,
            ),
            SizedBox(width: 8),
            Text(
              'Menu Layanan Sesi',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 600) {
              return Row(
                children: [
                  for (int i = 0; i < tiles.length; i++) ...[
                    Expanded(child: tiles[i]),
                    if (i < tiles.length - 1) const SizedBox(width: 12),
                  ],
                ],
              );
            }
            return Column(
              children: [
                Row(
                  children: [
                    Expanded(child: tiles[0]),
                    const SizedBox(width: 12),
                    Expanded(child: tiles[1]),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: tiles[2]),
                    const SizedBox(width: 12),
                    Expanded(child: tiles[3]),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _DinusMenuTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color squircleColor;
  final VoidCallback? onTap;

  const _DinusMenuTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.squircleColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: AppColors.clayShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onTap?.call();
          },
          borderRadius: BorderRadius.circular(20),
          splashColor: squircleColor.withValues(alpha: 0.12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: squircleColor,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: squircleColor.withValues(alpha: 0.32),
                        offset: const Offset(0, 4),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, color: Colors.white, size: 22),
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                    height: 1.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
