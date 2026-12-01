import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

class VerifyActivationOtpUseCase {
  final AuthRepository _repo;
  const VerifyActivationOtpUseCase(this._repo);

  Future<AuthUser> call({
    required String email,
    required String otp,
  }) {
    if (otp.trim().length != 6) {
      throw const InvalidOtpException('Kode OTP harus 6 digit angka.');
    }
    return _repo.verifyActivationOtp(email: email, otp: otp);
  }
}
