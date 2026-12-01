import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/udinus_logo_badge.dart';

/// Shared Dinus Navy curved header used across Login, Register, and OTP pages
/// to preserve visual continuity and brand anchoring.
class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool showBackButton;
  final VoidCallback? onBack;
  final String? stepLabel;
  final String? demoLabel;
  final VoidCallback? onDemoTap;
  final bool showBrandEmblem;

  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.showBackButton = false,
    this.onBack,
    this.stepLabel,
    this.demoLabel,
    this.onDemoTap,
    this.showBrandEmblem = false,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppColors.dinusHeaderGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        boxShadow: AppColors.headerShadow,
      ),
      child: Stack(
        children: [
          // Subtle decorative background circles (low visual noise)
          Positioned(
            top: -36,
            right: -28,
            child: IgnorePointer(
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -44,
            left: -24,
            child: IgnorePointer(
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryLight.withValues(alpha: 0.08),
                ),
              ),
            ),
          ),

          // Main header content constrained for readability on wide screens
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  topPadding + (showBackButton ? 12 : 24),
                  20,
                  showBrandEmblem ? 34 : 26,
                ),
                child: Column(
                  crossAxisAlignment: showBrandEmblem
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    if (showBackButton || demoLabel != null || stepLabel != null)
                      Row(
                        children: [
                          if (showBackButton)
                            Semantics(
                              button: true,
                              label: 'Kembali ke halaman sebelumnya',
                              child: IconButton(
                                onPressed: onBack ?? () => Navigator.of(context).pop(),
                                tooltip: 'Kembali',
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                                style: IconButton.styleFrom(
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.arrow_back_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          if (stepLabel != null) ...[
                            if (showBackButton) const SizedBox(width: 10),
                            const UdinusLogoBadge(size: 34),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.2),
                                ),
                              ),
                              child: Text(
                                stepLabel!,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textOnNavySecondary,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                          ],
                          const Spacer(),
                          if (demoLabel != null && onDemoTap != null)
                            TextButton.icon(
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                onDemoTap!();
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.tokenGold,
                                minimumSize: const Size(48, 44),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                backgroundColor:
                                    AppColors.tokenGold.withValues(alpha: 0.14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: AppColors.tokenGold
                                        .withValues(alpha: 0.35),
                                  ),
                                ),
                              ),
                              icon: const Icon(
                                Icons.bolt_rounded,
                                size: 15,
                                color: AppColors.tokenGold,
                              ),
                              label: Text(
                                demoLabel!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),

                    if (showBrandEmblem) ...[
                      const UdinusLogoBadge(size: 72),
                      const SizedBox(height: 16),
                    ] else ...[
                      const SizedBox(height: 14),
                      const Text(
                        'Universitas Dian Nuswantoro',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textOnNavySecondary,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],

                    Text(
                      title,
                      textAlign:
                          showBrandEmblem ? TextAlign.center : TextAlign.start,
                      style: TextStyle(
                        fontSize: showBrandEmblem ? 28 : 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textOnNavy,
                        letterSpacing: -0.4,
                        height: 1.2,
                      ),
                    ),
                    if (showBrandEmblem) ...[
                      const SizedBox(height: 4),
                      const Text(
                        'Universitas Dian Nuswantoro',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textOnNavySecondary,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      textAlign:
                          showBrandEmblem ? TextAlign.center : TextAlign.start,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.white.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Centered, width-constrained Claymorphism-lite card container so forms stay
/// crisp on both 360px mobile viewports and desktop/web displays.
class AuthConstrainedCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const AuthConstrainedCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            width: double.infinity,
            padding: padding,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border, width: 1.4),
              boxShadow: AppColors.clayShadow,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class AuthFieldLabel extends StatelessWidget {
  final String label;
  final bool requiredField;
  final Widget? trailing;

  const AuthFieldLabel({
    super.key,
    required this.label,
    this.requiredField = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          if (requiredField)
            const Text(
              ' *',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.danger,
              ),
            ),
          if (trailing != null) ...[
            const Spacer(),
            trailing!,
          ],
        ],
      ),
    );
  }
}

class AuthPrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isLoading;
  final VoidCallback? onPressed;

  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.icon,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading
          ? null
          : () {
              HapticFeedback.lightImpact();
              onPressed?.call();
            },
      child: isLoading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2.4,
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 19),
                const SizedBox(width: 8),
                Text(label),
              ],
            ),
    );
  }
}

void showAuthSnackBar(
  BuildContext context, {
  required String message,
  bool isError = true,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_outline_rounded,
              color: Colors.white,
              size: 19,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? AppColors.danger : AppColors.dinusGreen,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 3500),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
}
