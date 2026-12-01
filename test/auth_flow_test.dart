import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';
import 'package:skill_swap/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Login page validates, previews campus email, and supports demo login',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(720, 1440); // 360x720 logical
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const SkillSwapApp());
    await tester.pumpAndSettle();

    expect(find.text('SkillSwap'), findsOneWidget);
    expect(find.text('Masuk ke Akun'), findsWidgets);

    // Empty submit triggers validation errors
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk ke Akun'));
    await tester.pumpAndSettle();
    expect(find.text('NIM atau email kampus wajib diisi'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi'), findsOneWidget);

    // Typing NIM previews @mhs.dinus.ac.id
    await tester.enterText(
      find.byType(TextFormField).first,
      '111202516177',
    );
    await tester.pump();
    expect(
      find.text('Masuk sebagai: 111202516177@mhs.dinus.ac.id'),
      findsOneWidget,
    );

    // Demo quick login navigates into MainNavigationShell
    final demoBtn = find.text('Masuk Instan Demo: Altan (111202516177)');
    await tester.ensureVisible(demoBtn);
    await tester.tap(demoBtn);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(find.textContaining('Halo, Altan'), findsOneWidget);
  });

  testWidgets('Register -> 1x OTP activation -> Home flow works cleanly on wide viewport',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const SkillSwapApp());
    await tester.pumpAndSettle();

    // Go to Register page
    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Registrasi Mahasiswa'), findsOneWidget);
    expect(find.text('Langkah 1 dari 2'), findsOneWidget);

    // Use Demo Fill on Register
    await tester.tap(find.text('Demo Fill'));
    await tester.pump();
    expect(find.text('111202516177@mhs.dinus.ac.id'), findsOneWidget);
    expect(
      find.text('Panjang kata sandi memenuhi syarat (8+ karakter)'),
      findsOneWidget,
    );

    // Submit Register
    final submitReg = find.text('Daftar & Kirim OTP Aktivasi');
    await tester.ensureVisible(submitReg);
    await tester.tap(submitReg);
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();

    // Now on OTP Verification page (Langkah 2 dari 2)
    expect(find.text('Verifikasi Email Kampus'), findsOneWidget);
    expect(find.text('Langkah 2 dari 2'), findsOneWidget);
    expect(find.byType(Pinput), findsOneWidget);

    // Enter wrong OTP first
    await tester.enterText(find.byType(Pinput), '999999');
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.textContaining('salah atau sudah kedaluwarsa'), findsOneWidget);

    // Use Demo OTP button -> auto submits 123456
    await tester.tap(find.text('Demo OTP'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    // Authenticated into MainNavigationShell
    expect(find.textContaining('Halo, Altan'), findsOneWidget);
  });
}
