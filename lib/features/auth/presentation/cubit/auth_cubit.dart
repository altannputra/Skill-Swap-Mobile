import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/verify_activation_otp_usecase.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final LoginUseCase _login;
  final RegisterUseCase _register;
  final VerifyActivationOtpUseCase _verifyActivationOtp;
  final LogoutUseCase _logout;
  final AuthRepository _repository;

  AuthCubit({
    required LoginUseCase login,
    required RegisterUseCase register,
    required VerifyActivationOtpUseCase verifyActivationOtp,
    required LogoutUseCase logout,
    required AuthRepository repository,
  })  : _login = login,
        _register = register,
        _verifyActivationOtp = verifyActivationOtp,
        _logout = logout,
        _repository = repository,
        super(const AuthInitial());

  Future<void> login(String emailOrNim, String password) async {
    emit(const AuthLoading('Memverifikasi kredensial...'));
    try {
      final user = await _login(emailOrNim: emailOrNim, password: password);
      emit(AuthAuthenticated(
        user,
        successMessage: 'Selamat datang kembali, ${user.name}.',
      ));
    } on AuthException catch (e) {
      emit(AuthError(e.message));
    } catch (_) {
      emit(const AuthError('Gagal masuk. Periksa email/NIM dan kata sandi Anda.'));
    }
  }

  Future<void> register({
    required String name,
    required String nim,
    required String email,
    required String faculty,
    required String major,
    required String password,
  }) async {
    emit(const AuthLoading('Mendaftarkan akun...'));
    try {
      await _register(
        name: name,
        nim: nim,
        email: email,
        faculty: faculty,
        major: major,
        password: password,
      );
      emit(AuthRegistrationOtpSent(email: email, name: name));
    } on AuthException catch (e) {
      emit(AuthError(e.message));
    } catch (_) {
      emit(const AuthError('Pendaftaran gagal. Periksa kembali data Anda.'));
    }
  }

  Future<void> activateWithOtp(String email, String otp) async {
    emit(const AuthLoading('Mengaktivasi akun...'));
    try {
      final user = await _verifyActivationOtp(email: email, otp: otp);
      emit(AuthAuthenticated(
        user,
        successMessage: 'Aktivasi berhasil. 3 Starter Token siap digunakan.',
      ));
    } on AuthException catch (e) {
      emit(AuthError(e.message));
    } catch (_) {
      emit(const AuthError('Aktivasi gagal. Periksa kembali 6 digit kode OTP Anda.'));
    }
  }

  Future<bool> resendOtp(String email) async {
    try {
      await _repository.resendActivationOtp(email: email);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> logout() async {
    await _logout();
    emit(const AuthInitial());
  }

  void resetToInitial() => emit(const AuthInitial());
}
