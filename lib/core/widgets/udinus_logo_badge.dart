import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Official UDINUS emblem inside a crisp white badge with proper clear space
/// so dark emblem text stays legible on Dinus Navy and light surfaces.
class UdinusLogoBadge extends StatelessWidget {
  final double size;
  final bool isCircle;

  const UdinusLogoBadge({
    super.key,
    this.size = 44,
    this.isCircle = true,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.28);
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.1),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : radius,
        border: Border.all(
          color: AppColors.primaryLight.withValues(alpha: 0.45),
          width: 1.4,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x260D1B4B),
            offset: Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: Image.asset(
        'assets/images/udinus_logo.png',
        width: size * 0.8,
        height: size * 0.8,
        fit: BoxFit.contain,
        semanticLabel: 'Logo Universitas Dian Nuswantoro (UDINUS)',
        errorBuilder: (_, __, ___) => Icon(
          Icons.school_rounded,
          size: size * 0.52,
          color: AppColors.headerNavy,
        ),
      ),
    );
  }
}
