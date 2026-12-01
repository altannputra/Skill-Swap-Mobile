import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../data/repositories/mock_profile_repository_impl.dart';
import '../../domain/usecases/add_tutor_skill_usecase.dart';
import '../../domain/usecases/get_profile_usecase.dart';
import '../../domain/usecases/update_bio_usecase.dart';
import '../../domain/usecases/verify_skill_usecase.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import '../widgets/campus_spots_preference_card.dart';
import '../widgets/my_teaching_skills_section.dart';
import '../widgets/profile_header.dart';
import '../widgets/trust_score_card.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = MockProfileRepositoryImpl();

    return BlocProvider(
      create: (_) => ProfileCubit(
        getProfile: GetProfileUseCase(repo),
        addTutorSkill: AddTutorSkillUseCase(repo),
        verifySkill: VerifySkillUseCase(repo),
        updateBio: UpdateBioUseCase(repo),
      )..loadProfile(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  void _showFeedbackSnack(
    BuildContext context, {
    required String message,
    required bool isError,
  }) {
    final color = isError ? AppColors.danger : AppColors.dinusGreen;
    final icon =
        isError ? Icons.error_outline_rounded : Icons.check_circle_rounded;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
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
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.border),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  Future<void> _showEditBioSheet(
    BuildContext context,
    String currentBio,
  ) async {
    final controller = TextEditingController(text: currentBio);
    final formKey = GlobalKey<FormState>();

    final savedBio = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
          padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
          child: SafeArea(
            top: false,
            child: Form(
              key: formKey,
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
                  const Text(
                    'Ubah Bio Mahasiswa',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Ceritakan minat belajarmu agar teman kampus mudah mengenalmu.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: controller,
                    maxLines: 4,
                    maxLength: 240,
                    autofocus: true,
                    decoration: const InputDecoration(
                      hintText: 'Tulis ringkasan singkat tentang dirimu...',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length < 10) {
                        return 'Bio minimal terdiri dari 10 karakter.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text('Batal'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              Navigator.of(ctx).pop(controller.text.trim());
                            }
                          },
                          child: const Text('Simpan'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    controller.dispose();
    if (savedBio != null && context.mounted) {
      await context.read<ProfileCubit>().updateUserBio(savedBio);
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Keluar dari Akun?',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: const Text(
          'Kamu perlu memasukkan kembali NIM atau email kampus beserta kata sandi untuk masuk lagi.',
          style: TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              minimumSize: const Size(96, 44),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<AuthCubit>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return BlocConsumer<ProfileCubit, ProfileState>(
      listenWhen: (prev, curr) {
        if (curr is ProfileLoaded) {
          final prevLoaded = prev is ProfileLoaded ? prev : null;
          final hasNewError = curr.errorMessage != null &&
              curr.errorMessage != prevLoaded?.errorMessage;
          final hasNewSuccess = curr.successMessage != null &&
              curr.successMessage != prevLoaded?.successMessage;
          return hasNewError || hasNewSuccess;
        }
        return false;
      },
      listener: (context, state) {
        if (state is ProfileLoaded) {
          if (state.errorMessage != null) {
            _showFeedbackSnack(
              context,
              message: state.errorMessage!,
              isError: true,
            );
          } else if (state.successMessage != null) {
            _showFeedbackSnack(
              context,
              message: state.successMessage!,
              isError: false,
            );
          }
        }
      },
      builder: (context, state) {
        if (state is ProfileError) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                        boxShadow: AppColors.clayShadow,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: AppColors.danger.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.error_outline_rounded,
                              size: 30,
                              color: AppColors.danger,
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Gagal Memuat Profil',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            state.message,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () =>
                                  context.read<ProfileCubit>().loadProfile(),
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: const Text('Coba Lagi'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          body: Column(
            children: [
              // 1. Header Profile
              if (state is ProfileLoaded)
                ProfileHeader(profile: state.profile)
              else
                Container(
                  width: double.infinity,
                  height: topPadding + 188,
                  decoration: const BoxDecoration(
                    gradient: AppColors.dinusHeaderGradient,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                    boxShadow: AppColors.headerShadow,
                  ),
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),

              // 2. Scrollable Body
              Expanded(
                child: state is ProfileLoading || state is ProfileInitial
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                          strokeWidth: 2.5,
                        ),
                      )
                    : state is ProfileLoaded
                        ? RefreshIndicator(
                            onRefresh: () =>
                                context.read<ProfileCubit>().loadProfile(),
                            color: AppColors.primary,
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final isWide = constraints.maxWidth >= 760;

                                final bioCard = _BioCard(
                                  bio: state.profile.bio,
                                  onEdit: () => _showEditBioSheet(
                                    context,
                                    state.profile.bio,
                                  ),
                                );

                                final logoutSection = Column(
                                  children: [
                                    SizedBox(
                                      width: double.infinity,
                                      height: 48,
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            _confirmLogout(context),
                                        icon: const Icon(
                                          Icons.logout_rounded,
                                          size: 18,
                                          color: AppColors.danger,
                                        ),
                                        label: const Text(
                                          'Keluar dari Akun',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.danger,
                                          ),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor: AppColors.surface,
                                          side: BorderSide(
                                            color: AppColors.danger
                                                .withValues(alpha: 0.35),
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    const Column(
                                      children: [
                                        Text(
                                          'Terdaftar sejak September 2025 • Universitas Dian Nuswantoro',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textTertiary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        SizedBox(height: 3),
                                        Text(
                                          'SkillSwap • Versi 1.0.0',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            color: AppColors.textTertiary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                );

                                final leftColumn = Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TrustScoreCard(
                                      trustScore: state.profile.trustScore,
                                    ),
                                    const SizedBox(height: 16),
                                    bioCard,
                                    const SizedBox(height: 16),
                                    CampusSpotsPreferenceCard(
                                      spots: state.profile.favoriteMeetingSpots,
                                    ),
                                    if (isWide) ...[
                                      const SizedBox(height: 20),
                                      logoutSection,
                                    ],
                                  ],
                                );

                                final skillsColumn = MyTeachingSkillsSection(
                                  skills: state.profile.teachingSkills,
                                  onAddSkill: (skill) => context
                                      .read<ProfileCubit>()
                                      .addNewSkill(skill),
                                  onVerifySkill: (skillId) => context
                                      .read<ProfileCubit>()
                                      .simulateAdminApprove(skillId),
                                );

                                return Center(
                                  child: ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(maxWidth: 960),
                                    child: ListView(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(),
                                      padding: const EdgeInsets.fromLTRB(
                                        20,
                                        16,
                                        20,
                                        32,
                                      ),
                                      children: [
                                        if (isWide)
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Expanded(
                                                flex: 5,
                                                child: leftColumn,
                                              ),
                                              const SizedBox(width: 20),
                                              Expanded(
                                                flex: 7,
                                                child: skillsColumn,
                                              ),
                                            ],
                                          )
                                        else ...[
                                          leftColumn,
                                          const SizedBox(height: 18),
                                          skillsColumn,
                                          const SizedBox(height: 20),
                                          logoutSection,
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          )
                        : const SizedBox.shrink(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BioCard extends StatelessWidget {
  final String bio;
  final VoidCallback onEdit;

  const _BioCard({
    required this.bio,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.clayShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primaryFill,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.badge_rounded,
                  size: 17,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'Tentang Saya',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: onEdit,
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  foregroundColor: AppColors.primary,
                ),
                icon: const Icon(Icons.edit_rounded, size: 15),
                label: const Text(
                  'Ubah',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            bio,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
