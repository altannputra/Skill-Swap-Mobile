import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skill_swap/features/explore/domain/entities/tutor_skill.dart';
import '../../domain/usecases/add_tutor_skill_usecase.dart';
import '../../domain/usecases/get_profile_usecase.dart';
import '../../domain/usecases/update_bio_usecase.dart';
import '../../domain/usecases/verify_skill_usecase.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final GetProfileUseCase getProfile;
  final AddTutorSkillUseCase addTutorSkill;
  final VerifySkillUseCase verifySkill;
  final UpdateBioUseCase? updateBio;

  ProfileCubit({
    required this.getProfile,
    required this.addTutorSkill,
    required this.verifySkill,
    this.updateBio,
  }) : super(ProfileInitial());

  Future<void> loadProfile() async {
    emit(ProfileLoading());
    try {
      final profile = await getProfile();
      emit(ProfileLoaded(profile: profile));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> addNewSkill(TutorSkill skill) async {
    if (state is! ProfileLoaded) return;
    final current = state as ProfileLoaded;
    emit(current.copyWith(isSubmittingSkill: true));

    try {
      final updated = await addTutorSkill(skill);
      emit(current.copyWith(
        profile: updated,
        isSubmittingSkill: false,
        successMessage:
            'Keahlian baru berhasil diajukan dan sedang menunggu tinjauan kampus.',
      ));
    } catch (e) {
      emit(current.copyWith(
        isSubmittingSkill: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  Future<void> simulateAdminApprove(String skillId) async {
    if (state is! ProfileLoaded) return;
    final current = state as ProfileLoaded;

    try {
      final updated = await verifySkill(skillId);
      emit(current.copyWith(
        profile: updated,
        successMessage:
            'Keahlian berhasil disetujui dan kini aktif di katalog Eksplor.',
      ));
    } catch (e) {
      emit(current.copyWith(
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  Future<void> updateUserBio(String newBio) async {
    if (state is! ProfileLoaded || updateBio == null) return;
    final current = state as ProfileLoaded;
    final trimmed = newBio.trim();
    if (trimmed.isEmpty) return;

    try {
      final updated = await updateBio!(trimmed);
      emit(current.copyWith(
        profile: updated,
        successMessage: 'Bio mahasiswa berhasil diperbarui.',
      ));
    } catch (e) {
      emit(current.copyWith(
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }
}
