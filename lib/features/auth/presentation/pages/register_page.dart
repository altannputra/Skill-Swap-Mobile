import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_widgets.dart';
import 'otp_verification_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nimController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  String _selectedFaculty = 'Fakultas Ilmu Komputer (FIK)';
  String _selectedMajor = 'Teknik Informatika S1';

  static const Map<String, List<String>> _facultyMajors = {
    'Fakultas Ilmu Komputer (FIK)': [
      'Teknik Informatika S1',
      'Sistem Informasi S1',
      'Desain Komunikasi Visual S1',
      'Ilmu Komunikasi S1',
      'Teknik Informatika D3',
    ],
    'Fakultas Ekonomi dan Bisnis (FEB)': [
      'Manajemen S1',
      'Akuntansi S1',
    ],
    'Fakultas Ilmu Budaya (FIB)': [
      'Sastra Inggris S1',
      'Sastra Jepang S1',
    ],
    'Fakultas Kesehatan (FKES)': [
      'Kesehatan Masyarakat S1',
      'Rekam Medis D3',
    ],
    'Fakultas Teknik (FT)': [
      'Teknik Elektro S1',
      'Teknik Industri S1',
      'Teknik Biomedis S1',
    ],
  };

  @override
  void dispose() {
    _nameController.dispose();
    _nimController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String _computeCampusEmail(String rawNim) {
    final nim = rawNim.trim();
    if (nim.isEmpty) return '<NIM>@mhs.dinus.ac.id';
    return '$nim@mhs.dinus.ac.id';
  }

  void _onRegister() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    TextInput.finishAutofillContext();

    final name = _nameController.text.trim();
    final nim = _nimController.text.trim();
    final email = _computeCampusEmail(nim);
    final password = _passwordController.text.trim();

    context.read<AuthCubit>().register(
          name: name,
          nim: nim,
          email: email,
          faculty: _selectedFaculty,
          major: _selectedMajor,
          password: password,
        );
  }

  void _quickFillDemoRegister() {
    _nameController.text = 'Altan Pramana';
    _nimController.text = '111202516177';
    _passwordController.text = 'dinus2026!';
    _confirmPasswordController.text = 'dinus2026!';
    _formKey.currentState?.validate();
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
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthRegistrationOtpSent) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<AuthCubit>(),
                child: OtpVerificationPage(
                  email: state.email,
                  name: state.name,
                ),
              ),
            ),
          );
        }
        if (state is AuthError) {
          showAuthSnackBar(context, message: state.message);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SingleChildScrollView(
          child: Column(
            children: [
              AuthHeader(
                title: 'Registrasi Mahasiswa',
                subtitle:
                    'Dapatkan 3 Starter Token dan Trust Score 100 setelah verifikasi 1 kali',
                showBackButton: true,
                stepLabel: 'Langkah 1 dari 2',
                demoLabel: 'Demo Fill',
                onDemoTap: _quickFillDemoRegister,
              ),

              const SizedBox(height: 20),

              AutofillGroup(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Group 1: Academic Identity
                      _staggerEntrance(
                        context,
                        index: 0,
                        child: AuthConstrainedCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.badge_outlined,
                                    size: 18,
                                    color: AppColors.primaryDark,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Identitas Akademik UDINUS',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              const AuthFieldLabel(
                                label: 'Nama Lengkap',
                                requiredField: true,
                              ),
                              TextFormField(
                                controller: _nameController,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.name],
                                decoration: const InputDecoration(
                                  hintText: 'Contoh: Altan Pramana',
                                  prefixIcon: Icon(
                                    Icons.person_outline_rounded,
                                    size: 20,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                validator: (val) {
                                  if (val == null || val.trim().length < 3) {
                                    return 'Nama lengkap minimal 3 karakter';
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 16),

                              const AuthFieldLabel(
                                label: 'Nomor Induk Mahasiswa (NIM)',
                                requiredField: true,
                              ),
                              TextFormField(
                                controller: _nimController,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  hintText: 'Contoh: 111202516177',
                                  prefixIcon: Icon(
                                    Icons.numbers_rounded,
                                    size: 20,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                validator: (val) {
                                  final trimmed = val?.trim() ?? '';
                                  if (trimmed.isEmpty) {
                                    return 'NIM wajib diisi';
                                  }
                                  if (trimmed.contains('@') ||
                                      trimmed.contains(' ')) {
                                    return 'Masukkan NIM saja tanpa spasi atau @';
                                  }
                                  if (trimmed.length < 6) {
                                    return 'NIM minimal 6 karakter';
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 8),

                              // Reactive Email Preview Pill
                              ValueListenableBuilder<TextEditingValue>(
                                valueListenable: _nimController,
                                builder: (context, value, _) {
                                  final hasNim = value.text.trim().isNotEmpty;
                                  return Container(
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
                                              _computeCampusEmail(value.text),
                                              style: AppTypography.mono(
                                                fontSize: 12.5,
                                                fontWeight: hasNim
                                                    ? FontWeight.w600
                                                    : FontWeight.w500,
                                                color: AppColors.primaryDark,
                                              ),
                                              maxLines: 1,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),

                              const SizedBox(height: 16),

                              const AuthFieldLabel(
                                label: 'Fakultas',
                                requiredField: true,
                              ),
                              DropdownButtonFormField<String>(
                                initialValue: _selectedFaculty,
                                isExpanded: true,
                                icon: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: AppColors.textSecondary,
                                ),
                                decoration: const InputDecoration(
                                  prefixIcon: Icon(
                                    Icons.account_balance_outlined,
                                    size: 20,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                items: _facultyMajors.keys.map((f) {
                                  return DropdownMenuItem(
                                    value: f,
                                    child: Text(
                                      f,
                                      style: const TextStyle(fontSize: 13.5),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() {
                                      _selectedFaculty = val;
                                      _selectedMajor =
                                          _facultyMajors[val]!.first;
                                    });
                                  }
                                },
                              ),

                              const SizedBox(height: 16),

                              const AuthFieldLabel(
                                label: 'Program Studi',
                                requiredField: true,
                              ),
                              DropdownButtonFormField<String>(
                                initialValue: _selectedMajor,
                                isExpanded: true,
                                icon: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: AppColors.textSecondary,
                                ),
                                decoration: const InputDecoration(
                                  prefixIcon: Icon(
                                    Icons.menu_book_rounded,
                                    size: 20,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                items: (_facultyMajors[_selectedFaculty] ?? [])
                                    .map((m) {
                                  return DropdownMenuItem(
                                    value: m,
                                    child: Text(
                                      m,
                                      style: const TextStyle(fontSize: 13.5),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedMajor = val);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Group 2: Security & Submit
                      _staggerEntrance(
                        context,
                        index: 1,
                        child: AuthConstrainedCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.shield_outlined,
                                    size: 18,
                                    color: AppColors.primaryDark,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Keamanan Akun',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              const AuthFieldLabel(
                                label: 'Kata Sandi',
                                requiredField: true,
                              ),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.newPassword],
                                decoration: InputDecoration(
                                  hintText: 'Minimal 8 karakter',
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
                                      () =>
                                          _obscurePassword = !_obscurePassword,
                                    ),
                                  ),
                                ),
                                validator: (val) {
                                  if (val == null || val.length < 8) {
                                    return 'Kata sandi minimal 8 karakter';
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 8),

                              // Non-intrusive live length indicator
                              ValueListenableBuilder<TextEditingValue>(
                                valueListenable: _passwordController,
                                builder: (context, value, _) {
                                  final ok = value.text.length >= 8;
                                  return Row(
                                    children: [
                                      Icon(
                                        ok
                                            ? Icons.check_circle_rounded
                                            : Icons.info_outline_rounded,
                                        size: 16,
                                        color: ok
                                            ? AppColors.dinusGreenDark
                                            : AppColors.textSecondary,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          ok
                                              ? 'Panjang kata sandi memenuhi syarat (8+ karakter)'
                                              : 'Gunakan minimal 8 karakter',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: ok
                                                ? AppColors.dinusGreenDark
                                                : AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),

                              const SizedBox(height: 16),

                              const AuthFieldLabel(
                                label: 'Konfirmasi Kata Sandi',
                                requiredField: true,
                              ),
                              TextFormField(
                                controller: _confirmPasswordController,
                                obscureText: _obscureConfirmPassword,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [AutofillHints.newPassword],
                                onFieldSubmitted: (_) => _onRegister(),
                                decoration: InputDecoration(
                                  hintText: 'Ketik ulang kata sandi',
                                  prefixIcon: const Icon(
                                    Icons.lock_reset_rounded,
                                    size: 20,
                                    color: AppColors.textSecondary,
                                  ),
                                  suffixIcon: IconButton(
                                    tooltip: _obscureConfirmPassword
                                        ? 'Tampilkan konfirmasi kata sandi'
                                        : 'Sembunyikan konfirmasi kata sandi',
                                    icon: Icon(
                                      _obscureConfirmPassword
                                          ? Icons.visibility_off_rounded
                                          : Icons.visibility_rounded,
                                      size: 20,
                                      color: AppColors.textSecondary,
                                    ),
                                    onPressed: () => setState(
                                      () => _obscureConfirmPassword =
                                          !_obscureConfirmPassword,
                                    ),
                                  ),
                                ),
                                validator: (val) {
                                  if (val == null || val.isEmpty) {
                                    return 'Konfirmasi kata sandi wajib diisi';
                                  }
                                  if (val != _passwordController.text) {
                                    return 'Konfirmasi kata sandi tidak cocok';
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 24),

                              BlocBuilder<AuthCubit, AuthState>(
                                builder: (context, state) {
                                  return AuthPrimaryButton(
                                    label: 'Daftar & Kirim OTP Aktivasi',
                                    icon: Icons.how_to_reg_rounded,
                                    isLoading: state is AuthLoading,
                                    onPressed: _onRegister,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              _staggerEntrance(
                context,
                index: 2,
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'Sudah memiliki akun?',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        foregroundColor: AppColors.primaryDark,
                      ),
                      child: const Text(
                        'Masuk Sekarang',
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
      ),
    );
  }
}
