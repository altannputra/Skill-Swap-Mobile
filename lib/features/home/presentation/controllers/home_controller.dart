import 'package:flutter/foundation.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/active_session.dart';
import '../../domain/entities/skill_request.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/entities/wallet_summary.dart';
import '../../domain/repositories/home_repository.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeController extends ChangeNotifier {
  final HomeRepository _repository;

  HomeController(this._repository);

  HomeStatus _status = HomeStatus.initial;
  UserProfile? _userProfile;
  WalletSummary? _walletSummary;
  ActiveSession? _activeSession;
  List<SkillRequest> _skillRequests = [];
  final Set<String> _offeredRequestIds = {};
  bool _hasUnreadNotifications = true;
  String? _errorMessage;

  // Solo feature: Role switcher (Learner <-> Tutor demo toggle)
  UserRole _currentRole = UserRole.learner;

  HomeStatus get status => _status;
  UserProfile? get userProfile => _userProfile;
  WalletSummary? get walletSummary => _walletSummary;
  ActiveSession? get activeSession => _activeSession;
  List<SkillRequest> get skillRequests => _skillRequests;
  bool get hasUnreadNotifications => _hasUnreadNotifications;
  String? get errorMessage => _errorMessage;
  UserRole get currentRole => _currentRole;
  bool get isLearner => _currentRole == UserRole.learner;
  bool get isTutor => _currentRole == UserRole.tutor;

  bool hasOfferedFor(String requestId) => _offeredRequestIds.contains(requestId);

  void toggleRole() {
    _currentRole =
        _currentRole == UserRole.learner ? UserRole.tutor : UserRole.learner;
    notifyListeners();
  }

  void setRole(UserRole role) {
    if (_currentRole != role) {
      _currentRole = role;
      notifyListeners();
    }
  }

  void markNotificationsRead() {
    if (_hasUnreadNotifications) {
      _hasUnreadNotifications = false;
      notifyListeners();
    }
  }

  void toggleOfferForRequest(String requestId) {
    if (_offeredRequestIds.contains(requestId)) {
      _offeredRequestIds.remove(requestId);
    } else {
      _offeredRequestIds.add(requestId);
    }
    notifyListeners();
  }

  void addSkillRequest({
    required String title,
    required String category,
    required String preferredTime,
  }) {
    final profile = _userProfile;
    final newReq = SkillRequest(
      id: 'req_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      category: category,
      requesterName: profile?.name ?? 'Altan Pramana',
      requesterFaculty: profile?.major ?? 'Teknik Informatika',
      preferredTime: preferredTime.trim(),
      tokenBounty: 1, // Invariant: 1 Token = 1 Jam Sesi Belajar
      offersCount: 0,
      avatarUrl: '',
    );
    _skillRequests = [newReq, ..._skillRequests];
    notifyListeners();
  }

  // Solo feature: Emergency Faucet claim
  bool claimEmergencyFaucet() {
    if (_walletSummary == null) return false;
    if (_walletSummary!.availableTokens > 0) return false;

    _walletSummary = _walletSummary!.copyWith(
      availableTokens: _walletSummary!.availableTokens + 1,
      hasClaimedEmergencyFaucet: true,
    );
    notifyListeners();
    return true;
  }

  // Demo tool: simulate zero balance to demonstrate Emergency Faucet during defense
  void simulateZeroBalance() {
    if (_walletSummary == null) return;
    _walletSummary = _walletSummary!.copyWith(
      availableTokens: 0,
      hasClaimedEmergencyFaucet: false,
    );
    notifyListeners();
  }

  // Solo feature: Learning objectives checklist toggle
  void toggleObjective(int index) {
    if (_activeSession == null) return;
    final currentList = List<bool>.from(_activeSession!.completedObjectives);
    if (index >= 0 && index < currentList.length) {
      currentList[index] = !currentList[index];
      _activeSession = _activeSession!.copyWith(
        completedObjectives: currentList,
      );
      notifyListeners();
    }
  }

  // Solo feature: Validate attendance with OTP code (Tutor or Learner side)
  bool validateAttendanceWithOtp(String enteredCode) {
    if (_activeSession == null) return false;

    if (enteredCode.trim() == _activeSession!.otpCode) {
      _activeSession = _activeSession!.copyWith(
        status: SessionStatusType.completed,
      );

      // Release 1 escrow token to Tutor wallet
      if (_walletSummary != null) {
        if (_walletSummary!.lockedInEscrow > 0) {
          _walletSummary = _walletSummary!.copyWith(
            lockedInEscrow: _walletSummary!.lockedInEscrow - 1,
            totalLearnedSessions: _walletSummary!.totalLearnedSessions + 1,
          );
        } else {
          _walletSummary = _walletSummary!.copyWith(
            availableTokens: _walletSummary!.availableTokens + 1,
            totalTaughtSessions: _walletSummary!.totalTaughtSessions + 1,
          );
        }
      }

      notifyListeners();
      return true;
    }

    return false;
  }

  Future<void> loadDashboardData() async {
    _status = HomeStatus.loading;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getUserProfile(),
        _repository.getWalletSummary(),
        _repository.getActiveSession(),
        _repository.getRecentSkillRequests(),
      ]);

      _userProfile = results[0] as UserProfile;
      _walletSummary = results[1] as WalletSummary;
      _activeSession = results[2] as ActiveSession?;
      _skillRequests = results[3] as List<SkillRequest>;
      _status = HomeStatus.loaded;
    } catch (e) {
      _errorMessage = e.toString();
      _status = HomeStatus.error;
    }

    notifyListeners();
  }
}
