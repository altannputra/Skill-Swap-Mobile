import '../entities/session_entity.dart';
import '../repositories/session_repository.dart';

class ValidateAttendanceUseCase {
  final SessionRepository repository;

  ValidateAttendanceUseCase(this.repository);

  Future<SessionEntity> call({
    required String sessionId,
    required String otpOrQrCode,
  }) {
    return repository.validateAttendance(
      sessionId: sessionId,
      otpOrQrCode: otpOrQrCode,
    );
  }
}
