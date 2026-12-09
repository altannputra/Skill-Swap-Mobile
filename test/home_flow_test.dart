import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:skill_swap/core/theme/app_theme.dart';
import 'package:skill_swap/features/home/presentation/pages/main_navigation_shell.dart';
import 'package:skill_swap/features/home/presentation/widgets/skill_requests_section.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Home flow mobile UI: Wallet stats, Proof of Learning, Filter chips, Request modal, Notifications',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(780, 1688); // 390x844 logical
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const MainNavigationShell(),
      ),
    );
    await tester.pumpAndSettle();

    // Header + Wallet Stats Strip + Token Allocation Legend
    expect(find.text('Dasbor Barter Ilmu'), findsOneWidget);
    expect(find.text('Altan Pramana'), findsOneWidget);
    expect(find.text('Dompet Token Belajar'), findsOneWidget);
    expect(find.text('Sesi Belajar'), findsOneWidget);
    expect(find.text('Sesi Mengajar'), findsOneWidget);

    // Notifications sheet opens cleanly
    await tester.tap(find.byTooltip('Notifikasi Kampus'));
    await tester.pumpAndSettle();
    expect(find.text('Notifikasi Kampus'), findsOneWidget);
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();

    // Simulate zero balance -> Token Bantuan -> Claim +1
    await tester.tap(find.text('Uji Saldo 0'));
    await tester.pumpAndSettle();
    expect(find.text('Token Bantuan Darurat'), findsOneWidget);
    await tester.tap(find.text('Klaim +1 Token Bantuan'));
    await tester.pumpAndSettle();
    expect(find.text('Token Bantuan Darurat'), findsNothing);

    // Proof of Learning progress starts at 1/3, toggling updates to 2/3
    expect(find.text('1/3'), findsOneWidget);
    final obj = find.text('Praktik integrasi BLoC State Management');
    await tester.ensureVisible(obj);
    await tester.tap(obj);
    await tester.pumpAndSettle();
    expect(find.text('2/3'), findsOneWidget);

    // Category filter pill filters requests
    final filterChip = find.descendant(
      of: find.byType(SkillRequestsSection),
      matching: find.widgetWithText(ChoiceChip, 'Bahasa Asing'),
    );
    await tester.ensureVisible(filterChip);
    await tester.tap(filterChip);
    await tester.pumpAndSettle();
    expect(find.textContaining('IELTS'), findsOneWidget);
    expect(find.textContaining('Laravel Sanctum'), findsNothing);

    // Reset filter & post a new request via Minta Diajari modal
    await tester.tap(
      find.descendant(
        of: find.byType(SkillRequestsSection),
        matching: find.widgetWithText(ChoiceChip, 'Semua'),
      ),
    );
    await tester.pumpAndSettle();
    final mintaBtn = find.text('Minta Diajari');
    await tester.ensureVisible(mintaBtn);
    await tester.tap(mintaBtn);
    await tester.pumpAndSettle();

    expect(find.text('Posting Kebutuhan Belajar'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).first,
      'Review Tugas Besar Pemrograman Web',
    );
    await tester.tap(find.text('Terbitkan Permintaan (1 Token)'));
    await tester.pumpAndSettle();
    expect(find.text('Review Tugas Besar Pemrograman Web'), findsOneWidget);

    // Offer button toggles state
    final offerBtn = find.text('Tawarkan Bantu').first;
    await tester.ensureVisible(offerBtn);
    await tester.tap(offerBtn);
    await tester.pumpAndSettle();
    expect(find.text('Tawaran Terkirim'), findsOneWidget);

    // QR Attendance modal renders real QrImageView cleanly
    final qrBtn = find.text('Tampilkan QR & OTP Kehadiran');
    await tester.ensureVisible(qrBtn);
    await tester.tap(qrBtn);
    await tester.pumpAndSettle();
    expect(find.text('Validasi Kehadiran Sesi'), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
  });

  testWidgets('MainNavigationShell adapts to NavigationRail on wide desktop viewport',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const MainNavigationShell(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Dompet Token Belajar'), findsOneWidget);
  });
}
