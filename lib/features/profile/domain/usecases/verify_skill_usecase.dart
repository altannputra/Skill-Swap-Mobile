import '../entities/user_profile.dart';
import '../repositories/profile_repository.dart';

class VerifySkillUseCase {
  final ProfileRepository repository;
  VerifySkillUseCase(this.repository);

  Future<UserProfile> call(String skillId) {
    return repository.verifySkill(skillId);
  }
}
