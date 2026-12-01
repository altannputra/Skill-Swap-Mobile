import '../entities/session_entity.dart';
import '../repositories/session_repository.dart';

class ToggleObjectiveUseCase {
  final SessionRepository repository;

  ToggleObjectiveUseCase(this.repository);

  Future<SessionEntity> call(String sessionId, int index) {
    return repository.toggleObjective(sessionId, index);
  }
}
