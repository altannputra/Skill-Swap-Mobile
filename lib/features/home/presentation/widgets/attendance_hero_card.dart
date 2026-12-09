import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pinput/pinput.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/gradient_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/active_session.dart';
import 'attendance_qr_modal.dart';

/// Active Session & Attendance Hero Card.
/// Features: booking code badge, Proof of Learning animated progress & checklist,
/// real QR modal for Learner, and Pinput 4-digit OTP validation for Tutor.
class AttendanceHeroCard extends StatelessWidget {
  final ActiveSession session;
  final bool isLearner;
  final ValueChanged<int>? onToggleObjective;
  final ValueChanged<String>? onValidateOtp;
  final VoidCallback? onDisputeTap;

  const AttendanceHeroCard({
    super.key,
    required this.session,
    required this.isLearner,
    this.onToggleObjective,
    this.onValidateOtp,
    this.onDisputeTap,
  });

  String _scheduleLabel(DateTime scheduledAt) {
    final diff = scheduledAt.difference(DateTime.now()).inMinutes;
    if (diff > 0 && diff <= 120) {
      return 'Mulai dalam $diff menit · ${session.durationMinutes} mnt';
    }
    return 'Durasi ${session.durationMinutes} menit · 1 Token';
  }

  void _showOtpInputDialog(BuildContext context) {
    final pinController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
        title: const Row(
          children: [
            Icon(Icons.pin_outlined, color: AppColors.primary, size: 20),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Input OTP Kehadiran',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              'Masukkan 4-digit kode OTP dari layar Learner untuk memvalidasi presensi dan mencairkan token.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            Pinput(
              length: 4,
              controller: pinController,
              autofocus: true,
              autofillHints: const [AutofillHints.oneTimeCode],
              hapticFeedbackType: HapticFeedbackType.lightImpact,
              defaultPinTheme: PinTheme(
                width: 52,
                height: 56,
                textStyle: AppTypography.mono(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
              ),
              focusedPinTheme: PinTheme(
                width: 52,
                height: 56,
                textStyle: AppTypography.mono(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                pinController.setText(session.otpCode);
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryFill,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.bolt_rounded,
                      size: 16,
                      color: AppColors.primaryDark,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Isi Kode Demo: ${session.otpCode}',
                      style: AppTypography.mono(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: TextButton.styleFrom(minimumSize: const Size(64, 44)),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final code = pinController.text.trim();
              Navigator.of(ctx).pop();
              onValidateOtp?.call(code);
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(140, 44),
            ),
            child: const Text('Validasi & Selesai'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = session.status == SessionStatusType.completed;
    final totalObj = session.learningObjectives.length;
    final doneObj = session.completedObjectives.where((b) => b).length;
    final progress = totalObj == 0 ? 0.0 : doneObj / totalObj;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header Row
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
                      color:
                          isCompleted ? AppColors.success : AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      isCompleted
                          ? 'Sesi Selesai Divalidasi'
                          : 'Sesi Aktif & Presensi',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusBadge(
              label: isCompleted ? 'Selesai & Cair' : 'Sedang Berjalan',
              type: isCompleted
                  ? SessionStatusType.completed
                  : SessionStatusType.inProgress,
              isSmall: true,
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Main Session Container Card
        GradientCard(
          borderRadius: 20,
          padding: const EdgeInsets.all(20),
          backgroundColor: AppColors.surface,
          borderColor: isCompleted
              ? AppColors.dinusGreen.withValues(alpha: 0.4)
              : AppColors.border,
          borderWidth: 1,
          shadows: AppColors.clayShadow,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category + Booking Code + Mode Tag
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          session.category,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            session.bookingCode,
                            style: AppTypography.mono(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          session.meetingMode == MeetingMode.offline
                              ? Icons.place_outlined
                              : Icons.videocam_outlined,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          session.meetingMode == MeetingMode.offline
                              ? 'Tatap Muka'
                              : 'Online',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Text(
                session.skillTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  height: 1.35,
                ),
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  const Icon(
                    Icons.schedule_outlined,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _scheduleLabel(session.scheduledAt),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Partner Identity & Campus Spot Block
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const SizedBox(
                          width: 24,
                          child: Icon(
                            Icons.person_outline_rounded,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${session.partnerRole}: ',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                TextSpan(
                                  text: '${session.partnerName} ',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                TextSpan(
                                  text: '(${session.partnerNim})',
                                  style: AppTypography.mono(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(
                          width: 24,
                          child: Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            session.locationDetails,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                              height: 1.35,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Proof of Learning: Progress Bar + Interactive Checklist (SKPL-SKW-F09)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Row(
                            children: [
                              SizedBox(
                                width: 24,
                                child: Icon(
                                  Icons.fact_check_outlined,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                              ),
                              SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Target Capaian Belajar',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: doneObj == totalObj && totalObj > 0
                                ? AppColors.dinusGreenBg
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: doneObj == totalObj && totalObj > 0
                                  ? AppColors.dinusGreen.withValues(alpha: 0.3)
                                  : AppColors.border,
                            ),
                          ),
                          child: Text(
                            '$doneObj/$totalObj',
                            style: AppTypography.mono(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: doneObj == totalObj && totalObj > 0
                                  ? AppColors.dinusGreenDark
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: progress),
                        duration: const Duration(milliseconds: 280),
                        curve: AppTypography.motionCurve,
                        builder: (context, val, _) => LinearProgressIndicator(
                          value: val,
                          minHeight: 6,
                          backgroundColor: AppColors.border,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            doneObj == totalObj && totalObj > 0
                                ? AppColors.dinusGreen
                                : AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...List.generate(session.learningObjectives.length, (idx) {
                      final objective = session.learningObjectives[idx];
                      final isDone = session.completedObjectives[idx];
                      return InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onToggleObjective?.call(idx);
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          curve: AppTypography.motionCurve,
                          constraints: const BoxConstraints(minHeight: 44),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isDone
                                ? AppColors.dinusGreenBg.withValues(alpha: 0.55)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 24,
                                child: Icon(
                                  isDone
                                      ? Icons.check_circle_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                  size: 18,
                                  color: isDone
                                      ? AppColors.dinusGreenDark
                                      : AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  objective,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isDone
                                        ? FontWeight.w500
                                        : FontWeight.w400,
                                    color: isDone
                                        ? AppColors.textPrimary
                                        : AppColors.textSecondary,
                                    decoration: isDone
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Primary Action CTA
              if (isCompleted)
                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.dinusGreenBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.dinusGreen.withValues(alpha: 0.35),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.dinusGreenDark,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Sesi Selesai · 1 Token Cair ke Tutor',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.dinusGreenDark,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                )
              else if (isLearner)
                ElevatedButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    AttendanceQrModal.show(context, session);
                  },
                  icon: const Icon(Icons.qr_code_2_rounded, size: 20),
                  label: const Text('Tampilkan QR & OTP Kehadiran'),
                )
              else
                ElevatedButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    _showOtpInputDialog(context);
                  },
                  icon: const Icon(Icons.pin_outlined, size: 20),
                  label: const Text('Validasi OTP dari Learner'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
