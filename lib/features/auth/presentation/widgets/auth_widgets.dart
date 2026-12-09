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
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        boxShadow: AppColors.headerShadow,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              topPadding + (showBackButton ? 12 : 24),
              20,
              showBrandEmblem ? 32 : 24,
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
                            onPressed:
                                onBack ?? () => Navigator.of(context).pop(),
                            tooltip: 'Kembali',
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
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
                        if (showBackButton) const SizedBox(width: 8),
                        const UdinusLogoBadge(size: 32),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.2),
                                  ),
                                ),
                                child: Text(
                                  stepLabel!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textOnNavySecondary,
                                  ),
                                  maxLines: 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ] else
                        const Spacer(),
                      if (demoLabel != null && onDemoTap != null)
                        TextButton.icon(
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            onDemoTap!();
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.tokenGold,
                            minimumSize: const Size(44, 44),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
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
                            size: 16,
                            color: AppColors.tokenGold,
                          ),
                          label: Text(
                            demoLabel!,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),

                if (showBrandEmblem) ...[
                  const UdinusLogoBadge(size: 72),
                  const SizedBox(height: 16),
                ] else ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Universitas Dian Nuswantoro',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textOnNavySecondary,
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
                    fontWeight: FontWeight.w700,
                    color: AppColors.textOnNavy,
                    letterSpacing: -0.3,
                    height: 1.2,
                  ),
                ),
                if (showBrandEmblem) ...[
                  const SizedBox(height: 4),
                  const Text(
                    'Universitas Dian Nuswantoro',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textOnNavySecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  textAlign:
                      showBrandEmblem ? TextAlign.center : TextAlign.start,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.82),
                    fontWeight: FontWeight.w400,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ),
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
    this.padding = const EdgeInsets.all(20),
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
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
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
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          if (requiredField)
            const Text(
              ' *',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.dangerDark,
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
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2.4,
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18),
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
  final color = isError ? AppColors.dangerDark : AppColors.dinusGreenDark;
  final icon = isError
      ? Icons.error_outline_rounded
      : Icons.check_circle_outline_rounded;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.surface,
        behavior: SnackBarBehavior.floating,
        elevation: 6,
        duration: const Duration(milliseconds: 3500),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.border),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
}
