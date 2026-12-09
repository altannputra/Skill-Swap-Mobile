import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/repositories/mock_auth_repository.dart';
import 'features/auth/domain/usecases/login_usecase.dart';
import 'features/auth/domain/usecases/logout_usecase.dart';
import 'features/auth/domain/usecases/register_usecase.dart';
import 'features/auth/domain/usecases/verify_activation_otp_usecase.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/cubit/auth_state.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/home/presentation/pages/main_navigation_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SkillSwapApp());
}

class SkillSwapApp extends StatelessWidget {
  const SkillSwapApp({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = MockAuthRepository();

    return BlocProvider(
      create: (_) => AuthCubit(
        login: LoginUseCase(repo),
        register: RegisterUseCase(repo),
        verifyActivationOtp: VerifyActivationOtpUseCase(repo),
        logout: LogoutUseCase(repo),
        repository: repo,
      ),
      child: MaterialApp(
        title: 'SkillSwap',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        builder: (context, child) => SkeletonizerConfig(
          data: AppTheme.skeletonConfig,
          child: child ?? const SizedBox.shrink(),
        ),
        home: const _AuthGate(),
      ),
    );
  }
}

/// Single source of truth deciding between Login and Home based on AuthCubit state.
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (prev, curr) =>
          (prev is! AuthAuthenticated && curr is AuthAuthenticated) ||
          (prev is AuthAuthenticated && curr is AuthInitial),
      listener: (context, state) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      },
      buildWhen: (prev, curr) =>
          (prev is AuthAuthenticated) != (curr is AuthAuthenticated),
      builder: (context, state) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          child: state is AuthAuthenticated
              ? const MainNavigationShell(key: ValueKey('main_shell'))
              : const LoginPage(key: ValueKey('login_page')),
        );
      },
    );
  }
}
