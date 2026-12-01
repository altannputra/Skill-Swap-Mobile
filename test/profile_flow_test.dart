import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:skill_swap/core/theme/app_theme.dart';
import 'package:skill_swap/core/widgets/udinus_logo_badge.dart';
import 'package:skill_swap/features/profile/presentation/pages/profile_page.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
      'Profile flow renders UDINUS header, trust score, edit bio, skill filters, AddSkill -> SelectCategory, and desktop layout',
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
        home: const ProfilePage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Profil Mahasiswa'), findsOneWidget);
    expect(find.text('Universitas Dian Nuswantoro'), findsOneWidget);
    expect(find.byType(UdinusLogoBadge), findsOneWidget);
    expect(find.text('Skor Kepercayaan'), findsOneWidget);
    expect(find.text('Tentang Saya'), findsOneWidget);
    expect(find.text('Titik Temu Resmi Kampus'), findsOneWidget);
    expect(find.text('Keahlian yang Saya Ajarkan'), findsOneWidget);

    // Edit Bio flow
    await tester.tap(find.text('Ubah'));
    await tester.pumpAndSettle();
    expect(find.text('Ubah Bio Mahasiswa'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).first,
      'Mahasiswa TI UDINUS aktif berbagi Flutter & UI Design.',
    );
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(
      find.text('Mahasiswa TI UDINUS aktif berbagi Flutter & UI Design.'),
      findsOneWidget,
    );

    // Filter skills to Menunggu
    final waitingPill = find.textContaining('Menunggu (');
    await tester.ensureVisible(waitingPill.first);
    await tester.tap(waitingPill.first);
    await tester.pumpAndSettle();
    expect(find.text('Dasar Git & GitHub Collaboration'), findsOneWidget);
    expect(find.text('UI/UX Prototyping & Figma Autolayout'), findsNothing);

    // Tap skill card -> Detail sheet
    await tester.tap(find.text('Dasar Git & GitHub Collaboration'));
    await tester.pumpAndSettle();
    expect(find.text('Rencana Materi Sesi'), findsOneWidget);
    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();

    // Navigate to AddSkillPage -> SelectCategoryPage -> submit new skill
    final addButton = find.text('Tambah');
    await tester.ensureVisible(addButton);
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    expect(find.text('Daftarkan Keahlian'), findsOneWidget);
    expect(find.text('Universitas Dian Nuswantoro'), findsOneWidget);

    await tester.tap(find.text('Ketuk untuk mengganti kategori'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih Kategori Keahlian'), findsOneWidget);
    await tester.tap(find.text('Desain & Kreatif'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Dasar Desain Sistem',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Membuat komponen UI konsisten untuk proyek tugas akhir.',
    );

    final submitBtn = find.text('Simpan & Daftarkan Keahlian');
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(find.text('Dasar Desain Sistem'), findsOneWidget);

    // Desktop viewport smoke check (1280x800)
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpAndSettle();
    expect(find.text('Profil Mahasiswa'), findsOneWidget);
  });
}
