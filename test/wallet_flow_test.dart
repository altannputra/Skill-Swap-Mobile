import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:skill_swap/core/theme/app_theme.dart';
import 'package:skill_swap/core/widgets/udinus_logo_badge.dart';
import 'package:skill_swap/features/wallet/domain/entities/token_transaction.dart';
import 'package:skill_swap/features/wallet/presentation/pages/wallet_ledger_page.dart';
import 'package:skill_swap/features/wallet/presentation/widgets/emergency_faucet_card.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
      'Wallet page renders UDINUS header, hero balance, filters, search, and detail sheet on mobile & desktop',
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
        home: const WalletLedgerPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dompet Token'), findsOneWidget);
    expect(find.text('Universitas Dian Nuswantoro'), findsOneWidget);
    expect(find.byType(UdinusLogoBadge), findsOneWidget);
    expect(find.text('Saldo Token Kamu'), findsOneWidget);
    expect(find.text('Token Siap Pakai'), findsOneWidget);
    expect(find.text('Token Ditahan'), findsAtLeastNWidgets(1));
    expect(find.text('Sistem Barter Kampus (Tanpa Uang)'), findsOneWidget);
    expect(find.text('Bantuan Token Darurat'), findsOneWidget);

    // Filter to Token Masuk
    final tokenMasukFilter = find.textContaining('Token Masuk');
    await tester.ensureVisible(tokenMasukFilter.first);
    await tester.tap(tokenMasukFilter.first);
    await tester.pumpAndSettle();
    expect(find.text('Token Mengajar Diterima'), findsOneWidget);
    expect(find.text('Token Ditahan - Pertemuan 1'), findsNothing);

    // Search non-existent -> empty state with Tampilkan Semua
    await tester.enterText(find.byType(TextField).first, 'tidak_ada_xyz');
    await tester.pumpAndSettle();
    expect(find.text('Belum ada riwayat yang sesuai'), findsOneWidget);
    await tester.tap(find.text('Tampilkan Semua'));
    await tester.pumpAndSettle();

    // Tap first transaction card -> opens Detail sheet
    final txCard = find.text('Token Ditahan - Pertemuan 1');
    await tester.ensureVisible(txCard);
    await tester.tap(txCard);
    await tester.pumpAndSettle();
    expect(find.text('Nomor Referensi'), findsOneWidget);
    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();

    // Desktop viewport smoke check (1280x800)
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpAndSettle();
    expect(find.text('Dompet Token'), findsOneWidget);
  });

  testWidgets('EmergencyFaucetCard shows claim button only at 0 balance',
      (WidgetTester tester) async {
    var claimed = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: EmergencyFaucetCard(
            summary: const WalletSummary(
              availableBalance: 0,
              escrowHoldBalance: 1,
              trustScore: 100,
              hasActiveSkill: true,
            ),
            isClaiming: false,
            onClaim: () => claimed = true,
          ),
        ),
      ),
    );

    expect(find.text('Siap Diambil'), findsOneWidget);
    await tester.tap(find.text('Ambil 1 Token Bantuan'));
    await tester.pump();
    expect(claimed, isTrue);
  });
}
