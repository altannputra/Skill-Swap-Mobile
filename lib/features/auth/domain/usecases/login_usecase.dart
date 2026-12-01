import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository _repo;
  const LoginUseCase(this._repo);

  Future<AuthUser> call({
    required String emailOrNim,
    required String password,
  }) {
    return _repo.loginWithPassword(
      emailOrNim: emailOrNim,
      password: password,
    );
  }
}
