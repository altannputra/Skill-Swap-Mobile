import 'package:skill_swap/features/explore/domain/entities/tutor_skill.dart';
import '../entities/user_profile.dart';

abstract class ProfileRepository {
  Future<UserProfile> getProfile();
  Future<UserProfile> addTutorSkill(TutorSkill skill);
  Future<UserProfile> verifySkill(String skillId);
  Future<UserProfile> updateBio(String newBio);
}
