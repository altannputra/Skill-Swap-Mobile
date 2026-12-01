import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Clean card container with optional border, solid/subtle gradient background,
/// and smooth touch interactions following Swiss Modernism minimalism.
class GradientCard extends StatelessWidget {
  final Widget child;
  final Gradient? backgroundGradient;
  final Color? backgroundColor;
  final Gradient? borderGradient;
  final Color? borderColor;
  final double borderWidth;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final List<BoxShadow>? shadows;

  const GradientCard({
    super.key,
    required this.child,
    this.backgroundGradient,
    this.backgroundColor,
    this.borderGradient,
    this.borderColor,
    this.borderWidth = 1.0,
    this.borderRadius = 16.0,
    this.padding = const EdgeInsets.all(16.0),
    this.onTap,
    this.shadows,
  });

  @override
  Widget build(BuildContext context) {
    final borderCol = borderColor ?? AppColors.border;
    final bgCol = backgroundColor ?? AppColors.surface;

    Widget cardContent = Container(
      decoration: BoxDecoration(
        color: backgroundGradient == null ? bgCol : null,
        gradient: backgroundGradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: borderGradient == null
            ? Border.all(color: borderCol, width: borderWidth)
            : null,
        boxShadow: shadows,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          splashColor: AppColors.primary.withValues(alpha: 0.12),
          highlightColor: AppColors.primaryLight.withValues(alpha: 0.05),
          child: cardContent,
        ),
      );
    }

    return cardContent;
  }
}
