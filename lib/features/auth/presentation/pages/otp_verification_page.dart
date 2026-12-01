import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinput/pinput.dart';
import '../../../../core/theme/app_colors.dart';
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
        message: 'Masukkan 6 digit kode OTP aktivasi secara lengkap.',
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
        message: 'Kode OTP baru telah dikirim ke ${widget.email}.',
        isError: false,
      );
    } else {
      showAuthSnackBar(
        context,
        message: 'Gagal mengirim ulang kode OTP. Coba lagi sebentar.',
      );
    }
  }

  void _quickFillDemoOtp() {
    _pinController.setText('123456');
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 48,
      height: 56,
      textStyle: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
        fontFeatures: [FontFeature.tabularFigures()],
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 1.4),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.16),
            offset: const Offset(0, 4),
            blurRadius: 10,
          ),
        ],
      ),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      textStyle: defaultPinTheme.textStyle?.copyWith(color: AppColors.primary),
      decoration: BoxDecoration(
        color: AppColors.primaryFill,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.45),
          width: 1.5,
        ),
      ),
    );

    final errorPinTheme = defaultPinTheme.copyWith(
      textStyle: defaultPinTheme.textStyle?.copyWith(color: AppColors.danger),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.danger, width: 1.8),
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
                subtitle: 'Masukkan 6 digit kode aktivasi yang dikirim ke email Anda.',
                showBackButton: true,
                stepLabel: 'Langkah 2 dari 2',
                demoLabel: 'Demo OTP',
                onDemoTap: _quickFillDemoOtp,
              ),

              const SizedBox(height: 22),

              AuthConstrainedCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppColors.primaryFill,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.primaryLight.withValues(alpha: 0.4),
                          width: 1.5,
                        ),
                      ),
                      child: const Icon(
                        Icons.mark_email_read_rounded,
                        size: 30,
                        color: AppColors.primary,
                      ),
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Kode Dikirim ke Email Resmi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: SelectableText(
                        widget.email,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Accessible, paste-friendly OTP input via Pinput
                    BlocBuilder<AuthCubit, AuthState>(
                      builder: (context, state) {
                        return Pinput(
                          length: 6,
                          controller: _pinController,
                          focusNode: _focusNode,
                          autofocus: true,
                          autofillHints: const [AutofillHints.oneTimeCode],
                          hapticFeedbackType: HapticFeedbackType.lightImpact,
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
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          )
                        else
                          TextButton.icon(
                            onPressed: _isResending ? null : _onResend,
                            style: TextButton.styleFrom(
                              minimumSize: const Size(48, 44),
                            ),
                            icon: _isResending
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.refresh_rounded, size: 17),
                            label: const Text(
                              'Kirim Ulang Kode OTP',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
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

              const SizedBox(height: 18),

              // 1x OTP Guarantee Banner
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.verified_outlined,
                            size: 18,
                            color: AppColors.dinusGreen,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Verifikasi OTP hanya 1 kali saat registrasi. Login rutin cukup menggunakan NIM/Email dan kata sandi.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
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
