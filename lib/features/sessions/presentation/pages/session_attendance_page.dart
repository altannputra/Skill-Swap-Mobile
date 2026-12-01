import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/udinus_logo_badge.dart';
import '../../data/repositories/mock_session_repository_impl.dart';
import '../../domain/entities/session_entity.dart';
import '../../domain/repositories/session_repository.dart';
import '../../domain/usecases/confirm_session_usecase.dart';
import '../../domain/usecases/get_sessions_usecase.dart';
import '../../domain/usecases/reject_session_usecase.dart';
import '../../domain/usecases/schedule_next_session_usecase.dart';
import '../../domain/usecases/submit_review_usecase.dart';
import '../../domain/usecases/toggle_objective_usecase.dart';
import '../../domain/usecases/validate_attendance_usecase.dart';
import '../cubit/session_cubit.dart';
import '../cubit/session_state.dart';
import '../widgets/attendance_scanner_dialog.dart';
import '../widgets/schedule_next_session_dialog.dart';
import '../widgets/session_card.dart';
import '../widgets/session_review_dialog.dart';
import '../widgets/session_tab_bar.dart';

class SessionAttendancePage extends StatelessWidget {
  const SessionAttendancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = MockSessionRepositoryImpl();

    return BlocProvider(
      create: (_) => SessionCubit(
        getSessions: GetSessionsUseCase(repo),
        confirmSession: ConfirmSessionUseCase(repo),
        rejectSession: RejectSessionUseCase(repo),
        toggleObjective: ToggleObjectiveUseCase(repo),
        validateAttendance: ValidateAttendanceUseCase(repo),
        submitReview: SubmitReviewUseCase(repo),
        scheduleNextSession: ScheduleNextSessionUseCase(repo),
      )..loadSessions(),
      child: const _SessionAttendanceView(),
    );
  }
}

class _SessionAttendanceView extends StatefulWidget {
  const _SessionAttendanceView();

  @override
  State<_SessionAttendanceView> createState() => _SessionAttendanceViewState();
}

class _SessionAttendanceViewState extends State<_SessionAttendanceView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SessionEntity> _filterBySearch(
    List<SessionEntity> sessions,
    String query,
  ) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return sessions;
    return sessions.where((s) {
      return s.skillTitle.toLowerCase().contains(q) ||
          s.bookingCode.toLowerCase().contains(q) ||
          s.tutorName.toLowerCase().contains(q) ||
          s.learnerName.toLowerCase().contains(q) ||
          s.meetingSpot.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocConsumer<SessionCubit, SessionState>(
        listenWhen: (prev, curr) {
          if (curr is SessionLoaded) {
            return curr.successMessage != null || curr.errorMessage != null;
          }
          return false;
        },
        listener: (context, state) {
          if (state is SessionLoaded) {
            if (state.successMessage != null) {
              _showFeedbackSnack(
                context,
                message: state.successMessage!,
                isError: false,
              );
            } else if (state.errorMessage != null) {
              _showFeedbackSnack(
                context,
                message: state.errorMessage!,
                isError: true,
              );
            }
          }
        },
        builder: (context, state) {
          final loaded = state is SessionLoaded ? state : null;
          final activeRole = loaded?.activeRole ?? SessionRole.learner;

          return Column(
            children: [
              // 1. Dinus Navy Header (aligned with Auth & Home)
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: AppColors.dinusHeaderGradient,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                  boxShadow: AppColors.headerShadow,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        topPadding + 14,
                        20,
                        20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const UdinusLogoBadge(size: 46),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Sesi & Presensi',
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textOnNavy,
                                        letterSpacing: -0.5,
                                        height: 1.1,
                                      ),
                                    ),
                                    SizedBox(height: 3),
                                    Text(
                                      'Universitas Dian Nuswantoro',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textOnNavySecondary,
                                        letterSpacing: 0.15,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Validasi kehadiran tatap muka dan target capaian belajar.',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textOnNavySecondary,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Role Switcher
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.18),
                              ),
                            ),
                            child: Row(
                              children: [
                                _RolePill(
                                  label: 'Mode Belajar',
                                  icon: Icons.school_rounded,
                                  active: activeRole == SessionRole.learner,
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    context
                                        .read<SessionCubit>()
                                        .setRole(SessionRole.learner);
                                  },
                                ),
                                const SizedBox(width: 4),
                                _RolePill(
                                  label: 'Mode Mengajar',
                                  icon: Icons.workspace_premium_rounded,
                                  active: activeRole == SessionRole.tutor,
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    context
                                        .read<SessionCubit>()
                                        .setRole(SessionRole.tutor);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // 2. Status Filter Tabs
              SessionTabBar(
                activeFilter: loaded?.activeFilter ?? SessionTabFilter.all,
                onFilterChanged: (filter) {
                  context.read<SessionCubit>().setFilter(filter);
                },
                inProgressCount: loaded?.inProgressCount ?? 0,
                scheduledCount: (loaded?.scheduledCount ?? 0) +
                    (loaded?.requestedCount ?? 0),
                completedCount: loaded?.completedCount ?? 0,
                totalCount: loaded?.sessions.length ?? 0,
              ),

              const SizedBox(height: 12),

              // 3. Compact Search Field
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _searchController,
                      builder: (context, value, _) => TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText:
                              'Cari topik sesi, nama partner, atau kode booking...',
                          fillColor: AppColors.surface,
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            size: 20,
                            color: AppColors.textSecondary,
                          ),
                          suffixIcon: value.text.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Hapus pencarian',
                                  onPressed: _searchController.clear,
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: AppColors.textSecondary,
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // 4. Responsive Session List
              Expanded(
                child: state is SessionLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : loaded == null
                        ? _buildEmptyState(context, hasSearch: false)
                        : ValueListenableBuilder<TextEditingValue>(
                            valueListenable: _searchController,
                            builder: (context, searchVal, _) {
                              final filtered = _filterBySearch(
                                loaded.sessions,
                                searchVal.text,
                              );
                              if (filtered.isEmpty) {
                                return _buildEmptyState(
                                  context,
                                  hasSearch: searchVal.text.trim().isNotEmpty,
                                );
                              }

                              return RefreshIndicator(
                                onRefresh: () =>
                                    context.read<SessionCubit>().loadSessions(),
                                color: AppColors.primary,
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(maxWidth: 960),
                                    child: LayoutBuilder(
                                      builder: (context, constraints) {
                                        final isWide =
                                            constraints.maxWidth >= 780;
                                        if (!isWide) {
                                          return ListView.separated(
                                            padding: const EdgeInsets.fromLTRB(
                                              20,
                                              4,
                                              20,
                                              28,
                                            ),
                                            itemCount: filtered.length,
                                            separatorBuilder: (_, __) =>
                                                const SizedBox(height: 14),
                                            itemBuilder: (ctx, index) =>
                                                _buildSessionCard(
                                              ctx,
                                              filtered[index],
                                            ),
                                          );
                                        }

                                        // Wide 2-column paired rows
                                        final rowCount =
                                            (filtered.length / 2).ceil();
                                        return ListView.separated(
                                          padding: const EdgeInsets.fromLTRB(
                                            20,
                                            4,
                                            20,
                                            28,
                                          ),
                                          itemCount: rowCount,
                                          separatorBuilder: (_, __) =>
                                              const SizedBox(height: 16),
                                          itemBuilder: (ctx, rowIndex) {
                                            final leftIdx = rowIndex * 2;
                                            final rightIdx = leftIdx + 1;
                                            return Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: _buildSessionCard(
                                                    ctx,
                                                    filtered[leftIdx],
                                                  ),
                                                ),
                                                const SizedBox(width: 16),
                                                Expanded(
                                                  child: rightIdx <
                                                          filtered.length
                                                      ? _buildSessionCard(
                                                          ctx,
                                                          filtered[rightIdx],
                                                        )
                                                      : const SizedBox.shrink(),
                                                ),
                                              ],
                                            );
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSessionCard(BuildContext context, SessionEntity session) {
    return SessionCard(
      session: session,
      onToggleObjective: (objIdx) {
        context.read<SessionCubit>().toggleObjective(session.id, objIdx);
      },
      onValidateAttendance: () {
        AttendanceScannerDialog.show(
          context,
          session: session,
          onValidate: (otp) {
            context.read<SessionCubit>().validateAttendance(
                  sessionId: session.id,
                  otpOrQrCode: otp,
                );
          },
        );
      },
      onConfirmSession: () {
        context.read<SessionCubit>().confirmSession(session.id);
      },
      onRejectSession: () => _showRejectDialog(context, session.id),
      onSubmitReview: () {
        SessionReviewDialog.show(
          context,
          session: session,
          onSubmit: (rating, comment) {
            context.read<SessionCubit>().submitReview(
                  sessionId: session.id,
                  rating: rating,
                  comment: comment,
                );
          },
        );
      },
      onScheduleNextSession: session.userRole == SessionRole.learner
          ? () {
              ScheduleNextSessionDialog.show(
                context,
                session: session,
                onConfirm: (date, spot, notes) {
                  context.read<SessionCubit>().scheduleNextSession(
                        previousSessionId: session.id,
                        scheduledAt: date,
                        meetingSpot: spot,
                        locationNotes: notes,
                      );
                },
              );
            }
          : null,
    );
  }

  Widget _buildEmptyState(BuildContext context, {required bool hasSearch}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(
                hasSearch ? Icons.search_off_rounded : Icons.event_note_rounded,
                size: 28,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              hasSearch
                  ? 'Sesi tidak ditemukan'
                  : 'Belum ada sesi pada kategori ini',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              hasSearch
                  ? 'Coba kata kunci topik, nama partner, atau kode booking lain.'
                  : 'Pesan sesi baru di tab Eksplor atau terima permintaan belajar yang masuk.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFeedbackSnack(
    BuildContext context, {
    required String message,
    required bool isError,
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
                    : Icons.check_circle_rounded,
                color: Colors.white,
                size: 19,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(fontSize: 12.5, color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: isError ? AppColors.danger : AppColors.dinusGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  void _showRejectDialog(BuildContext context, String sessionId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.danger),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Tolak Sesi Belajar?',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: const Text(
          '1 Token yang ditahan akan otomatis dikembalikan penuh ke dompet Learner.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: TextButton.styleFrom(minimumSize: const Size(64, 44)),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context
                  .read<SessionCubit>()
                  .rejectSession(sessionId, 'Jadwal bertabrakan');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              minimumSize: const Size(120, 44),
            ),
            child: const Text('Ya, Tolak Sesi'),
          ),
        ],
      ),
    );
  }
}

class _RolePill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _RolePill({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              constraints: const BoxConstraints(minHeight: 42),
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
              decoration: BoxDecoration(
                color: active ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                boxShadow: active
                    ? const [
                        BoxShadow(
                          color: Color(0x26000000),
                          offset: Offset(0, 2),
                          blurRadius: 6,
                        ),
                      ]
                    : null,
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: 16,
                    color: active
                        ? AppColors.headerNavy
                        : AppColors.textOnNavySecondary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                        color: active
                            ? AppColors.headerNavy
                            : AppColors.textOnNavySecondary,
                        letterSpacing: -0.2,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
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
