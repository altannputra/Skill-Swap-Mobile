import '../repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository _repo;
  const RegisterUseCase(this._repo);

  Future<void> call({
    required String name,
    required String nim,
    required String email,
    required String faculty,
    required String major,
    required String password,
  }) {
    return _repo.register(
      name: name,
      nim: nim,
      email: email,
      faculty: faculty,
      major: major,
      password: password,
    );
  }
}
