import 'package:skill_swap/features/explore/domain/entities/tutor_skill.dart';
import '../entities/user_profile.dart';
import '../repositories/profile_repository.dart';

class AddTutorSkillUseCase {
  final ProfileRepository repository;
  AddTutorSkillUseCase(this.repository);

  Future<UserProfile> call(TutorSkill skill) {
    return repository.addTutorSkill(skill);
  }
}
