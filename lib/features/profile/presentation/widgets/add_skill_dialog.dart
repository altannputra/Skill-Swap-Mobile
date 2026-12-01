import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import 'package:skill_swap/features/explore/domain/entities/tutor_skill.dart';
import 'package:skill_swap/features/sessions/domain/entities/session_entity.dart';

class AddSkillDialog extends StatefulWidget {
  final ValueChanged<TutorSkill> onSkillAdded;

  const AddSkillDialog({super.key, required this.onSkillAdded});

  static Future<void> show(
    BuildContext context, {
    required ValueChanged<TutorSkill> onSkillAdded,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddSkillDialog(onSkillAdded: onSkillAdded),
    );
  }

  @override
  State<AddSkillDialog> createState() => _AddSkillDialogState();
}

class _AddSkillDialogState extends State<AddSkillDialog> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _proofController = TextEditingController(text: 'Nilai: A (KHS Semester 3)');
  final _portfolioController = TextEditingController();

  SkillCategory _selectedCategory = SkillCategory.teknologi;
  SkillProficiency _selectedProficiency = SkillProficiency.intermediate;
  SessionFormat _selectedFormat = SessionFormat.quickClinic;
  int _totalSessions = 1;

  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _proofController.dispose();
    _portfolioController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final newSkill = TutorSkill(
      id: 'sk_me_${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      category: _selectedCategory,
      proficiency: _selectedProficiency,
      sessionFormat: _selectedFormat,
      totalSessions: _totalSessions,
      verificationStatus: SkillVerificationStatus.pending,
      syllabusOverview: _selectedFormat == SessionFormat.masterySeries
          ? [
              'Sesi 1: Teori dasar & studi kasus awal (60m)',
              'Sesi 2: Praktik langsung & asistensi kode (60m)',
            ]
          : [
              'Sesi 1: Pemecahan masalah spesifik & review kode (60m)',
            ],
      description: _descriptionController.text.trim(),
      courseGrade: _proofController.text.trim().isNotEmpty
          ? _proofController.text.trim()
          : null,
      portfolioUrl: _portfolioController.text.trim().isNotEmpty
          ? _portfolioController.text.trim()
          : null,
      objectiveTemplates: [
        'Mampu memahami logika dasar ${_titleController.text.trim()}',
        'Mampu mempraktikkan implementasi kode/desain mandiri',
      ],
    );

    widget.onSkillAdded(newSkill);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Daftarkan Keahlian Mengajar',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 20),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Bagikan ilmu yang kamu kuasai kepada rekan mahasiswa UDINUS.',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 16),

              // Input Judul Materi
              const Text(
                'Nama Keahlian / Materi',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: 'Contoh: Dasar Git & GitHub Workflow',
                  hintStyle: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                  ),
                  prefixIcon: const Icon(Icons.school_rounded, size: 18),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Nama keahlian wajib diisi';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 14),

              // Dropdown Kategori
              const Text(
                'Kategori Taksonomi',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<SkillCategory>(
                    value: _selectedCategory,
                    isExpanded: true,
                    items: SkillCategory.values
                        .where((c) => c != SkillCategory.semua)
                        .map((cat) {
                      return DropdownMenuItem(
                        value: cat,
                        child: Row(
                          children: [
                            Icon(cat.icon, size: 16, color: cat.accentColor),
                            const SizedBox(width: 8),
                            Text(cat.label, style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (cat) {
                      if (cat != null) setState(() => _selectedCategory = cat);
                    },
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Pilihan Tingkat Kemahiran
              const Text(
                'Tingkat Kemahiran',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: SkillProficiency.values.map((prof) {
                  final isSelected = _selectedProficiency == prof;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: InkWell(
                        onTap: () => setState(() => _selectedProficiency = prof),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              prof.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 14),

              // Pilihan Format Sesi (Klinik Cepat vs Seri Belajar)
              const Text(
                'Format Pembelajaran',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _selectedFormat = SessionFormat.quickClinic;
                          _totalSessions = 1;
                        });
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _selectedFormat == SessionFormat.quickClinic
                              ? AppColors.primaryFill
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _selectedFormat == SessionFormat.quickClinic
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Klinik Cepat',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: _selectedFormat == SessionFormat.quickClinic
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                              ),
                            ),
                            const Text(
                              '1 Pertemuan (60m)',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _selectedFormat = SessionFormat.masterySeries;
                          _totalSessions = 2;
                        });
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _selectedFormat == SessionFormat.masterySeries
                              ? AppColors.tokenGold.withValues(alpha: 0.12)
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _selectedFormat == SessionFormat.masterySeries
                                ? AppColors.tokenGold
                                : AppColors.border,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Seri Belajar',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: _selectedFormat == SessionFormat.masterySeries
                                    ? const Color(0xFFB45309)
                                    : AppColors.textPrimary,
                              ),
                            ),
                            const Text(
                              '2 Pertemuan (60m/sesi)',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Deskripsi Singkat
              const Text(
                'Deskripsi & Materi yang Diajarkan',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Jelaskan ringkasan materi dan apa yang akan dipraktikkan.',
                  hintStyle: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                  ),
                  contentPadding: const EdgeInsets.all(12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Deskripsi materi wajib diisi';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 14),

              // Bukti Kualifikasi / KHS / Portofolio
              const Text(
                'Bukti Nilai Mata Kuliah / Sertifikat',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _proofController,
                decoration: InputDecoration(
                  hintText: 'Contoh: Nilai: A (Nama Mata Kuliah)',
                  hintStyle: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                  ),
                  prefixIcon: const Icon(Icons.grade_rounded, size: 18),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Tombol Submit
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_task_rounded, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Simpan & Daftarkan Keahlian',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
