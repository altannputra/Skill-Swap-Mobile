import '../entities/auth_user.dart';

abstract class AuthRepository {
  /// Login rutin mahasiswa via Email / NIM + Password (tanpa OTP harian).
  Future<AuthUser> loginWithPassword({
    required String emailOrNim,
    required String password,
  });

  /// Pendaftaran akun baru mahasiswa UDINUS.
  /// Mengirimkan 6-digit kode OTP ke email institusi (@mhs.dinus.ac.id) untuk aktivasi 1 kali.
  Future<void> register({
    required String name,
    required String nim,
    required String email,
    required String faculty,
    required String major,
    required String password,
  });

  /// Verifikasi kode 6-digit OTP aktivasi 1 kali akun pendaftaran.
  /// Memberikan modal 3 Starter Token & Trust Score 100 poin.
  Future<AuthUser> verifyActivationOtp({
    required String email,
    required String otp,
  });

  /// Mengirim ulang OTP aktivasi ke email kampus saat countdown habis.
  Future<void> resendActivationOtp({required String email});

  /// Logout mahasiswa.
  Future<void> logout();
}

class AuthException implements Exception {
  final String message;
  const AuthException([this.message = 'Terjadi kesalahan autentikasi.']);
}

class InvalidEmailException extends AuthException {
  const InvalidEmailException([super.message = 'Email harus menggunakan domain resmi @mhs.dinus.ac.id']);
}

class InvalidOtpException extends AuthException {
  const InvalidOtpException([super.message = 'Kode OTP salah atau sudah kedaluwarsa.']);
}
