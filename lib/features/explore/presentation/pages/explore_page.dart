import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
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

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // 1. Dinus Navy Header (aligned with Auth, Home & Presensi)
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
                  padding: EdgeInsets.fromLTRB(20, topPadding + 14, 20, 20),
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
                                  'Eksplorasi Keahlian',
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

                      const SizedBox(height: 16),

                      // Reactive Search Bar in Header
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
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText:
                                  'Cari materi, keahlian, atau nama tutor...',
                              fillColor: Colors.white,
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: AppColors.primary,
                                size: 21,
                              ),
                              suffixIcon: value.text.isNotEmpty
                                  ? IconButton(
                                      tooltip: 'Hapus pencarian',
                                      icon: const Icon(
                                        Icons.clear_rounded,
                                        size: 19,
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

          const SizedBox(height: 14),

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

          const SizedBox(height: 10),

          // 3. Responsive Tutor List / 2-Column Grid
          Expanded(
            child: BlocBuilder<ExploreCubit, ExploreState>(
              builder: (context, state) {
                if (state is ExploreLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                      strokeWidth: 2.5,
                    ),
                  );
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
                            color: AppColors.danger,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Gagal memuat katalog: ${state.message}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 14),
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
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.border),
                              ),
                              child: const Icon(
                                Icons.person_search_rounded,
                                size: 32,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Tutor Tidak Ditemukan',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Coba kata kunci lain seperti Flutter, UI/UX, atau reset filter kategori.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              onPressed: () => _resetAllFilters(context),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(140, 44),
                              ),
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: const Text('Reset Pencarian'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () => context.read<ExploreCubit>().loadTutors(),
                    color: AppColors.primary,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 960),
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Menampilkan ${sortedTutors.length} tutor terverifikasi',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  if (state.selectedCategory !=
                                          SkillCategory.semua ||
                                      state.selectedProficiency != null ||
                                      state.searchQuery.isNotEmpty)
                                    InkWell(
                                      onTap: () => _resetAllFilters(context),
                                      borderRadius: BorderRadius.circular(8),
                                      child: const Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 4,
                                        ),
                                        child: Text(
                                          'Reset Filter',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primary,
                                          ),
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
                                      separatorBuilder: (_, __) =>
                                          const SizedBox(height: 14),
                                      itemBuilder: (context, index) =>
                                          _buildTutorCard(
                                        context,
                                        sortedTutors[index],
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
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 16),
                                    itemBuilder: (context, rowIdx) {
                                      final left = rowIdx * 2;
                                      final right = left + 1;
                                      return Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: _buildTutorCard(
                                              context,
                                              sortedTutors[left],
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: right < sortedTutors.length
                                                ? _buildTutorCard(
                                                    context,
                                                    sortedTutors[right],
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
