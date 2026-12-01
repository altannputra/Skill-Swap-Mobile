import '../entities/session_entity.dart';
import '../repositories/session_repository.dart';

class GetSessionsUseCase {
  final SessionRepository repository;

  GetSessionsUseCase(this.repository);

  Future<List<SessionEntity>> call({
    SessionTabFilter filter = SessionTabFilter.all,
    SessionRole? role,
  }) {
    return repository.getSessions(filter: filter, role: role);
  }
}
