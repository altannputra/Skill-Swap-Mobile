import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:skill_swap/features/explore/domain/entities/tutor_skill.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../pages/add_skill_page.dart';

enum _SkillStatusFilter { all, approved, pending }

class MyTeachingSkillsSection extends StatefulWidget {
  final List<TutorSkill> skills;
  final ValueChanged<TutorSkill> onAddSkill;
  final ValueChanged<String>? onVerifySkill;

  const MyTeachingSkillsSection({
    super.key,
    required this.skills,
    required this.onAddSkill,
    this.onVerifySkill,
  });

  @override
  State<MyTeachingSkillsSection> createState() =>
      _MyTeachingSkillsSectionState();
}

class _MyTeachingSkillsSectionState extends State<MyTeachingSkillsSection> {
  _SkillStatusFilter _filter = _SkillStatusFilter.all;

  @override
  Widget build(BuildContext context) {
    final approvedCount = widget.skills.where((s) => s.isApproved).length;
    final pendingCount = widget.skills.where((s) => s.isPending).length;

    final filteredSkills = widget.skills.where((s) {
      switch (_filter) {
        case _SkillStatusFilter.all:
          return true;
        case _SkillStatusFilter.approved:
          return s.isApproved;
        case _SkillStatusFilter.pending:
          return s.isPending;
      }
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header + 44dp Add Skill Action
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Keahlian yang Saya Ajarkan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (widget.skills.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      '$approvedCount Aktif • $pendingCount Menunggu tinjauan',
                      style: AppTypography.mono(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Material(
              color: AppColors.primaryFill,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: () => AddSkillPage.navigate(
                  context,
                  onSkillAdded: widget.onAddSkill,
                ),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.add_rounded,
                        size: 18,
                        color: AppColors.primaryDark,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Tambah',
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
          ],
        ),

        if (widget.skills.isNotEmpty) ...[
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _StatusFilterPill(
                  label: 'Semua (${widget.skills.length})',
                  selected: _filter == _SkillStatusFilter.all,
                  onTap: () => setState(() => _filter = _SkillStatusFilter.all),
                ),
                const SizedBox(width: 8),
                _StatusFilterPill(
                  label: 'Aktif ($approvedCount)',
                  selected: _filter == _SkillStatusFilter.approved,
                  onTap: () =>
                      setState(() => _filter = _SkillStatusFilter.approved),
                ),
                const SizedBox(width: 8),
                _StatusFilterPill(
                  label: 'Menunggu ($pendingCount)',
                  selected: _filter == _SkillStatusFilter.pending,
                  onTap: () =>
                      setState(() => _filter = _SkillStatusFilter.pending),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 12),

        if (widget.skills.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
              boxShadow: AppColors.clayShadow,
            ),
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primaryFill,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.auto_stories_rounded,
                    color: AppColors.primaryDark,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Belum ada keahlian terdaftar',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Daftarkan keahlian yang kamu kuasai untuk mulai mengajar dan mengumpulkan token',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else if (filteredSkills.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                const Text(
                  'Tidak ada keahlian pada status ini',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () =>
                      setState(() => _filter = _SkillStatusFilter.all),
                  child: const Text('Lihat Semua'),
                ),
              ],
            ),
          )
        else
          ...filteredSkills.map(
            (skill) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _TeachingSkillCard(
                skill: skill,
                onVerifySkill: widget.onVerifySkill,
              ),
            ),
          ),
      ],
    );
  }
}

class _StatusFilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _StatusFilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: AppTypography.mono(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _TeachingSkillCard extends StatelessWidget {
  final TutorSkill skill;
  final ValueChanged<String>? onVerifySkill;

  const _TeachingSkillCard({
    required this.skill,
    this.onVerifySkill,
  });

  void _showSkillDetailSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: SafeArea(
          top: false,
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
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _TagBadge(
                      label: skill.category.label,
                      textColor: AppColors.primaryDark,
                      bgColor: AppColors.primaryFill,
                    ),
                    _TagBadge(
                      label: skill.formatShortLabel,
                      textColor: skill.isMultiSession
                          ? AppColors.tokenGoldDark
                          : AppColors.textSecondary,
                      bgColor: skill.isMultiSession
                          ? AppColors.tokenGoldBg
                          : AppColors.surfaceVariant,
                    ),
                    _TagBadge(
                      label: skill.proficiency.label,
                      textColor: AppColors.textSecondary,
                      bgColor: AppColors.surfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  skill.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  skill.description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                if (skill.syllabusOverview.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Rencana Materi Sesi',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...skill.syllabusOverview.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.menu_book_rounded,
                              size: 16,
                              color: AppColors.primaryDark,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textPrimary,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (skill.objectiveTemplates.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Target Capaian Belajar',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...skill.objectiveTemplates.map(
                    (obj) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.check_circle_outline_rounded,
                              size: 16,
                              color: AppColors.dinusGreenDark,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              obj,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textPrimary,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Tutup'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _copyLink(BuildContext context, String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    HapticFeedback.selectionClick();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(
                Icons.link_rounded,
                size: 18,
                color: AppColors.primaryDark,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Tautan portofolio disalin ke papan klip',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.border),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final statusTextColor = skill.isApproved
        ? AppColors.dinusGreenDark
        : skill.isPending
            ? AppColors.tokenGoldDark
            : AppColors.dangerDark;
    final statusBgColor = skill.isApproved
        ? AppColors.dinusGreenBg
        : skill.isPending
            ? AppColors.tokenGoldBg
            : AppColors.danger.withValues(alpha: 0.1);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.clayShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _showSkillDetailSheet(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Badges Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _TagBadge(
                            label: skill.category.label,
                            textColor: AppColors.primaryDark,
                            bgColor: AppColors.primaryFill,
                          ),
                          _TagBadge(
                            label: skill.formatShortLabel,
                            textColor: skill.isMultiSession
                                ? AppColors.tokenGoldDark
                                : AppColors.textSecondary,
                            bgColor: skill.isMultiSession
                                ? AppColors.tokenGoldBg
                                : AppColors.surfaceVariant,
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
                        color: statusBgColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            skill.isApproved
                                ? Icons.verified_rounded
                                : skill.isPending
                                    ? Icons.hourglass_top_rounded
                                    : Icons.error_outline_rounded,
                            size: 14,
                            color: statusTextColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            skill.verificationStatus.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: statusTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                Text(
                  skill.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  skill.description,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),

                // Qualification Proofs
                if (skill.allProofs.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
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
                          children: [
                            const Icon(
                              Icons.verified_user_rounded,
                              size: 16,
                              color: AppColors.dinusGreenDark,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Bukti Kualifikasi (${skill.allProofs.length})',
                              style: AppTypography.mono(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...skill.allProofs.map(
                          (p) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    size: 14,
                                    color: AppColors.dinusGreenDark,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p.title,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      if (p.url.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        InkWell(
                                          onTap: () =>
                                              _copyLink(context, p.url),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: Container(
                                            constraints: const BoxConstraints(
                                              minHeight: 36,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 4,
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons.link_rounded,
                                                  size: 14,
                                                  color: AppColors.primaryDark,
                                                ),
                                                const SizedBox(width: 4),
                                                Expanded(
                                                  child: Text(
                                                    p.url,
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      color:
                                                          AppColors.primaryDark,
                                                      decoration: TextDecoration
                                                          .underline,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Pending Verification Notice + Demo Action
                if (skill.isPending) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.tokenGoldBg.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.tokenGold.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 16,
                              color: AppColors.tokenGoldDark,
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Menunggu persetujuan tim kampus',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.tokenGoldDark,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Keahlian akan muncul di halaman Eksplor setelah bukti prestasimu selesai ditinjau',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                        if (onVerifySkill != null) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 44,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                HapticFeedback.mediumImpact();
                                onVerifySkill!(skill.id);
                              },
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(0, 44),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                              ),
                              icon: const Icon(
                                Icons.check_circle_rounded,
                                size: 16,
                              ),
                              label: const Text(
                                'Setujui Sekarang (Mode Demo)',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 12),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Lihat silabus & target',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: AppColors.primaryDark,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TagBadge extends StatelessWidget {
  final String label;
  final Color textColor;
  final Color bgColor;

  const _TagBadge({
    required this.label,
    required this.textColor,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}
