import 'package:skill_swap/features/explore/domain/entities/tutor_skill.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/mock_profile_data_source.dart';

class MockProfileRepositoryImpl implements ProfileRepository {
  final MockProfileDataSource _dataSource;

  MockProfileRepositoryImpl([MockProfileDataSource? dataSource])
      : _dataSource = dataSource ?? MockProfileDataSource();

  @override
  Future<UserProfile> getProfile() {
    return _dataSource.getProfile();
  }

  @override
  Future<UserProfile> addTutorSkill(TutorSkill skill) {
    return _dataSource.addTutorSkill(skill);
  }

  @override
  Future<UserProfile> verifySkill(String skillId) {
    return _dataSource.verifySkill(skillId);
  }

  @override
  Future<UserProfile> updateBio(String newBio) {
    return _dataSource.updateBio(newBio);
  }
}
