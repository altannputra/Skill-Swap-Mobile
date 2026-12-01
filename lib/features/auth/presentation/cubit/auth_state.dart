import 'package:equatable/equatable.dart';
import '../../domain/entities/auth_user.dart';

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  final String? message;
  const AuthLoading([this.message]);
  @override
  List<Object?> get props => [message];
}

/// OTP aktivasi berhasil dikirim saat registrasi baru. Tampilkan halaman aktivasi OTP.
class AuthRegistrationOtpSent extends AuthState {
  final String email;
  final String name;

  const AuthRegistrationOtpSent({
    required this.email,
    required this.name,
  });

  @override
  List<Object?> get props => [email, name];
}

/// Autentikasi berhasil (baik via Login rutin maupun pasca aktivasi OTP 1x).
class AuthAuthenticated extends AuthState {
  final AuthUser user;
  final String? successMessage;

  const AuthAuthenticated(this.user, {this.successMessage});

  @override
  List<Object?> get props => [user, successMessage];
}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
  @override
  List<Object?> get props => [message];
}
