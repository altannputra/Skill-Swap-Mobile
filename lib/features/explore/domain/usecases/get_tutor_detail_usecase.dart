import '../entities/tutor_profile.dart';
import '../repositories/explore_repository.dart';

class GetTutorDetailUseCase {
  final ExploreRepository _repository;
  const GetTutorDetailUseCase(this._repository);

  Future<TutorProfile> call(String id) {
    return _repository.getTutorById(id);
  }
}
