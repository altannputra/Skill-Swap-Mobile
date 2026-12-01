import '../entities/session_entity.dart';
import '../repositories/session_repository.dart';

class RejectSessionUseCase {
  final SessionRepository repository;

  RejectSessionUseCase(this.repository);

  Future<SessionEntity> call(String sessionId, String reason) {
    return repository.rejectSession(sessionId, reason);
  }
}
