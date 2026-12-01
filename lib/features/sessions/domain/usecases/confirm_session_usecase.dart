import '../entities/session_entity.dart';
import '../repositories/session_repository.dart';

class ConfirmSessionUseCase {
  final SessionRepository repository;

  ConfirmSessionUseCase(this.repository);

  Future<SessionEntity> call(String sessionId) {
    return repository.confirmSession(sessionId);
  }
}
