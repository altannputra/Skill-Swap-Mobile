import '../entities/user_profile.dart';
import '../entities/wallet_summary.dart';
import '../entities/active_session.dart';
import '../entities/skill_request.dart';

/// Abstract contract for Home data fetching.
abstract class HomeRepository {
  Future<UserProfile> getUserProfile();
  Future<WalletSummary> getWalletSummary();
  Future<ActiveSession?> getActiveSession();
  Future<List<SkillRequest>> getRecentSkillRequests();
}
