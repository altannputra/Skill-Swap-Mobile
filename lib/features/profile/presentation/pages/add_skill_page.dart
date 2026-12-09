import 'package:flutter/material.dart';
import 'package:skill_swap/features/explore/domain/entities/tutor_skill.dart';
import 'package:skill_swap/features/sessions/domain/entities/session_entity.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/udinus_logo_badge.dart';
import 'select_category_page.dart';

class AddSkillPage extends StatefulWidget {
  final ValueChanged<TutorSkill> onSkillAdded;

  const AddSkillPage({super.key, required this.onSkillAdded});

  static Future<void> navigate(
    BuildContext context, {
    required ValueChanged<TutorSkill> onSkillAdded,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddSkillPage(onSkillAdded: onSkillAdded),
      ),
    );
  }

  @override
  State<AddSkillPage> createState() => _AddSkillPageState();
}

class _ProofItemData {
  final TextEditingController titleController;
  final TextEditingController urlController;

  _ProofItemData({String title = '', String url = ''})
      : titleController = TextEditingController(text: title),
        urlController = TextEditingController(text: url);

  void dispose() {
    titleController.dispose();
    urlController.dispose();
  }
}

class _AddSkillPageState extends State<AddSkillPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  SkillCategory _selectedCategory = SkillCategory.teknologi;
  SkillProficiency _selectedProficiency = SkillProficiency.intermediate;
  SessionFormat _selectedFormat = SessionFormat.quickClinic;
  int _totalSessions = 1;

  late List<_ProofItemData> _proofs;

  @override
  void initState() {
    super.initState();
    _proofs = [
      _ProofItemData(
        title: 'Juara 1 Lomba WebDev DinusFest 2025',
        url: 'https://drive.google.com/file/d/1Sertifikat-WebDev-UDINUS/view',
      ),
    ];
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    for (final p in _proofs) {
      p.dispose();
    }
    super.dispose();
  }

  void _addProofItem() {
    setState(() {
      _proofs.add(_ProofItemData());
    });
  }

  void _removeProofItem(int index) {
    if (_proofs.length <= 1) return;
    setState(() {
      final removed = _proofs.removeAt(index);
      removed.dispose();
    });
  }

  Future<void> _openCategoryPicker() async {
    final picked = await SelectCategoryPage.navigate(
      context,
      current: _selectedCategory,
    );
    if (picked != null) {
      setState(() => _selectedCategory = picked);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final collectedProofs = <SkillProof>[];
    for (int i = 0; i < _proofs.length; i++) {
      final title = _proofs[i].titleController.text.trim();
      final url = _proofs[i].urlController.text.trim();
      if (title.isNotEmpty) {
        collectedProofs.add(
          SkillProof(
            id: 'prf_${DateTime.now().millisecondsSinceEpoch}_$i',
            title: title,
            url: url,
          ),
        );
      }
    }

    final syllabus = _selectedFormat == SessionFormat.masterySeries
        ? List.generate(
            _totalSessions,
            (i) => 'Sesi ${i + 1}: Materi bertahap & praktik mandiri (60 menit)',
          )
        : ['Sesi 1: Pemecahan masalah spesifik & review proyek (60 menit)'];

    final newSkill = TutorSkill(
      id: 'sk_me_${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      category: _selectedCategory,
      proficiency: _selectedProficiency,
      sessionFormat: _selectedFormat,
      totalSessions: _totalSessions,
      verificationStatus: SkillVerificationStatus.pending,
      syllabusOverview: syllabus,
      description: _descriptionController.text.trim(),
      proofs: collectedProofs,
      courseGrade:
          collectedProofs.isNotEmpty ? collectedProofs.first.title : null,
      portfolioUrl:
          collectedProofs.isNotEmpty ? collectedProofs.first.url : null,
      objectiveTemplates: [
        'Memahami konsep inti ${_titleController.text.trim()}',
        'Mempraktikkan studi kasus langsung bersama tutor',
      ],
    );

    widget.onSkillAdded(newSkill);
    Navigator.of(context).pop();
  }

  Color _readableAccent(SkillCategory category) {
    final raw = category.accentColor ?? AppColors.primaryDark;
    if (category == SkillCategory.bisnis) return AppColors.tokenGoldDark;
    if (raw == AppColors.dinusGreen) return AppColors.dinusGreenDark;
    if (raw == AppColors.escrowPurple) return AppColors.escrowPurpleDark;
    if (raw == AppColors.primary) return AppColors.primaryDark;
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final accent = _readableAccent(_selectedCategory);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Dinus Navy Header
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
                  padding: EdgeInsets.fromLTRB(12, topPadding + 12, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            tooltip: 'Kembali',
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              color: Colors.white,
                            ),
                          ),
                          const UdinusLogoBadge(size: 40),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Daftarkan Keahlian',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textOnNavy,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                Text(
                                  'Universitas Dian Nuswantoro',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textOnNavySecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(8, 12, 0, 0),
                        child: Text(
                          'Sertakan bukti prestasi, nilai mata kuliah, atau portofolio agar keahlianmu dapat ditinjau sebelum tampil di Eksplor',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textOnNavySecondary,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Judul Materi
                          const _FieldLabel('Nama Keahlian / Materi'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _titleController,
                            decoration: const InputDecoration(
                              hintText: 'Contoh: Dasar Git & GitHub Workflow',
                              prefixIcon: Icon(Icons.school_rounded, size: 20),
                              fillColor: AppColors.surface,
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Nama keahlian wajib diisi';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // 2. Kategori Keahlian
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _FieldLabel('Kategori Keahlian'),
                              Text(
                                'Pilih Kategori',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.border,
                              ),
                              boxShadow: AppColors.clayShadow,
                            ),
                            child: Material(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                              child: InkWell(
                                onTap: _openCategoryPicker,
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minHeight: 60,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: accent.withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          _selectedCategory.icon,
                                          size: 22,
                                          color: accent,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _selectedCategory.label,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            const Text(
                                              'Ketuk untuk mengganti kategori',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceVariant,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: const Icon(
                                          Icons.chevron_right_rounded,
                                          size: 18,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // 3. Tingkat Kemahiran
                          const _FieldLabel('Tingkat Penguasaan'),
                          const SizedBox(height: 8),
                          Row(
                            children: SkillProficiency.values.map((prof) {
                              final isSelected = _selectedProficiency == prof;
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: Material(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    child: InkWell(
                                      onTap: () => setState(
                                        () => _selectedProficiency = prof,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      child: Container(
                                        constraints: const BoxConstraints(
                                          minHeight: 44,
                                        ),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: isSelected
                                                ? AppColors.primary
                                                : AppColors.border,
                                          ),
                                        ),
                                        child: Text(
                                          prof.label,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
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
                          const SizedBox(height: 20),

                          // 4. Format Sesi Belajar
                          const _FieldLabel('Format Sesi Belajar'),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: _FormatOptionCard(
                                  icon: Icons.flash_on_rounded,
                                  title: 'Klinik Cepat',
                                  subtitle: '1 Sesi (60 Menit)',
                                  selected: _selectedFormat ==
                                      SessionFormat.quickClinic,
                                  accentColor: AppColors.primaryDark,
                                  borderColor: AppColors.primary,
                                  fillColor: AppColors.primaryFill,
                                  onTap: () => setState(() {
                                    _selectedFormat = SessionFormat.quickClinic;
                                    _totalSessions = 1;
                                  }),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _FormatOptionCard(
                                  icon: Icons.auto_stories_rounded,
                                  title: 'Seri Belajar',
                                  subtitle: '$_totalSessions Sesi (60m/sesi)',
                                  selected: _selectedFormat ==
                                      SessionFormat.masterySeries,
                                  accentColor: AppColors.tokenGoldDark,
                                  borderColor: AppColors.tokenGoldDark,
                                  fillColor: AppColors.tokenGoldBg,
                                  onTap: () => setState(() {
                                    _selectedFormat =
                                        SessionFormat.masterySeries;
                                    if (_totalSessions < 2) {
                                      _totalSessions = 2;
                                    }
                                  }),
                                ),
                              ),
                            ],
                          ),
                          if (_selectedFormat ==
                              SessionFormat.masterySeries) ...[
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Text(
                                  'Jumlah Pertemuan:',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                for (final count in [2, 3]) ...[
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Text(
                                        '$count Pertemuan',
                                        style: AppTypography.mono(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: _totalSessions == count
                                              ? AppColors.primaryDark
                                              : AppColors.textSecondary,
                                        ),
                                      ),
                                      selected: _totalSessions == count,
                                      onSelected: (_) => setState(
                                        () => _totalSessions = count,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                          const SizedBox(height: 20),

                          // 5. Deskripsi Materi
                          const _FieldLabel('Deskripsi & Materi Belajar'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _descriptionController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              hintText:
                                  'Jelaskan ringkasan materi dan praktik yang akan dibahas bersama teman belajar',
                              fillColor: AppColors.surface,
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Deskripsi materi wajib diisi';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),

                          // 6. Bukti Kualifikasi & Portofolio
                          Row(
                            children: [
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _FieldLabel('Bukti Kualifikasi & Portofolio'),
                                    SizedBox(height: 4),
                                    Text(
                                      'Sertifikat, nilai mata kuliah, atau tautan portofolio',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: _addProofItem,
                                tooltip: 'Tambah Bukti Baru',
                                icon: const Icon(
                                  Icons.add_circle_outline_rounded,
                                  color: AppColors.primaryDark,
                                  size: 24,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _proofs.length,
                            itemBuilder: (context, index) {
                              final proof = _proofs[index];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: AppColors.dinusGreen
                                        .withValues(alpha: 0.35),
                                  ),
                                  boxShadow: AppColors.clayShadow,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.dinusGreenBg,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.verified_user_rounded,
                                                size: 14,
                                                color: AppColors.dinusGreenDark,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Bukti #${index + 1}',
                                                style: AppTypography.mono(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color:
                                                      AppColors.dinusGreenDark,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (_proofs.length > 1)
                                          IconButton(
                                            onPressed: () =>
                                                _removeProofItem(index),
                                            icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              size: 20,
                                              color: AppColors.dangerDark,
                                            ),
                                            tooltip: 'Hapus Bukti Ini',
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'Nama Prestasi / Nilai Mata Kuliah',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    TextFormField(
                                      controller: proof.titleController,
                                      decoration: const InputDecoration(
                                        hintText:
                                            'Contoh: Juara 1 Lomba WebDev / Nilai A Pemrograman',
                                      ),
                                      validator: (val) {
                                        if (index == 0 &&
                                            (val == null ||
                                                val.trim().isEmpty)) {
                                          return 'Minimal 1 bukti kualifikasi wajib diisi';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'Tautan Google Drive / Portofolio (Opsional)',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    TextFormField(
                                      controller: proof.urlController,
                                      decoration: const InputDecoration(
                                        hintText:
                                            'Tautan Google Drive, GitHub, atau Behance',
                                        prefixIcon: Icon(
                                          Icons.link_rounded,
                                          size: 18,
                                          color: AppColors.primaryDark,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),

                          Material(
                            color: AppColors.primaryFill,
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              onTap: _addProofItem,
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: double.infinity,
                                constraints:
                                    const BoxConstraints(minHeight: 44),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.25),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.add_rounded,
                                      size: 18,
                                      color: AppColors.primaryDark,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Tambah Bukti Lainnya',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primaryDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: _submit,
                              icon: const Icon(
                                Icons.add_task_rounded,
                                size: 18,
                              ),
                              label: const Text('Simpan & Daftarkan Keahlian'),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _FormatOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final Color accentColor;
  final Color borderColor;
  final Color fillColor;
  final VoidCallback onTap;

  const _FormatOptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.accentColor,
    required this.borderColor,
    required this.fillColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? fillColor : AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? borderColor : AppColors.border,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    icon,
                    size: 16,
                    color: selected ? accentColor : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: selected ? accentColor : AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: AppTypography.mono(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
