import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinput/pinput.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_widgets.dart';

class OtpVerificationPage extends StatefulWidget {
  final String email;
  final String? name;

  const OtpVerificationPage({
    super.key,
    required this.email,
    this.name,
  });

  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

class _OtpVerificationPageState extends State<OtpVerificationPage> {
  final _pinController = TextEditingController();
  final _focusNode = FocusNode();

  Timer? _resendTimer;
  int _secondsRemaining = 60;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _pinController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _secondsRemaining = 60);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      } else {
        setState(() => _secondsRemaining -= 1);
      }
    });
  }

  void _onVerify([String? code]) {
    final otp = (code ?? _pinController.text).trim();
    if (otp.length != 6) {
      showAuthSnackBar(
        context,
        message: 'Masukkan 6 digit kode OTP aktivasi secara lengkap',
      );
      return;
    }

    context.read<AuthCubit>().activateWithOtp(widget.email, otp);
  }

  Future<void> _onResend() async {
    if (_secondsRemaining > 0 || _isResending) return;
    setState(() => _isResending = true);
    final ok = await context.read<AuthCubit>().resendOtp(widget.email);
    if (!mounted) return;
    setState(() => _isResending = false);

    if (ok) {
      _startResendTimer();
      showAuthSnackBar(
        context,
        message: 'Kode OTP baru dikirim ke ${widget.email}',
        isError: false,
      );
    } else {
      showAuthSnackBar(
        context,
        message: 'Gagal mengirim ulang kode OTP, coba lagi sebentar',
      );
    }
  }

  void _quickFillDemoOtp() {
    _pinController.setText('123456');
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
    final defaultPinTheme = PinTheme(
      width: 48,
      height: 56,
      textStyle: AppTypography.mono(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary, width: 2),
      ),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      textStyle: defaultPinTheme.textStyle?.copyWith(
        color: AppColors.primaryDark,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.45),
          width: 1.5,
        ),
      ),
    );

    final errorPinTheme = defaultPinTheme.copyWith(
      textStyle: defaultPinTheme.textStyle?.copyWith(
        color: AppColors.dangerDark,
      ),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.dangerDark, width: 1.8),
      ),
    );

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          HapticFeedback.heavyImpact();
          showAuthSnackBar(context, message: state.message);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SingleChildScrollView(
          child: Column(
            children: [
              AuthHeader(
                title: 'Verifikasi Email Kampus',
                subtitle:
                    'Masukkan 6 digit kode aktivasi yang dikirim ke email kampusmu',
                showBackButton: true,
                stepLabel: 'Langkah 2 dari 2',
                demoLabel: 'Demo OTP',
                onDemoTap: _quickFillDemoOtp,
              ),

              const SizedBox(height: 24),

              _staggerEntrance(
                context,
                index: 0,
                child: AuthConstrainedCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: AppColors.primaryFill,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.25),
                          ),
                        ),
                        child: const Icon(
                          Icons.mark_email_read_rounded,
                          size: 30,
                          color: AppColors.primaryDark,
                        ),
                      ),

                      const SizedBox(height: 16),

                      const Text(
                        'Kode Dikirim ke Email Resmi',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: SelectableText(
                          widget.email,
                          textAlign: TextAlign.center,
                          style: AppTypography.mono(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Accessible, paste-friendly OTP input via Pinput
                      BlocBuilder<AuthCubit, AuthState>(
                        builder: (context, state) {
                          return Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Pinput(
                                length: 6,
                                controller: _pinController,
                                focusNode: _focusNode,
                                autofocus: true,
                                autofillHints: const [
                                  AutofillHints.oneTimeCode,
                                ],
                                hapticFeedbackType:
                                    HapticFeedbackType.lightImpact,
                                defaultPinTheme: defaultPinTheme,
                                focusedPinTheme: focusedPinTheme,
                                submittedPinTheme: submittedPinTheme,
                                errorPinTheme: errorPinTheme,
                                forceErrorState: state is AuthError,
                                pinputAutovalidateMode:
                                    PinputAutovalidateMode.onSubmit,
                                onChanged: (_) {
                                  if (state is AuthError) {
                                    context.read<AuthCubit>().resetToInitial();
                                  }
                                },
                                onCompleted: _onVerify,
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 20),

                      // Tabular countdown / Resend button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_secondsRemaining > 0)
                            Text(
                              'Kirim ulang kode dalam 00:${_secondsRemaining.toString().padLeft(2, '0')}',
                              style: AppTypography.mono(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            )
                          else
                            TextButton.icon(
                              onPressed: _isResending ? null : _onResend,
                              style: TextButton.styleFrom(
                                minimumSize: const Size(48, 44),
                                foregroundColor: AppColors.primaryDark,
                              ),
                              icon: _isResending
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.refresh_rounded, size: 18),
                              label: const Text(
                                'Kirim Ulang Kode OTP',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      BlocBuilder<AuthCubit, AuthState>(
                        builder: (context, state) {
                          return AuthPrimaryButton(
                            label: 'Aktivasi Akun Mahasiswa',
                            icon: Icons.verified_user_rounded,
                            isLoading: state is AuthLoading,
                            onPressed: _onVerify,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 1x OTP Guarantee Banner
              _staggerEntrance(
                context,
                index: 1,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                          boxShadow: AppColors.clayShadow,
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.verified_outlined,
                              size: 20,
                              color: AppColors.dinusGreenDark,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Verifikasi OTP hanya 1 kali saat registrasi. Login rutin cukup pakai NIM atau email kampus dan kata sandi.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
