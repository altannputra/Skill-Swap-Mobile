import '../entities/session_entity.dart';
import '../repositories/session_repository.dart';

class ScheduleNextSessionUseCase {
  final SessionRepository repository;

  ScheduleNextSessionUseCase(this.repository);

  Future<SessionEntity> call({
    required String previousSessionId,
    required DateTime scheduledAt,
    required String meetingSpot,
    required String locationNotes,
  }) {
    return repository.scheduleNextSession(
      previousSessionId: previousSessionId,
      scheduledAt: scheduledAt,
      meetingSpot: meetingSpot,
      locationNotes: locationNotes,
    );
  }
}
