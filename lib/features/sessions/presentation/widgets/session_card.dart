import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/session_entity.dart';

class SessionCard extends StatelessWidget {
  final SessionEntity session;
  final ValueChanged<int>? onToggleObjective;
  final VoidCallback? onValidateAttendance;
  final VoidCallback? onConfirmSession;
  final VoidCallback? onRejectSession;
  final VoidCallback? onSubmitReview;
  final VoidCallback? onScheduleNextSession;

  const SessionCard({
    super.key,
    required this.session,
    this.onToggleObjective,
    this.onValidateAttendance,
    this.onConfirmSession,
    this.onRejectSession,
    this.onSubmitReview,
    this.onScheduleNextSession,
  });

  String get _avatarSeed => session.userRole == SessionRole.learner
      ? session.tutorNim
      : session.learnerNim;

  String get _avatarUrl =>
      'https://api.dicebear.com/10.x/thumbs/svg?seed=${Uri.encodeComponent(_avatarSeed)}&backgroundColor=b6e3f4,c0aede,d1d4f9,ffd5dc,ffdfbf&backgroundType=gradientLinear';

  String get _partnerDisplayName => session.userRole == SessionRole.learner
      ? session.tutorName
      : session.learnerName;

  String get _partnerDisplayNim => session.userRole == SessionRole.learner
      ? session.tutorNim
      : session.learnerNim;

  String get _partnerRoleLabel =>
      session.userRole == SessionRole.learner ? 'Tutor' : 'Learner';

  String _formatDateTime(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final hour = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year} • $hour:$min WIB';
  }

  int get _currentStepIndex {
    switch (session.status) {
      case SessionStatusType.requested:
      case SessionStatusType.confirmed:
        return 0;
      case SessionStatusType.inProgress:
      case SessionStatusType.awaitingReview:
        return 1;
      case SessionStatusType.completed:
      case SessionStatusType.disputed:
        return 2;
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalObj = session.learningObjectives.length;
    final doneObj = session.completedObjectives.where((c) => c).length;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: AppColors.clayShadow,
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Top Row: Category & Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryFill,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        session.category.icon,
                        size: 13,
                        color: AppColors.primaryDark,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          session.category.label,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(
                label: session.status == SessionStatusType.inProgress
                    ? 'Sesi Berlangsung'
                    : session.status == SessionStatusType.confirmed
                        ? 'Terkonfirmasi'
                        : session.status == SessionStatusType.requested
                            ? 'Menunggu Respon'
                            : session.status == SessionStatusType.awaitingReview
                                ? 'Menunggu Ulasan'
                                : session.status == SessionStatusType.completed
                                    ? 'Selesai'
                                    : 'Batal',
                type: session.status,
                isSmall: true,
              ),
            ],
          ),

          const SizedBox(height: 10),

          // 2. Booking Code & Format Tag
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                session.bookingCode,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.3,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: session.isMultiSession
                      ? AppColors.tokenGold.withValues(alpha: 0.14)
                      : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: session.isMultiSession
                        ? AppColors.tokenGold.withValues(alpha: 0.35)
                        : AppColors.border,
                  ),
                ),
                child: Text(
                  session.formatLabel,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: session.isMultiSession
                        ? AppColors.tokenGoldDark
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),

          // 3. Skill Title
          Text(
            session.skillTitle,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 10),

          // 4. Partner Profile Row
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primaryFill,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primaryLight.withValues(alpha: 0.45),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: SvgPicture.network(
                  _avatarUrl,
                  fit: BoxFit.cover,
                  placeholderBuilder: (_) => Center(
                    child: Text(
                      _partnerDisplayName.isNotEmpty
                          ? _partnerDisplayName[0].toUpperCase()
                          : 'M',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _partnerDisplayName,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: session.userRole == SessionRole.learner
                                ? AppColors.primaryFill
                                : AppColors.tokenGold.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _partnerRoleLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: session.userRole == SessionRole.learner
                                  ? AppColors.primaryDark
                                  : AppColors.tokenGoldDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'NIM: $_partnerDisplayNim',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Slim 3-Step Visual Timeline (Dipesan -> Berlangsung -> Selesai)
          _SessionMiniTimeline(currentStep: _currentStepIndex),

          const SizedBox(height: 12),

          // 5. Schedule Time & Campus Meeting Spot
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 15,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _formatDateTime(session.scheduledAt),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryFill,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        session.isMultiSession
                            ? 'Sesi ${session.currentSessionNumber}/${session.maxSessions} • 60m'
                            : '60 Menit',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      size: 15,
                      color: AppColors.dinusCoral,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${session.meetingSpot} • ${session.locationNotes}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 6. Learning Objectives Checklist (Student-friendly wording)
          if (session.learningObjectives.isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.fact_check_outlined,
                      size: 15,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Target Capaian Belajar',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                Text(
                  '$doneObj/$totalObj Target',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.dinusGreen,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              session.userRole == SessionRole.tutor
                  ? (session.status == SessionStatusType.inProgress
                      ? 'Sebagai Tutor, centang materi yang sudah dikuasai mahasiswa.'
                      : 'Daftar target materi pada pertemuan ini.')
                  : 'Target materi dicentang oleh Tutor saat sesi tatap muka.',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: session.progressPercentage,
                minHeight: 5,
                backgroundColor: AppColors.border,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.dinusGreen,
                ),
              ),
            ),
            const SizedBox(height: 8),
            ...List.generate(totalObj, (idx) {
              final isDone = idx < session.completedObjectives.length &&
                  session.completedObjectives[idx];
              final canToggle = session.userRole == SessionRole.tutor &&
                  session.status == SessionStatusType.inProgress;

              return InkWell(
                onTap: canToggle && onToggleObjective != null
                    ? () {
                        HapticFeedback.selectionClick();
                        onToggleObjective!(idx);
                      }
                    : null,
                borderRadius: BorderRadius.circular(10),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  constraints: const BoxConstraints(minHeight: 40),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isDone
                        ? AppColors.dinusGreen.withValues(alpha: 0.07)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isDone
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 18,
                        color: isDone
                            ? AppColors.dinusGreen
                            : canToggle
                                ? AppColors.primary
                                : AppColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          session.learningObjectives[idx],
                          style: TextStyle(
                            fontSize: 12,
                            color: isDone
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                            fontWeight:
                                isDone ? FontWeight.w600 : FontWeight.w500,
                            decoration:
                                isDone ? TextDecoration.lineThrough : null,
                          ),
                        ),
                      ),
                      if (!canToggle) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isDone
                                ? AppColors.dinusGreen.withValues(alpha: 0.12)
                                : AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isDone ? 'Selesai' : 'Belum',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: isDone
                                  ? AppColors.dinusGreen
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ],

          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 14),

          // 7. Dynamic Action Buttons
          if (session.status == SessionStatusType.requested) ...[
            if (session.userRole == SessionRole.tutor) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        onRejectSession?.call();
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        foregroundColor: AppColors.danger,
                        side: const BorderSide(color: AppColors.danger),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.close_rounded, size: 17),
                      label: const Text(
                        'Tolak',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        onConfirmSession?.call();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.dinusGreen,
                        minimumSize: const Size(0, 44),
                      ),
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: const Text('Terima Sesi'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.hourglass_top_rounded,
                      size: 16,
                      color: AppColors.tokenGoldDark,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Menunggu respon tutor (maksimal 24 jam). 1 Token Anda tetap aman ditahan.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ] else if (session.status == SessionStatusType.inProgress) ...[
            ElevatedButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                onValidateAttendance?.call();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: session.userRole == SessionRole.learner
                    ? AppColors.primary
                    : AppColors.dinusGreen,
              ),
              icon: Icon(
                session.userRole == SessionRole.learner
                    ? Icons.qr_code_2_rounded
                    : Icons.verified_rounded,
                size: 19,
              ),
              label: Text(
                session.userRole == SessionRole.learner
                    ? 'Buka Tiket Presensi (QR / Kode)'
                    : 'Verifikasi Kehadiran Learner',
              ),
            ),
          ] else if (session.status == SessionStatusType.awaitingReview) ...[
            ElevatedButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                onSubmitReview?.call();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.tokenGoldDark,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.stars_rounded, size: 19),
              label: const Text('Beri Ulasan & Cairkan 1 Token'),
            ),
          ] else if (session.status == SessionStatusType.completed) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.dinusGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.dinusGreen.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: AppColors.dinusGreen,
                      ),
                      SizedBox(width: 6),
                      Text(
                        '1 Token Telah Cair ke Tutor',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.dinusGreen,
                        ),
                      ),
                    ],
                  ),
                  if (session.rating != null)
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: AppColors.tokenGoldDark,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          session.rating!.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),

            if (session.hasNextSession) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primaryFill,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.primaryLight.withValues(alpha: 0.4),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.auto_stories_rounded,
                          size: 15,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            session.userRole == SessionRole.learner
                                ? 'Pertemuan ${session.currentSessionNumber} dari ${session.maxSessions} Selesai'
                                : 'Seri Belajar (${session.currentSessionNumber}/${session.maxSessions} Selesai)',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      session.userRole == SessionRole.learner
                          ? 'Ingin lanjut ke ${session.nextSessionBadge}? Token hanya ditahan 1 per pertemuan dan Anda bebas berhenti tanpa penalti.'
                          : 'Menunggu $_partnerDisplayName menentukan jadwal untuk ${session.nextSessionBadge}.',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                    if (session.userRole == SessionRole.learner) ...[
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          onScheduleNextSession?.call();
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 44),
                        ),
                        icon: const Icon(Icons.event_available_rounded, size: 17),
                        label: Text('Jadwalkan ${session.nextSessionBadge}'),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _SessionMiniTimeline extends StatelessWidget {
  final int currentStep; // 0 = Dipesan, 1 = Berlangsung, 2 = Selesai

  const _SessionMiniTimeline({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    const labels = ['Dipesan', 'Berlangsung', 'Selesai'];
    return Row(
      children: List.generate(labels.length * 2 - 1, (idx) {
        if (idx.isOdd) {
          final stepLeft = idx ~/ 2;
          final active = currentStep > stepLeft;
          return Expanded(
            child: Container(
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              color: active ? AppColors.dinusGreen : AppColors.border,
            ),
          );
        }
        final step = idx ~/ 2;
        final done = currentStep > step;
        final current = currentStep == step;
        final color = done
            ? AppColors.dinusGreen
            : current
                ? AppColors.primary
                : AppColors.textTertiary;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 4),
            Text(
              labels[step],
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: current || done ? FontWeight.w700 : FontWeight.w500,
                color: current || done
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
              ),
            ),
          ],
        );
      }),
    );
  }
}
