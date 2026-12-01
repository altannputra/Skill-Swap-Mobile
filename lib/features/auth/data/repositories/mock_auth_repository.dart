import 'dart:async';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  String? _pendingOtp;
  String? _pendingEmail;
  AuthUser? _pendingUser;

  @override
  Future<AuthUser> loginWithPassword({
    required String emailOrNim,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    String normalizedEmail = emailOrNim.trim();
    if (!normalizedEmail.contains('@')) {
      normalizedEmail = '$normalizedEmail@mhs.dinus.ac.id';
    }

    if (!normalizedEmail.endsWith('@mhs.dinus.ac.id')) {
      throw const InvalidEmailException();
    }

    if (password.trim().isEmpty) {
      throw const AuthException('Kata sandi tidak boleh kosong.');
    }

    if (password.trim().length < 8) {
      throw const AuthException('Kata sandi minimal 8 karakter.');
    }

    // Default mock user profil Altan Pramana
    final nim = normalizedEmail.split('@').first;
    return AuthUser(
      id: 'usr_me',
      name: 'Altan Pramana',
      email: normalizedEmail,
      nim: nim,
      faculty: 'Fakultas Ilmu Komputer',
      major: 'Teknik Informatika S1',
      campus: 'UDINUS',
      tokenBalance: 3,
      trustScore: 100,
    );
  }

  @override
  Future<void> register({
    required String name,
    required String nim,
    required String email,
    required String faculty,
    required String major,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 700));

    if (!email.endsWith('@mhs.dinus.ac.id')) {
      throw const InvalidEmailException();
    }

    if (password.length < 8) {
      throw const AuthException('Kata sandi minimal 8 karakter.');
    }

    _pendingOtp = '123456'; // Kode OTP simulasi untuk aktivasi akun
    _pendingEmail = email;
    _pendingUser = AuthUser(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      nim: nim,
      faculty: faculty,
      major: major,
      campus: 'UDINUS',
      tokenBalance: 3, // INITIAL_GRANT — SKPL-SKW-F01
      trustScore: 100, // Basis reputasi awal
    );
  }

  @override
  Future<AuthUser> verifyActivationOtp({
    required String email,
    required String otp,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    if (_pendingEmail != email || _pendingOtp == null) {
      throw const InvalidOtpException('Tidak ada sesi aktivasi untuk email ini.');
    }

    if (otp.trim() != _pendingOtp) {
      throw const InvalidOtpException('Kode OTP aktivasi salah atau kedaluwarsa.');
    }

    final user = _pendingUser ??
        AuthUser(
          id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
          name: 'Mahasiswa UDINUS',
          email: email,
          nim: email.split('@').first,
          campus: 'UDINUS',
          tokenBalance: 3,
          trustScore: 100,
        );

    _pendingOtp = null;
    _pendingEmail = null;
    _pendingUser = null;

    return user;
  }

  @override
  Future<void> resendActivationOtp({required String email}) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _pendingEmail = email;
    _pendingOtp = '123456';
  }

  @override
  Future<void> logout() async {
    _pendingOtp = null;
    _pendingEmail = null;
    _pendingUser = null;
  }
}
