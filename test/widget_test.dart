import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skill_swap/core/theme/app_theme.dart';
import 'package:skill_swap/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:skill_swap/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:skill_swap/features/auth/presentation/cubit/auth_state.dart';
import 'package:skill_swap/features/auth/presentation/pages/login_page.dart';
import 'package:skill_swap/features/home/presentation/pages/main_navigation_shell.dart';

/// Wraps MainNavigationShell directly (bypasses auth) so home tests stay fast.
// Widget _homeApp() {
//   final repo = MockAuthRepository();
//   return BlocProvider(
//     create: (_) => AuthCubit(
//       requestOtp: RequestOtpUseCase(repo),
//       verifyOtp: VerifyOtpUseCase(repo),
//     ),
//     child: MaterialApp(
//       theme: AppTheme.lightTheme,
//       home: const MainNavigationShell(),
//     ),
//   );
// }

/// Full app with AuthGate to test the upgraded Auth flow.
// Widget _fullApp() {
//   final repo = MockAuthRepository();
//   return BlocProvider(
//     create: (_) => AuthCubit(
//       requestOtp: RequestOtpUseCase(repo),
//       verifyOtp: VerifyOtpUseCase(repo),
//     ),
//     child: MaterialApp(
//       theme: AppTheme.lightTheme,
//       home: BlocConsumer<AuthCubit, AuthState>(
//         listenWhen: (_, s) => s is AuthAuthenticated,
//         listener: (context, state) {
//           if (state is AuthAuthenticated) {
//             Navigator.of(context).pushAndRemoveUntil(
//               MaterialPageRoute(builder: (_) => const MainNavigationShell()),
//               (_) => false,
//             );
//           }
//         },
//         builder: (context, state) {
//           if (state is AuthAuthenticated) {
//             return const MainNavigationShell();
//           }
//           return const LoginPage();
//         },
//       ),
//     ),
//   );
// }

void main() {
  testWidgets('SkillSwapApp renders home screen with solo-friendly features',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    // await tester.pumpWidget(_homeApp());
    await tester.pumpAndSettle();

    expect(find.textContaining('Halo, Altan'), findsOneWidget);
    expect(find.textContaining('UDINUS'), findsWidgets);
    expect(find.text('Mode Learner'), findsOneWidget);
    expect(find.text('Mode Tutor'), findsOneWidget);
    expect(find.text('Dompet Token Belajar'), findsOneWidget);
    expect(find.text('Token Tersedia'), findsOneWidget);
    expect(find.textContaining('Target Capaian'), findsOneWidget);
    expect(find.text('Memahami arsitektur Feature-First Flutter'),
        findsOneWidget);
    expect(find.text('Tampilkan QR & OTP Kehadiran'), findsOneWidget);

    await tester.tap(find.text('Mode Tutor'));
    await tester.pumpAndSettle();
    expect(find.text('Validasi OTP dari Learner'), findsOneWidget);

    expect(find.text('Scan QR Sesi'), findsOneWidget);
    expect(find.text('Cari Tutor'), findsOneWidget);
    expect(find.text('Minta Diajari'), findsOneWidget);
    expect(find.text('Permintaan Belajar Mahasiswa'), findsOneWidget);
  });

  testWidgets('Tutor can input OTP and complete attendance session',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    // await tester.pumpWidget(_homeApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mode Tutor'));
    await tester.pumpAndSettle();

    final buttonFinder = find.text('Validasi OTP dari Learner');
    await tester.ensureVisible(buttonFinder);
    await tester.tap(buttonFinder);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '8492');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Validasi & Selesai'));
    await tester.pumpAndSettle();

    expect(find.text('Sesi Selesai Divalidasi'), findsOneWidget);
    expect(find.text('Sesi Selesai • 1 Token Cair ke Tutor'), findsOneWidget);
  });

  testWidgets('Auth flow: LoginPage -> Send OTP -> OtpVerificationPage -> Home',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    // await tester.pumpWidget(_fullApp());
    await tester.pumpAndSettle();

    // Verify Upgraded LoginPage elements
    expect(find.text('SkillSwap'), findsOneWidget);
    expect(find.text('Masuk ke Akun'), findsOneWidget);
    expect(find.text('Email Institusi Kampus'), findsOneWidget);
    expect(find.text('Kirim Kode OTP'), findsOneWidget);
    expect(find.text('Modal Awal Mahasiswa Baru'), findsOneWidget);

    // Tap quick demo email autofill
    final demoFillFinder = find.textContaining('111202516177@mhs.dinus.ac.id');
    expect(demoFillFinder, findsOneWidget);
    await tester.tap(demoFillFinder);
    await tester.pumpAndSettle();

    // Tap Kirim Kode OTP
    await tester.tap(find.text('Kirim Kode OTP'));
    await tester.pumpAndSettle();

    // Verify Upgraded OtpVerificationPage elements
    expect(find.text('Verifikasi Kode OTP'), findsOneWidget);
    expect(find.text('Langkah 2 dari 2'), findsOneWidget);
    expect(find.text('Verifikasi & Masuk Beranda'), findsOneWidget);

    // Tap quick autofill demo OTP
    final demoOtpFinder = find.textContaining('Demo Sidang: Tap untuk auto-fill OTP');
    expect(demoOtpFinder, findsOneWidget);
    await tester.tap(demoOtpFinder);
    await tester.pumpAndSettle();

    // Verify transitioned to Home screen
    expect(find.textContaining('Halo, Altan'), findsOneWidget);
    expect(find.text('Dompet Token Belajar'), findsOneWidget);
  });

  testWidgets('Navigation: Tap Tab Eksplor switches to ExplorePage',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    // await tester.pumpWidget(_homeApp());
    await tester.pumpAndSettle();

    // Tap Tab Eksplor in bottom navigation
    await tester.tap(find.text('Eksplor'));
    await tester.pumpAndSettle();

    expect(find.text('Eksplorasi Keahlian'), findsOneWidget);
    expect(find.text('Katalog Tutor Mahasiswa UDINUS'), findsOneWidget);
  });

  testWidgets('Navigation: Tap Tab Presensi switches to SessionAttendancePage',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    // await tester.pumpWidget(_homeApp());
    await tester.pumpAndSettle();

    // Tap Tab Presensi in bottom navigation
    await tester.tap(find.text('Presensi'));
    await tester.pumpAndSettle();

    expect(find.text('Sesi & Presensi'), findsOneWidget);
    expect(find.text('Validasi Kehadiran & Proof of Learning'), findsOneWidget);
    expect(find.text('Learner'), findsOneWidget);
    expect(find.text('Tutor'), findsOneWidget);
  });
}
