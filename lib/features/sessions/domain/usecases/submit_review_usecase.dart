import '../entities/session_entity.dart';
import '../repositories/session_repository.dart';

class SubmitReviewUseCase {
  final SessionRepository repository;

  SubmitReviewUseCase(this.repository);

  Future<SessionEntity> call({
    required String sessionId,
    required double rating,
    required String comment,
  }) {
    return repository.submitReview(
      sessionId: sessionId,
      rating: rating,
      comment: comment,
    );
  }
}
