import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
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
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('Tuliskan minimal 1 target belajar.'),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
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
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.border),
        ),
        title: const Row(
          children: [
            Icon(
              Icons.check_circle_rounded,
              color: AppColors.dinusGreen,
              size: 24,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Pemesanan Berhasil',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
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
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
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
                        Icons.lock_clock_rounded,
                        size: 15,
                        color: AppColors.escrowPurple,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.selectedSkill.isMultiSession
                            ? '1 Token Ditahan untuk Sesi 1'
                            : '1 Token Aman Ditahan',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.escrowPurple,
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
                      height: 1.35,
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
              minimumSize: const Size(double.infinity, 46),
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
        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}';
    final formattedTime =
        '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')} WIB';

    return BlocListener<BookingCubit, BookingState>(
      listener: (context, state) {
        if (state is BookingSuccess) {
          _showSuccessDialog(state.session);
        }
        if (state is BookingError) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.danger,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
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
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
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
                                Colors.white.withValues(alpha: 0.14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.2),
                              ),
                            ),
                          ),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 14),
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
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textOnNavy,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Universitas Dian Nuswantoro • 1 Token = 1 Jam',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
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
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Summary Card
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                            boxShadow: AppColors.clayShadow,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryFill,
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: const Icon(
                                  Icons.school_rounded,
                                  size: 21,
                                  color: AppColors.primary,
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
                                              fontWeight: FontWeight.w800,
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
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: widget
                                                    .selectedSkill.isMultiSession
                                                ? AppColors.tokenGold
                                                    .withValues(alpha: 0.14)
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
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                              color: widget.selectedSkill
                                                      .isMultiSession
                                                  ? AppColors.tokenGoldDark
                                                  : AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Tutor: ${widget.tutor.name} (${widget.tutor.nim})',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.w500,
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
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              _ModeOptionPill(
                                label: 'Tatap Muka di Kampus',
                                icon: Icons.place_rounded,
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
                                icon: Icons.videocam_rounded,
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
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: _pickDate,
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  constraints:
                                      const BoxConstraints(minHeight: 48),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today_rounded,
                                        size: 17,
                                        color: AppColors.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          formattedDate,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                            fontFeatures: [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: InkWell(
                                onTap: _pickTime,
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  constraints:
                                      const BoxConstraints(minHeight: 48),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.access_time_rounded,
                                        size: 17,
                                        color: AppColors.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          formattedTime,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                            fontFeatures: [
                                              FontFeature.tabularFigures(),
                                            ],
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

                        const SizedBox(height: 22),

                        LearningObjectivesInput(
                          objectives: _objectives,
                          tutorTemplates:
                              widget.selectedSkill.objectiveTemplates,
                          onChanged: (updated) {
                            setState(() => _objectives = updated);
                          },
                        ),

                        const SizedBox(height: 22),

                        // Friendly Token Safety Summary Card
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color:
                                  AppColors.escrowPurple.withValues(alpha: 0.3),
                            ),
                            boxShadow: AppColors.clayShadow,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.verified_user_rounded,
                                    size: 17,
                                    color: AppColors.escrowPurple,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Jaminan Keamanan Token',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.escrowPurple,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Saldo Dompet Anda',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    '3 Token',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Token Ditahan Sementara',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.danger,
                                    ),
                                  ),
                                  Text(
                                    '-1 Token',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.danger,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 18, color: AppColors.border),
                              const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Sisa Saldo Tersedia',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '2 Token',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.dinusGreen,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                widget.selectedSkill.isMultiSession
                                    ? 'Tepat 1 Token ditahan untuk Pertemuan 1. Token untuk pertemuan berikutnya tetap aman di dompet Anda hingga sesi 1 selesai.'
                                    : 'Token hanya cair ke Tutor setelah kehadiran divalidasi di kampus dan ulasan selesai. Jika ditolak, token kembali 100%.',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                  height: 1.35,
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
                color: Color(0x14000000),
                offset: Offset(0, -4),
                blurRadius: 16,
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
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                  child: BlocBuilder<BookingCubit, BookingState>(
                    builder: (context, state) {
                      final loading = state is BookingSubmitting;

                      return ElevatedButton(
                        onPressed: loading ? null : _submit,
                        child: loading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.lock_rounded, size: 18),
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
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
            decoration: BoxDecoration(
              color: active ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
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
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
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
