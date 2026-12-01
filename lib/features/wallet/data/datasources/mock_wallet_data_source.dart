import '../../domain/entities/token_transaction.dart';

class MockWalletDataSource {
  static final MockWalletDataSource _instance =
      MockWalletDataSource._internal();
  factory MockWalletDataSource() => _instance;
  MockWalletDataSource._internal();

  int _availableBalance = 2;
  final int _escrowHoldBalance = 1;
  final int _trustScore = 100;
  final bool _hasActiveSkill = true;

  final List<TokenTransaction> _transactions = [
    TokenTransaction(
      id: 'tx_04',
      transactionCode: 'TX-2026-004',
      type: TransactionType.escrowHold,
      amount: -1,
      title: 'Token Ditahan - Pertemuan 1',
      description:
          '1 token disimpan sementara untuk sesi "Figma Design System & Claymorphism" bersama Dimas Aditya.',
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      counterpartyName: 'Dimas Aditya',
      counterpartyNim: '112202314112',
      bookingCode: 'SWAP-2026-F3320',
    ),
    TokenTransaction(
      id: 'tx_03',
      transactionCode: 'TX-2026-003',
      type: TransactionType.escrowRelease,
      amount: 1,
      title: 'Token Mengajar Diterima',
      description:
          'Token diterima setelah sesi "Clean Architecture & BLoC Flutter" selesai dan diulas oleh Rian Pratama.',
      timestamp: DateTime.now().subtract(const Duration(days: 2, hours: 2)),
      counterpartyName: 'Rian Pratama',
      counterpartyNim: '111202416002',
      bookingCode: 'SWAP-2026-K6602',
    ),
    TokenTransaction(
      id: 'tx_02',
      transactionCode: 'TX-2026-002',
      type: TransactionType.escrowRefund,
      amount: 1,
      title: 'Token Dikembalikan Penuh',
      description:
          'Sesi dibatalkan karena tutor tidak merespons dalam 24 jam. Token kembali utuh ke dompetmu.',
      timestamp: DateTime.now().subtract(const Duration(days: 5)),
      counterpartyName: 'Farhan Maulana',
      counterpartyNim: '111202214300',
      bookingCode: 'SWAP-2026-X1102',
    ),
    TokenTransaction(
      id: 'tx_01',
      transactionCode: 'TX-2026-001',
      type: TransactionType.initialGrant,
      amount: 3,
      title: 'Token Awal Mahasiswa Baru',
      description:
          '3 token awal otomatis diberikan saat aktivasi akun resmi @mhs.dinus.ac.id.',
      timestamp: DateTime.now().subtract(const Duration(days: 14)),
      counterpartyName: 'Sistem Kampus SkillSwap',
      counterpartyNim: 'UDINUS',
    ),
  ];

  Future<WalletSummary> getWalletSummary() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return WalletSummary(
      availableBalance: _availableBalance,
      escrowHoldBalance: _escrowHoldBalance,
      trustScore: _trustScore,
      hasActiveSkill: _hasActiveSkill,
    );
  }

  Future<List<TokenTransaction>> getTransactions() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return List.unmodifiable(_transactions);
  }

  Future<WalletSummary> claimEmergencyFaucet() async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (_availableBalance > 0) {
      throw Exception('Saldo kamu masih tersedia. Token bantuan hanya bisa diambil saat saldo 0.');
    }
    if (!_hasActiveSkill) {
      throw Exception('Aktifkan minimal 1 keahlian terlebih dahulu untuk mengambil token bantuan.');
    }

    _availableBalance += 1;

    final faucetTx = TokenTransaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      transactionCode: 'TX-2026-${(100 + _transactions.length)}',
      type: TransactionType.emergencyFaucet,
      amount: 1,
      title: 'Token Bantuan Darurat',
      description:
          '1 token bantuan agar kamu bisa tetap memesan sesi belajar di UDINUS.',
      timestamp: DateTime.now(),
      counterpartyName: 'Program Bantuan Kampus',
      counterpartyNim: 'UDINUS',
    );
    _transactions.insert(0, faucetTx);

    return WalletSummary(
      availableBalance: _availableBalance,
      escrowHoldBalance: _escrowHoldBalance,
      trustScore: _trustScore,
      hasActiveSkill: _hasActiveSkill,
    );
  }
}
