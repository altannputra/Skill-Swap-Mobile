import '../../../home/domain/entities/active_session.dart';
import '../../domain/entities/booking_request.dart';
import '../../domain/entities/tutor_profile.dart';
import '../../domain/entities/tutor_skill.dart';
import '../../domain/repositories/explore_repository.dart';
import '../datasources/mock_explore_data_source.dart';

class MockExploreRepositoryImpl implements ExploreRepository {
  final MockExploreDataSource _dataSource;

  MockExploreRepositoryImpl({MockExploreDataSource? dataSource})
      : _dataSource = dataSource ?? MockExploreDataSource();

  @override
  Future<List<TutorProfile>> getTutors({
    String? category,
    String? query,
    SkillProficiency? proficiency,
  }) {
    return _dataSource.fetchTutors(
      category: category,
      query: query,
      proficiency: proficiency,
    );
  }

  @override
  Future<TutorProfile> getTutorById(String id) {
    return _dataSource.fetchTutorById(id);
  }

  @override
  Future<ActiveSession> createBooking(BookingRequest request) {
    return _dataSource.submitBooking(request);
  }
}
