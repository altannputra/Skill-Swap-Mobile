import '../entities/user_profile.dart';
import '../repositories/profile_repository.dart';

class UpdateBioUseCase {
  final ProfileRepository repository;
  UpdateBioUseCase(this.repository);

  Future<UserProfile> call(String newBio) {
    return repository.updateBio(newBio);
  }
}
