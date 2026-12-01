import '../../domain/entities/user_profile.dart';
import '../../domain/entities/wallet_summary.dart';
import '../../domain/entities/active_session.dart';
import '../../domain/entities/skill_request.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/mock_home_data_source.dart';

class MockHomeRepositoryImpl implements HomeRepository {
  final MockHomeDataSource _dataSource;

  MockHomeRepositoryImpl([MockHomeDataSource? dataSource])
      : _dataSource = dataSource ?? MockHomeDataSource();

  @override
  Future<UserProfile> getUserProfile() => _dataSource.fetchUserProfile();

  @override
  Future<WalletSummary> getWalletSummary() => _dataSource.fetchWalletSummary();

  @override
  Future<ActiveSession?> getActiveSession() => _dataSource.fetchActiveSession();

  @override
  Future<List<SkillRequest>> getRecentSkillRequests() =>
      _dataSource.fetchRecentSkillRequests();
}
