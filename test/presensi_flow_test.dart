import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:skill_swap/core/theme/app_theme.dart';
import 'package:skill_swap/core/widgets/udinus_logo_badge.dart';
import 'package:skill_swap/features/sessions/presentation/pages/session_attendance_page.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Presensi flow mobile UI: Header, Search, QR Ticket, Tutor Pinput',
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
        home: const SessionAttendancePage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sesi & Presensi'), findsOneWidget);
    expect(find.text('Universitas Dian Nuswantoro'), findsOneWidget);
    expect(find.byType(UdinusLogoBadge), findsOneWidget);

    // Learner opens QR Ticket
    await tester.tap(find.text('Buka Tiket Presensi (QR / Kode)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Tiket Presensi Belajar'), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text('Kode Kehadiran 4-Digit'), findsOneWidget);

    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();

    // Switch to Tutor mode
    await tester.tap(find.text('Mode Mengajar'));
    await tester.pumpAndSettle();

    expect(find.text('Verifikasi Kehadiran Learner'), findsOneWidget);

    // Search filters down to Laravel
    await tester.enterText(find.byType(TextField).first, 'Laravel');
    await tester.pump();
    expect(find.textContaining('Laravel'), findsOneWidget);
    expect(find.textContaining('Figma'), findsNothing);

    await tester.tap(find.byTooltip('Hapus pencarian'));
    await tester.pump();

    // Tutor opens Pinput attendance verification
    await tester.tap(find.text('Verifikasi Kehadiran Learner'));
    await tester.pumpAndSettle();
    expect(find.byType(Pinput), findsOneWidget);

    await tester.tap(find.textContaining('Isi Kode Demo:'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Presensi terverifikasi'), findsOneWidget);
  });

  testWidgets('Presensi flow renders 2-column grid cleanly on wide viewport',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const SessionAttendancePage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sesi & Presensi'), findsOneWidget);
    expect(find.text('Flutter & Clean Architecture'), findsOneWidget);
  });
}
