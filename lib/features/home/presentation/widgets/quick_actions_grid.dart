import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Menu Layanan Sesi ("Quick Actions Grid").
/// Quiet chrome: uniform neutral-tinted icon wells on 4px grid, subtle press scale,
/// and zero colored glow shadows so hero cards carry visual emphasis.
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
      _ActionTile(
        title: 'Scan QR Sesi',
        subtitle: 'Presensi layar Learner',
        icon: Icons.qr_code_scanner_rounded,
        accentColor: AppColors.primary,
        onTap: onScanQrTap,
      ),
      _ActionTile(
        title: 'Cari Tutor',
        subtitle: 'Eksplorasi keahlian',
        icon: Icons.person_search_outlined,
        accentColor: AppColors.primary,
        onTap: onExploreTutorsTap,
      ),
      _ActionTile(
        title: 'Minta Diajari',
        subtitle: 'Post kebutuhan belajar',
        icon: Icons.post_add_rounded,
        accentColor: AppColors.primary,
        onTap: onRequestSkillTap,
      ),
      _ActionTile(
        title: 'Jadwal Sesi',
        subtitle: 'Kalender barter',
        icon: Icons.calendar_today_outlined,
        accentColor: AppColors.primary,
        onTap: onScheduleTap,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Menu Layanan Sesi',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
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

class _ActionTile extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final VoidCallback? onTap;

  const _ActionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    this.onTap,
  });

  @override
  State<_ActionTile> createState() => _ActionTileState();
}

class _ActionTileState extends State<_ActionTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: AppTypography.motionCurve,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 1),
          boxShadow: AppColors.clayShadow,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTapDown: (_) => setState(() => _pressed = true),
            onTapCancel: () => setState(() => _pressed = false),
            onTapUp: (_) => setState(() => _pressed = false),
            onTap: () {
              HapticFeedback.lightImpact();
              widget.onTap?.call();
            },
            borderRadius: BorderRadius.circular(16),
            splashColor: widget.accentColor.withValues(alpha: 0.08),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primaryFill,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.16),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      widget.icon,
                      color: widget.accentColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
