import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/session_entity.dart';

/// Next Milestone Scheduling Sheet for multi-session courses (Seri Belajar).
/// Enforces 4px spacing grid, >=44dp touch targets, and JetBrains Mono dates.
class ScheduleNextSessionDialog extends StatefulWidget {
  final SessionEntity session;
  final void Function(DateTime date, String spot, String notes) onConfirm;

  const ScheduleNextSessionDialog({
    super.key,
    required this.session,
    required this.onConfirm,
  });

  static Future<void> show(
    BuildContext context, {
    required SessionEntity session,
    required void Function(DateTime date, String spot, String notes) onConfirm,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ScheduleNextSessionDialog(
        session: session,
        onConfirm: onConfirm,
      ),
    );
  }

  @override
  State<ScheduleNextSessionDialog> createState() =>
      _ScheduleNextSessionDialogState();
}

class _ScheduleNextSessionDialogState extends State<ScheduleNextSessionDialog> {
  late DateTime _selectedDate;
  late String _selectedSpot;
  late final TextEditingController _notesController;

  static const _officialCampusSpots = [
    'Perpustakaan Gedung H Lantai 2 (Area Meja Diskusi)',
    'Gedung H Lantai 1 (Co-Working Space)',
    'Kantin Gedung D (Area Gazebo)',
    'Lab Komputer Gedung D Lantai 2',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now().add(const Duration(days: 2, hours: 2));
    _selectedSpot = widget.session.meetingSpot.isNotEmpty &&
            _officialCampusSpots.contains(widget.session.meetingSpot)
        ? widget.session.meetingSpot
        : _officialCampusSpots.first;
    _notesController = TextEditingController(text: widget.session.locationNotes);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  String _formatDateTime(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final hour = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year} · $hour:$min WIB';
  }

  Future<void> _pickDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (pickedDate != null && mounted) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDate),
      );
      if (pickedTime != null) {
        setState(() {
          _selectedDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final nextNum = widget.session.currentSessionNumber + 1;
    final total = widget.session.maxSessions;

    return Material(
      type: MaterialType.transparency,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.textMuted,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primaryFill,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.25),
                          ),
                        ),
                        child: const Icon(
                          Icons.event_available_rounded,
                          color: AppColors.primaryDark,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Jadwalkan Pertemuan $nextNum dari $total',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${widget.session.skillTitle} · ${widget.session.userRole == SessionRole.learner ? widget.session.tutorName : widget.session.learnerName}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w400,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tutup',
                        constraints: const BoxConstraints(
                          minWidth: 44,
                          minHeight: 44,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Rencana Jadwal Tatap Muka (60 Menit)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 4, 8, 4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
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
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _formatDateTime(_selectedDate),
                            style: AppTypography.mono(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _pickDateTime,
                          style: TextButton.styleFrom(
                            minimumSize: const Size(64, 44),
                          ),
                          child: const Text(
                            'Ubah',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Titik Temu Resmi Kampus UDINUS',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedSpot,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    items: _officialCampusSpots.map((spot) {
                      return DropdownMenuItem<String>(
                        value: spot,
                        child: Text(
                          spot,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedSpot = val);
                    },
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      hintText: 'Catatan lokasi (contoh: Meja no. 3 dekat jendela)',
                      prefixIcon: Icon(
                        Icons.notes_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    style: const TextStyle(fontSize: 13),
                  ),

                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.tokenGoldBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.tokenGold.withValues(alpha: 0.35),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          size: 18,
                          color: AppColors.tokenGoldDark,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '1 Token baru ditahan saat pertemuan ini dijadwalkan, dan hanya cair setelah sesi selesai & divalidasi',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.tokenGoldDark,
                              fontWeight: FontWeight.w500,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      Navigator.of(context).pop();
                      widget.onConfirm(
                        _selectedDate,
                        _selectedSpot,
                        _notesController.text.trim(),
                      );
                    },
                    icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                    label: Text('Konfirmasi Jadwal Pertemuan $nextNum'),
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
