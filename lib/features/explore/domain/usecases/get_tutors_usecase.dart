import '../entities/tutor_profile.dart';
import '../entities/tutor_skill.dart';
import '../repositories/explore_repository.dart';

class GetTutorsUseCase {
  final ExploreRepository _repository;
  const GetTutorsUseCase(this._repository);

  Future<List<TutorProfile>> call({
    String? category,
    String? query,
    SkillProficiency? proficiency,
  }) {
    return _repository.getTutors(
      category: category,
      query: query,
      proficiency: proficiency,
    );
  }
}
