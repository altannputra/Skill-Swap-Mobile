import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/udinus_logo_badge.dart';
import '../../data/repositories/mock_explore_repository_impl.dart';
import '../../domain/entities/tutor_profile.dart';
import '../../domain/entities/tutor_skill.dart';
import '../../domain/usecases/get_tutors_usecase.dart';
import '../cubit/explore_cubit.dart';
import '../cubit/explore_state.dart';
import '../widgets/category_filter_chips.dart';
import '../widgets/tutor_card.dart';
import 'tutor_detail_page.dart';

class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = MockExploreRepositoryImpl();

    return BlocProvider(
      create: (_) => ExploreCubit(
        getTutors: GetTutorsUseCase(repo),
      )..loadTutors(),
      child: const _ExploreView(),
    );
  }
}

class _ExploreView extends StatefulWidget {
  const _ExploreView();

  @override
  State<_ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<_ExploreView> {
  final _searchController = TextEditingController();
  ExploreSortOption _sortOption = ExploreSortOption.recommended;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TutorProfile> _sortTutors(List<TutorProfile> tutors) {
    final list = List<TutorProfile>.from(tutors);
    switch (_sortOption) {
      case ExploreSortOption.recommended:
        return list;
      case ExploreSortOption.highestRating:
        list.sort((a, b) => b.rating.compareTo(a.rating));
        return list;
      case ExploreSortOption.mostSessions:
        list.sort((a, b) => b.totalSessions.compareTo(a.totalSessions));
        return list;
    }
  }

  void _resetAllFilters(BuildContext context) {
    HapticFeedback.selectionClick();
    _searchController.clear();
    setState(() => _sortOption = ExploreSortOption.recommended);
    context.read<ExploreCubit>().loadTutors(
          category: SkillCategory.semua,
          query: '',
        );
    final prof = context.read<ExploreCubit>().state;
    if (prof is ExploreLoaded && prof.selectedProficiency != null) {
      context.read<ExploreCubit>().selectProficiency(prof.selectedProficiency);
    }
  }

  Widget _animateCard(Widget child, int index, bool reduceMotion) {
    if (reduceMotion || index >= 6) return child;
    final delay = Duration(milliseconds: index * 45);
    return child
        .animate()
        .fadeIn(
          delay: delay,
          duration: const Duration(milliseconds: 300),
          curve: AppTypography.motionCurve,
        )
        .slideY(
          begin: 0.025,
          end: 0,
          delay: delay,
          duration: const Duration(milliseconds: 300),
          curve: AppTypography.motionCurve,
        );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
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
                constraints: const BoxConstraints(maxWidth: 960),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, topPadding + 16, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const UdinusLogoBadge(size: 44),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Eksplorasi Keahlian',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textOnNavy,
                                    height: 1.15,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Universitas Dian Nuswantoro',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textOnNavySecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Reactive Search Bar
                      ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _searchController,
                        builder: (context, value, _) {
                          return TextField(
                            controller: _searchController,
                            textInputAction: TextInputAction.search,
                            onChanged: (val) {
                              context.read<ExploreCubit>().search(val);
                            },
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Cari materi, keahlian, atau nama tutor',
                              fillColor: Colors.white,
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: AppColors.textSecondary,
                                size: 20,
                              ),
                              suffixIcon: value.text.isNotEmpty
                                  ? IconButton(
                                      tooltip: 'Hapus pencarian',
                                      constraints: const BoxConstraints(
                                        minWidth: 44,
                                        minHeight: 44,
                                      ),
                                      icon: const Icon(
                                        Icons.clear_rounded,
                                        size: 18,
                                        color: AppColors.textSecondary,
                                      ),
                                      onPressed: () {
                                        _searchController.clear();
                                        context
                                            .read<ExploreCubit>()
                                            .clearSearch();
                                      },
                                    )
                                  : null,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 2. Category, Proficiency, and Sort Controls
          BlocBuilder<ExploreCubit, ExploreState>(
            builder: (context, state) {
              final selectedCat = state is ExploreLoaded
                  ? state.selectedCategory
                  : SkillCategory.semua;
              final selectedProf =
                  state is ExploreLoaded ? state.selectedProficiency : null;

              return CategoryFilterChips(
                selectedCategory: selectedCat,
                selectedProficiency: selectedProf,
                sortOption: _sortOption,
                onCategorySelected: (cat) {
                  context.read<ExploreCubit>().selectCategory(cat);
                },
                onProficiencySelected: (prof) {
                  context.read<ExploreCubit>().selectProficiency(prof);
                },
                onSortChanged: (opt) {
                  setState(() => _sortOption = opt);
                },
              );
            },
          ),

          const SizedBox(height: 12),

          // 3. Responsive Tutor List / 2-Column Grid
          Expanded(
            child: BlocBuilder<ExploreCubit, ExploreState>(
              builder: (context, state) {
                if (state is ExploreLoading) {
                  return const _ExploreLoadingSkeleton();
                }

                if (state is ExploreError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            size: 40,
                            color: AppColors.dangerDark,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Gagal memuat katalog: ${state.message}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () =>
                                context.read<ExploreCubit>().loadTutors(),
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (state is ExploreLoaded) {
                  final sortedTutors = _sortTutors(state.tutors);

                  if (sortedTutors.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: const Icon(
                                Icons.person_search_outlined,
                                size: 28,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Tutor Tidak Ditemukan',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Coba kata kunci lain seperti Flutter, UI/UX, atau atur ulang filter kategori',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                                height: 1.45,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              onPressed: () => _resetAllFilters(context),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(140, 44),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: const Text('Reset Pencarian'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final hasActiveFilter =
                      state.selectedCategory != SkillCategory.semua ||
                          state.selectedProficiency != null ||
                          state.searchQuery.isNotEmpty;

                  return RefreshIndicator(
                    onRefresh: () => context.read<ExploreCubit>().loadTutors(),
                    color: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 960),
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Menampilkan ${sortedTutors.length} tutor terverifikasi',
                                      style: AppTypography.mono(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textSecondary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (hasActiveFilter)
                                    TextButton(
                                      onPressed: () =>
                                          _resetAllFilters(context),
                                      style: TextButton.styleFrom(
                                        minimumSize: const Size(48, 44),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                        ),
                                      ),
                                      child: const Text(
                                        'Reset Filter',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primaryDark,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  final isWide = constraints.maxWidth >= 780;
                                  if (!isWide) {
                                    return ListView.separated(
                                      padding: const EdgeInsets.fromLTRB(
                                        20,
                                        4,
                                        20,
                                        28,
                                      ),
                                      itemCount: sortedTutors.length,
                                      separatorBuilder: (_, _) =>
                                          const SizedBox(height: 16),
                                      itemBuilder: (context, index) =>
                                          _animateCard(
                                        _buildTutorCard(
                                          context,
                                          sortedTutors[index],
                                        ),
                                        index,
                                        reduceMotion,
                                      ),
                                    );
                                  }

                                  final rowCount =
                                      (sortedTutors.length / 2).ceil();
                                  return ListView.separated(
                                    padding: const EdgeInsets.fromLTRB(
                                      20,
                                      4,
                                      20,
                                      28,
                                    ),
                                    itemCount: rowCount,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 16),
                                    itemBuilder: (context, rowIdx) {
                                      final left = rowIdx * 2;
                                      final right = left + 1;
                                      return Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: _animateCard(
                                              _buildTutorCard(
                                                context,
                                                sortedTutors[left],
                                              ),
                                              left,
                                              reduceMotion,
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: right < sortedTutors.length
                                                ? _animateCard(
                                                    _buildTutorCard(
                                                      context,
                                                      sortedTutors[right],
                                                    ),
                                                    right,
                                                    reduceMotion,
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
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTutorCard(BuildContext context, TutorProfile tutor) {
    return TutorCard(
      tutor: tutor,
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => TutorDetailPage(tutor: tutor),
          ),
        );
      },
    );
  }
}

class _ExploreLoadingSkeleton extends StatelessWidget {
  const _ExploreLoadingSkeleton();

  static const _placeholder = TutorProfile(
    id: 'sk_t1',
    name: 'Memuat Nama Tutor',
    nim: 'A11.2022.00000',
    faculty: 'Ilmu Komputer',
    major: 'Teknik Informatika',
    campus: 'UDINUS Semarang',
    bio: 'Memuat ringkasan pengalaman belajar mengajar mahasiswa UDINUS.',
    rating: 4.9,
    reviewCount: 12,
    totalSessions: 18,
    trustScore: 100,
    isVerified: true,
    skills: [
      TutorSkill(
        id: 'sk_s1',
        title: 'Memuat Topik Keahlian Mahasiswa',
        category: SkillCategory.teknologi,
        proficiency: SkillProficiency.advanced,
        description: 'Deskripsi materi belajar',
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      effect: AppTheme.skeletonEffect,
      containersColor: AppColors.surface,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            physics: const NeverScrollableScrollPhysics(),
            children: [
              TutorCard(tutor: _placeholder, onTap: () {}),
              const SizedBox(height: 16),
              TutorCard(tutor: _placeholder, onTap: () {}),
            ],
          ),
        ),
      ),
    );
  }
}
