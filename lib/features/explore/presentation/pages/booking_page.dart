import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../home/domain/entities/active_session.dart';
import '../../data/repositories/mock_explore_repository_impl.dart';
import '../../domain/entities/booking_request.dart';
import '../../domain/entities/tutor_profile.dart';
import '../../domain/entities/tutor_skill.dart';
import '../../domain/usecases/create_booking_usecase.dart';
import '../cubit/booking_cubit.dart';
import '../cubit/booking_state.dart';
import '../widgets/campus_meeting_spot_picker.dart';
import '../widgets/learning_objectives_input.dart';

class BookingPage extends StatelessWidget {
  final TutorProfile tutor;
  final TutorSkill selectedSkill;

  const BookingPage({
    super.key,
    required this.tutor,
    required this.selectedSkill,
  });

  @override
  Widget build(BuildContext context) {
    final repo = MockExploreRepositoryImpl();

    return BlocProvider(
      create: (_) => BookingCubit(
        createBooking: CreateBookingUseCase(repo),
      ),
      child: _BookingView(
        tutor: tutor,
        selectedSkill: selectedSkill,
      ),
    );
  }
}

class _BookingView extends StatefulWidget {
  final TutorProfile tutor;
  final TutorSkill selectedSkill;

  const _BookingView({
    required this.tutor,
    required this.selectedSkill,
  });

  @override
  State<_BookingView> createState() => _BookingViewState();
}

class _BookingViewState extends State<_BookingView> {
  MeetingMode _meetingMode = MeetingMode.offline;
  String _selectedSpot = CampusMeetingSpotPicker.spots.first.title;
  final _locationNotesController = TextEditingController(
    text: 'Meja no. 4 dekat jendela',
  );

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 10, minute: 0);

  List<String> _objectives = [
    'Memahami implementasi praktis materi yang diajarkan',
  ];

  @override
  void dispose() {
    _locationNotesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    HapticFeedback.selectionClick();
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: now.add(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 14)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    HapticFeedback.selectionClick();
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _showErrorSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AppColors.dangerDark,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.border),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      );
  }

  void _submit() {
    final scheduledDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final cleanObjectives = _objectives
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    if (cleanObjectives.isEmpty) {
      _showErrorSnack('Tuliskan minimal 1 target belajar');
      return;
    }

    HapticFeedback.lightImpact();
    final request = BookingRequest(
      tutorId: widget.tutor.id,
      tutorName: widget.tutor.name,
      tutorNim: widget.tutor.nim,
      skillId: widget.selectedSkill.id,
      skillTitle: widget.selectedSkill.title,
      category: widget.selectedSkill.category.label,
      learnerId: 'usr_me',
      learnerName: 'Altan Pramana',
      learnerNim: '111202516177',
      scheduledAt: scheduledDateTime,
      durationMinutes: 60,
      meetingMode: _meetingMode,
      meetingSpot:
          _meetingMode == MeetingMode.offline ? _selectedSpot : 'Online Meet',
      locationNotes: _locationNotesController.text.trim(),
      learningObjectives: cleanObjectives,
      escrowTokens: 1,
      sessionFormat: widget.selectedSkill.format,
      sessionNumber: 1,
      totalSessions: widget.selectedSkill.sessionsCount,
    );

    context.read<BookingCubit>().submitBooking(request);
  }

  void _showSuccessDialog(ActiveSession session) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
        title: const Row(
          children: [
            Icon(
              Icons.check_circle_rounded,
              color: AppColors.dinusGreenDark,
              size: 20,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Pemesanan Berhasil',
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.selectedSkill.isMultiSession
                  ? 'Jadwal Pertemuan 1 dari ${widget.selectedSkill.sessionsCount} berhasil diajukan dengan kode ${session.bookingCode}.'
                  : 'Permintaan sesi belajar berhasil dikirim dengan kode ${session.bookingCode}.',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.escrowPurpleBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.escrowPurple.withValues(alpha: 0.25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 16,
                        color: AppColors.escrowPurpleDark,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.selectedSkill.isMultiSession
                            ? '1 Token Ditahan untuk Sesi 1'
                            : '1 Token Aman Ditahan',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.escrowPurpleDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.selectedSkill.isMultiSession
                        ? 'Tutor memiliki maksimal 24 jam untuk konfirmasi. Token pertemuan berikutnya tetap utuh di dompet Anda.'
                        : 'Tutor memiliki waktu 24 jam untuk konfirmasi. Token baru cair setelah kehadiran divalidasi dan ulasan dikirim.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final formattedDate =
        '${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}';
    final formattedTime =
        '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')} WIB';

    return BlocListener<BookingCubit, BookingState>(
      listener: (context, state) {
        if (state is BookingSuccess) {
          _showSuccessDialog(state.session);
        }
        if (state is BookingError) {
          _showErrorSnack(state.message);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            // 1. Dinus Navy Header
            Container(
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
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, topPadding + 12, 20, 20),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Kembali',
                          onPressed: () => Navigator.of(context).pop(),
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.18),
                              ),
                            ),
                          ),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.selectedSkill.isMultiSession
                                    ? 'Pesan Pertemuan 1/${widget.selectedSkill.sessionsCount}'
                                    : 'Formulir Pemesanan Sesi',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textOnNavy,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Universitas Dian Nuswantoro · 1 Token = 1 Jam',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.textOnNavySecondary,
                                ),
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

            // 2. Form Body Content
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Summary Card
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                            boxShadow: AppColors.clayShadow,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: const Icon(
                                  Icons.school_outlined,
                                  size: 20,
                                  color: AppColors.headerNavy,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            widget.selectedSkill.title,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textPrimary,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: widget
                                                    .selectedSkill.isMultiSession
                                                ? AppColors.tokenGoldBg
                                                : AppColors.surfaceVariant,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            border: Border.all(
                                              color: widget.selectedSkill
                                                      .isMultiSession
                                                  ? AppColors.tokenGold
                                                      .withValues(alpha: 0.35)
                                                  : AppColors.border,
                                            ),
                                          ),
                                          child: Text(
                                            widget.selectedSkill
                                                .formatShortLabel,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: widget.selectedSkill
                                                      .isMultiSession
                                                  ? AppColors.tokenGoldDark
                                                  : AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(
                                            text: 'Tutor: ${widget.tutor.name} ',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textSecondary,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                          TextSpan(
                                            text: '(${widget.tutor.nim})',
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
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Meeting Mode Selector
                        const Text(
                          'Mode Pertemuan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              _ModeOptionPill(
                                label: 'Tatap Muka di Kampus',
                                icon: Icons.place_outlined,
                                active: _meetingMode == MeetingMode.offline,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(
                                    () => _meetingMode = MeetingMode.offline,
                                  );
                                },
                              ),
                              const SizedBox(width: 4),
                              _ModeOptionPill(
                                label: 'Online Meet',
                                icon: Icons.videocam_outlined,
                                active: _meetingMode == MeetingMode.online,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(
                                    () => _meetingMode = MeetingMode.online,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        if (_meetingMode == MeetingMode.offline) ...[
                          CampusMeetingSpotPicker(
                            selectedSpot: _selectedSpot,
                            onSpotSelected: (spot) {
                              setState(() => _selectedSpot = spot);
                            },
                            locationNotesController: _locationNotesController,
                          ),
                          const SizedBox(height: 20),
                        ],

                        // Date & Time Picker
                        const Text(
                          'Jadwal Pertemuan (60 Menit)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: _pickDate,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  constraints:
                                      const BoxConstraints(minHeight: 48),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today_outlined,
                                        size: 16,
                                        color: AppColors.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          formattedDate,
                                          style: AppTypography.mono(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: InkWell(
                                onTap: _pickTime,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  constraints:
                                      const BoxConstraints(minHeight: 48),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.access_time_rounded,
                                        size: 16,
                                        color: AppColors.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          formattedTime,
                                          style: AppTypography.mono(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        LearningObjectivesInput(
                          objectives: _objectives,
                          tutorTemplates:
                              widget.selectedSkill.objectiveTemplates,
                          onChanged: (updated) {
                            setState(() => _objectives = updated);
                          },
                        ),

                        const SizedBox(height: 24),

                        // Token Safety Summary Card (WCAG AA contrast)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color:
                                  AppColors.escrowPurple.withValues(alpha: 0.25),
                            ),
                            boxShadow: AppColors.clayShadow,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.verified_user_outlined,
                                    size: 18,
                                    color: AppColors.escrowPurpleDark,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Jaminan Keamanan Token',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.escrowPurpleDark,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Saldo Dompet Anda',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    '3 Token',
                                    style: AppTypography.mono(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Token Ditahan Sementara',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.dangerDark,
                                    ),
                                  ),
                                  Text(
                                    '-1 Token',
                                    style: AppTypography.mono(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.dangerDark,
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 20, color: AppColors.border),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Sisa Saldo Tersedia',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '2 Token',
                                    style: AppTypography.mono(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.dinusGreenDark,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                widget.selectedSkill.isMultiSession
                                    ? 'Tepat 1 Token ditahan untuk Pertemuan 1. Token untuk pertemuan berikutnya tetap aman di dompet Anda hingga sesi 1 selesai.'
                                    : 'Token hanya cair ke Tutor setelah kehadiran divalidasi di kampus dan ulasan selesai. Jika ditolak, token kembali 100%.',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                  height: 1.4,
                                ),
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
          ],
        ),

        // 3. Sticky Bottom CTA Bar
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
            boxShadow: [
              BoxShadow(
                color: Color(0x0D0F172A),
                offset: Offset(0, -4),
                blurRadius: 12,
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: BlocBuilder<BookingCubit, BookingState>(
                    builder: (context, state) {
                      final loading = state is BookingSubmitting;

                      return ElevatedButton(
                        onPressed: loading ? null : _submit,
                        child: loading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.lock_outline_rounded, size: 18),
                                  const SizedBox(width: 8),
                                  Text(
                                    widget.selectedSkill.isMultiSession
                                        ? 'Pesan Sesi 1 (1 Token)'
                                        : 'Konfirmasi & Pesan Sesi (1 Token)',
                                  ),
                                ],
                              ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeOptionPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _ModeOptionPill({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: AppTypography.motionCurve,
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            decoration: BoxDecoration(
              color: active ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: active ? Colors.white : AppColors.textSecondary,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                      color: active ? Colors.white : AppColors.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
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
