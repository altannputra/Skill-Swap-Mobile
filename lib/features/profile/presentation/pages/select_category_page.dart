import 'package:flutter/material.dart';
import 'package:skill_swap/features/explore/domain/entities/tutor_skill.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/udinus_logo_badge.dart';

class SelectCategoryPage extends StatelessWidget {
  final SkillCategory selectedCategory;

  const SelectCategoryPage({
    super.key,
    required this.selectedCategory,
  });

  static Future<SkillCategory?> navigate(
    BuildContext context, {
    required SkillCategory current,
  }) {
    return Navigator.of(context).push<SkillCategory>(
      MaterialPageRoute(
        builder: (_) => SelectCategoryPage(selectedCategory: current),
      ),
    );
  }

  String _getCategoryDescription(SkillCategory category) {
    switch (category) {
      case SkillCategory.teknologi:
        return 'Pemrograman, Mobile App, Web Development, Algoritma, dan Basis Data';
      case SkillCategory.desain:
        return 'UI/UX Design, Figma, Visual Identity, Desain Grafis, dan Prototyping';
      case SkillCategory.bisnis:
        return 'Manajemen Proyek, Digital Marketing, Akuntansi, dan Business Plan';
      case SkillCategory.bahasa:
        return 'Bahasa Inggris, Persiapan TOEFL, Public Speaking, dan Penulisan Akademik';
      case SkillCategory.sains:
        return 'Kalkulus, Statistika, Matematika Diskrit, dan Sains Data';
      case SkillCategory.jaringan:
        return 'Jaringan Komputer, Cisco, Cloud Computing, Linux, dan Keamanan Sistem';
      case SkillCategory.semua:
        return 'Seluruh kategori bidang studi';
    }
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
    final categories = SkillCategory.values
        .where((c) => c != SkillCategory.semua)
        .toList();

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
                                  'Pilih Kategori Keahlian',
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
                          'Pilih bidang yang paling sesuai dengan materi yang ingin kamu ajarkan kepada teman kampus',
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

          // Categories List
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    final isSelected = cat == selectedCategory;
                    final accent = _readableAccent(cat);

                    return Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? accent.withValues(alpha: 0.05)
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? accent : AppColors.border,
                          width: isSelected ? 1.8 : 1,
                        ),
                        boxShadow: AppColors.clayShadow,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(cat),
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(cat.icon, size: 22, color: accent),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              cat.label,
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: isSelected
                                                    ? accent
                                                    : AppColors.textPrimary,
                                              ),
                                            ),
                                          ),
                                          if (isSelected)
                                            Container(
                                              width: 24,
                                              height: 24,
                                              decoration: BoxDecoration(
                                                color: accent,
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(
                                                Icons.check_rounded,
                                                size: 14,
                                                color: Colors.white,
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _getCategoryDescription(cat),
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AppColors.textSecondary,
                                          height: 1.45,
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
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
