import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_widgets.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailOrNimController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailOrNimController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _clearErrorOnEdit() {
    if (context.read<AuthCubit>().state is AuthError) {
      context.read<AuthCubit>().resetToInitial();
    }
  }

  void _onLogin() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    TextInput.finishAutofillContext();

    final input = _emailOrNimController.text.trim();
    final password = _passwordController.text.trim();

    context.read<AuthCubit>().login(input, password);
  }

  void _quickFillDemo() {
    HapticFeedback.selectionClick();
    _emailOrNimController.text = '111202516177';
    _passwordController.text = 'dinus2026!';
    _onLogin();
  }

  Widget _staggerEntrance(
    BuildContext context, {
    required int index,
    required Widget child,
  }) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return child
        .animate()
        .fadeIn(
          duration: 280.ms,
          delay: (index * 45).ms,
          curve: AppTypography.motionCurve,
        )
        .slideY(
          begin: 0.04,
          end: 0,
          duration: 280.ms,
          delay: (index * 45).ms,
          curve: AppTypography.motionCurve,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const AuthHeader(
              title: 'SkillSwap',
              subtitle: 'Portal Barter Keahlian Mahasiswa',
              showBrandEmblem: true,
            ),

            const SizedBox(height: 24),

            _staggerEntrance(
              context,
              index: 0,
              child: AuthConstrainedCard(
                child: AutofillGroup(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Masuk ke Akun',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Gunakan NIM atau email kampus @mhs.dinus.ac.id',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),

                        // Inline accessible error banner (persists until user edits)
                        BlocBuilder<AuthCubit, AuthState>(
                          builder: (context, state) {
                            if (state is! AuthError) {
                              return const SizedBox(height: 20);
                            }
                            return Padding(
                              padding: const EdgeInsets.only(
                                top: 16,
                                bottom: 16,
                              ),
                              child: Semantics(
                                liveRegion: true,
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.danger
                                        .withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.danger
                                          .withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.error_outline_rounded,
                                        size: 18,
                                        color: AppColors.dangerDark,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          state.message,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.dangerDark,
                                            height: 1.4,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),

                        const AuthFieldLabel(
                          label: 'NIM atau Email Kampus',
                          requiredField: true,
                        ),
                        TextFormField(
                          controller: _emailOrNimController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [
                            AutofillHints.username,
                            AutofillHints.email,
                          ],
                          onChanged: (_) => _clearErrorOnEdit(),
                          decoration: const InputDecoration(
                            hintText: 'Contoh: 111202516177',
                            prefixIcon: Icon(
                              Icons.person_outline_rounded,
                              size: 20,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'NIM atau email kampus wajib diisi';
                            }
                            final trimmed = val.trim();
                            if (trimmed.contains('@') &&
                                !trimmed.endsWith('@mhs.dinus.ac.id')) {
                              return 'Gunakan domain resmi @mhs.dinus.ac.id';
                            }
                            return null;
                          },
                        ),

                        // Live NIM -> @mhs.dinus.ac.id preview without full form rebuild
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _emailOrNimController,
                          builder: (context, value, _) {
                            final text = value.text.trim();
                            if (text.isEmpty || text.contains('@')) {
                              return const SizedBox(height: 16);
                            }
                            return Padding(
                              padding:
                                  const EdgeInsets.only(top: 8, bottom: 16),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryFill,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.2),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.alternate_email_rounded,
                                      size: 16,
                                      color: AppColors.primaryDark,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          'Masuk sebagai: $text@mhs.dinus.ac.id',
                                          style: AppTypography.mono(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primaryDark,
                                          ),
                                          maxLines: 1,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),

                        const AuthFieldLabel(
                          label: 'Kata Sandi',
                          requiredField: true,
                        ),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          onChanged: (_) => _clearErrorOnEdit(),
                          onFieldSubmitted: (_) => _onLogin(),
                          decoration: InputDecoration(
                            hintText: 'Masukkan kata sandi',
                            prefixIcon: const Icon(
                              Icons.lock_outline_rounded,
                              size: 20,
                              color: AppColors.textSecondary,
                            ),
                            suffixIcon: IconButton(
                              tooltip: _obscurePassword
                                  ? 'Tampilkan kata sandi'
                                  : 'Sembunyikan kata sandi',
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_rounded
                                    : Icons.visibility_rounded,
                                size: 20,
                                color: AppColors.textSecondary,
                              ),
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                            ),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Kata sandi wajib diisi';
                            }
                            if (val.trim().length < 8) {
                              return 'Kata sandi minimal 8 karakter';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 24),

                        BlocBuilder<AuthCubit, AuthState>(
                          builder: (context, state) {
                            return AuthPrimaryButton(
                              label: 'Masuk ke Akun',
                              icon: Icons.login_rounded,
                              isLoading: state is AuthLoading,
                              onPressed: _onLogin,
                            );
                          },
                        ),

                        const SizedBox(height: 12),

                        // Secondary Demo Action (>= 48dp touch target)
                        OutlinedButton.icon(
                          onPressed: _quickFillDemo,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 48),
                            backgroundColor: AppColors.primaryFill,
                            foregroundColor: AppColors.primaryDark,
                            side: BorderSide(
                              color: AppColors.primary.withValues(alpha: 0.28),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.bolt_rounded, size: 18),
                          label: const Text(
                            'Masuk Instan Demo: Altan (111202516177)',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Footer Register Link (accessible touch target)
            _staggerEntrance(
              context,
              index: 1,
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'Belum memiliki akun mahasiswa?',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      context.read<AuthCubit>().resetToInitial();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BlocProvider.value(
                            value: context.read<AuthCubit>(),
                            child: const RegisterPage(),
                          ),
                        ),
                      );
                    },
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      foregroundColor: AppColors.primaryDark,
                    ),
                    child: const Text(
                      'Daftar Sekarang',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
