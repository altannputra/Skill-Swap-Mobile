import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/active_session.dart';

/// Interactive Bottom Sheet for "Minta Diajari" Quick Action.
/// Allows students to post a new 1-Token learning request directly from Home.
class RequestSkillSheet extends StatefulWidget {
  final void Function({
    required String title,
    required String category,
    required String preferredTime,
  }) onSubmit;

  const RequestSkillSheet({super.key, required this.onSubmit});

  static void show(
    BuildContext context, {
    required void Function({
      required String title,
      required String category,
      required String preferredTime,
    }) onSubmit,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RequestSkillSheet(onSubmit: onSubmit),
    );
  }

  @override
  State<RequestSkillSheet> createState() => _RequestSkillSheetState();
}

class _RequestSkillSheetState extends State<RequestSkillSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _timeController = TextEditingController(
    text: 'Rabu, 15:00 WIB (Perpus Ged. H Lt.2)',
  );
  String _selectedCategory = 'Mobile Programming';

  static const _categories = [
    'Mobile Programming',
    'Backend & DevOps',
    'UI/UX & Desain',
    'Bahasa Asing',
    'Sains & Matematika',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    HapticFeedback.lightImpact();
    widget.onSubmit(
      title: _titleController.text,
      category: _selectedCategory,
      preferredTime: _timeController.text,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return _BottomSheetShell(
      bottomPadding: MediaQuery.of(context).viewInsets.bottom + 24,
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Posting Kebutuhan Belajar',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Imbalan standar: 1 Token untuk 1 jam sesi belajar',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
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
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Topik atau Masalah Belajar',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  hintText: 'Contoh: Debugging State BLoC & Clean Architecture',
                ),
                validator: (val) => val == null || val.trim().length < 6
                    ? 'Jelaskan topik belajar minimal 6 karakter'
                    : null,
              ),
              const SizedBox(height: 16),
              const Text(
                'Kategori Keahlian',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                isExpanded: true,
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCategory = val);
                },
              ),
              const SizedBox(height: 16),
              const Text(
                'Preferensi Waktu & Titik Temu Kampus',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _timeController,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  hintText: 'Contoh: Kamis 14:00 WIB di Gedung H Lt.1',
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'Waktu dan lokasi wajib diisi'
                    : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.post_add_rounded, size: 18),
                label: const Text('Terbitkan Permintaan (1 Token)'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Campus Activity Notification Sheet triggered by HomeHeader bell icon.
class HomeNotificationsSheet extends StatelessWidget {
  const HomeNotificationsSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const HomeNotificationsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    const items = [
      (
        icon: Icons.lock_outline_rounded,
        color: AppColors.escrowPurpleDark,
        title: '1 Token Ditahan untuk Sesi Aktif',
        subtitle: 'Sesi Clean Architecture & State BLoC bersama Budi Santoso',
        time: '15 mnt lagi',
      ),
      (
        icon: Icons.verified_user_outlined,
        color: AppColors.dinusGreenDark,
        title: 'Verifikasi Email Kampus Aktif',
        subtitle: 'Akun @mhs.dinus.ac.id aktif & 3 Starter Token tersedia',
        time: 'Hari ini',
      ),
      (
        icon: Icons.handshake_outlined,
        color: AppColors.primary,
        title: 'Permintaan Belajar Baru di FIK',
        subtitle: 'Sarah Amalia membutuhkan bantuan Debug Laravel Sanctum',
        time: '1 jam lalu',
      ),
    ];

    return _BottomSheetShell(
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Notifikasi Kampus',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup',
                  constraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 44,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final item in items) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Icon(item.icon, size: 18, color: item.color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                item.time,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.subtitle,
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
            ],
          ],
        ),
      ),
    );
  }
}

/// Clean Upcoming Schedule Modal triggered by "Jadwal Sesi" Quick Action.
class ScheduleOverviewSheet extends StatelessWidget {
  final ActiveSession? activeSession;
  final VoidCallback onOpenPresensiTab;

  const ScheduleOverviewSheet({
    super.key,
    required this.activeSession,
    required this.onOpenPresensiTab,
  });

  static void show(
    BuildContext context, {
    required ActiveSession? activeSession,
    required VoidCallback onOpenPresensiTab,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ScheduleOverviewSheet(
        activeSession: activeSession,
        onOpenPresensiTab: onOpenPresensiTab,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _BottomSheetShell(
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Jadwal Sesi Barter',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup',
                  constraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 44,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded, size: 20),
                ),
              ],
            ),
          const SizedBox(height: 12),
          if (activeSession == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Belum ada sesi belajar terjadwal saat ini',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.event_available_rounded,
                        size: 18,
                        color: AppColors.escrowPurpleDark,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          activeSession!.skillTitle,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Partner: ${activeSession!.partnerName} (${activeSession!.partnerRole})',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Lokasi: ${activeSession!.locationDetails}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Durasi: ${activeSession!.durationMinutes} Menit (1 Token)',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                onOpenPresensiTab();
              },
              icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
              label: const Text('Buka Tab Sesi & Presensi'),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomSheetShell extends StatelessWidget {
  final Widget child;
  final double bottomPadding;

  const _BottomSheetShell({
    required this.child,
    this.bottomPadding = 24,
  });

  @override
  Widget build(BuildContext context) {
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
            padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPadding),
            child: child,
          ),
        ),
      ),
    );
  }
}
