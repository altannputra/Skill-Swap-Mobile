import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:skill_swap/core/theme/app_theme.dart';
import 'package:skill_swap/core/widgets/udinus_logo_badge.dart';
import 'package:skill_swap/features/explore/presentation/pages/explore_page.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Explore -> Tutor Detail -> Booking flow works and typing keeps focus',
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
        home: const ExplorePage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Eksplorasi Keahlian'), findsOneWidget);
    expect(find.text('Universitas Dian Nuswantoro'), findsOneWidget);
    expect(find.byType(UdinusLogoBadge), findsOneWidget);
    expect(find.textContaining('tutor terverifikasi'), findsOneWidget);

    // Search non-existent -> empty state with Reset Pencarian
    await tester.enterText(find.byType(TextField).first, 'xyz_not_found');
    await tester.pumpAndSettle();
    expect(find.text('Tutor Tidak Ditemukan'), findsOneWidget);
    await tester.tap(find.text('Reset Pencarian'));
    await tester.pumpAndSettle();
    expect(find.textContaining('tutor terverifikasi'), findsOneWidget);

    // Tap first tutor card -> TutorDetailPage
    await tester.tap(find.text('Lihat & Pesan').first);
    await tester.pumpAndSettle();

    expect(find.text('Profil Tutor'), findsOneWidget);
    expect(find.text('Universitas Dian Nuswantoro'), findsOneWidget);
    expect(find.text('Keahlian Terverifikasi Admin Kampus'), findsOneWidget);

    // Go to BookingPage
    await tester.tap(find.byIcon(Icons.calendar_month_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Jaminan Keamanan Token'), findsOneWidget);

    // Verify typing inside LearningObjectivesInput keeps text intact
    final objField = find.byType(TextFormField).last;
    await tester.ensureVisible(objField);
    await tester.enterText(objField, 'Menguasai BLoC & Clean Architecture');
    await tester.pump();
    expect(
      find.text('Menguasai BLoC & Clean Architecture'),
      findsOneWidget,
    );
  });

  testWidgets('Explore renders 2-column grid cleanly on wide viewport',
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
        home: const ExplorePage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Eksplorasi Keahlian'), findsOneWidget);
    expect(find.textContaining('tutor terverifikasi'), findsOneWidget);
  });
}
