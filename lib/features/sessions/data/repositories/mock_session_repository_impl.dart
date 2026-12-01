import '../../domain/entities/session_entity.dart';
import '../../domain/repositories/session_repository.dart';
import '../datasources/mock_session_data_source.dart';

class MockSessionRepositoryImpl implements SessionRepository {
  final MockSessionDataSource _dataSource;

  MockSessionRepositoryImpl([MockSessionDataSource? dataSource])
      : _dataSource = dataSource ?? MockSessionDataSource();

  @override
  Future<List<SessionEntity>> getSessions({
    SessionTabFilter filter = SessionTabFilter.all,
    SessionRole? role,
  }) {
    return _dataSource.getSessions(filter: filter, role: role);
  }

  @override
  Future<SessionEntity> getSessionById(String sessionId) {
    return _dataSource.getSessionById(sessionId);
  }

  @override
  Future<SessionEntity> confirmSession(String sessionId) {
    return _dataSource.confirmSession(sessionId);
  }

  @override
  Future<SessionEntity> rejectSession(String sessionId, String reason) {
    return _dataSource.rejectSession(sessionId, reason);
  }

  @override
  Future<SessionEntity> startSession(String sessionId) {
    return _dataSource.startSession(sessionId);
  }

  @override
  Future<SessionEntity> toggleObjective(String sessionId, int objectiveIndex) {
    return _dataSource.toggleObjective(sessionId, objectiveIndex);
  }

  @override
  Future<SessionEntity> validateAttendance({
    required String sessionId,
    required String otpOrQrCode,
  }) {
    return _dataSource.validateAttendance(
      sessionId: sessionId,
      otpOrQrCode: otpOrQrCode,
    );
  }

  @override
  Future<SessionEntity> submitReview({
    required String sessionId,
    required double rating,
    required String comment,
  }) {
    return _dataSource.submitReview(
      sessionId: sessionId,
      rating: rating,
      comment: comment,
    );
  }

  @override
  Future<SessionEntity> scheduleNextSession({
    required String previousSessionId,
    required DateTime scheduledAt,
    required String meetingSpot,
    required String locationNotes,
  }) {
    return _dataSource.scheduleNextSession(
      previousSessionId: previousSessionId,
      scheduledAt: scheduledAt,
      meetingSpot: meetingSpot,
      locationNotes: locationNotes,
    );
  }
}
