import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

enum TransactionType {
  initialGrant,
  escrowHold,
  escrowRelease,
  escrowRefund,
  emergencyFaucet,
}

extension TransactionTypeX on TransactionType {
  String get label {
    switch (this) {
      case TransactionType.initialGrant:
        return 'Token Awal Akun';
      case TransactionType.escrowHold:
        return 'Token Ditahan';
      case TransactionType.escrowRelease:
        return 'Imbal Mengajar';
      case TransactionType.escrowRefund:
        return 'Token Kembali';
      case TransactionType.emergencyFaucet:
        return 'Token Bantuan';
    }
  }

  String get explanation {
    switch (this) {
      case TransactionType.initialGrant:
        return 'Bonus awal 3 token saat akun mahasiswa UDINUS kamu aktif.';
      case TransactionType.escrowHold:
        return '1 token disimpan aman oleh sistem sampai sesi selesai dan presensi dikonfirmasi.';
      case TransactionType.escrowRelease:
        return 'Token masuk ke dompetmu setelah sesi mengajar selesai dan divalidasi.';
      case TransactionType.escrowRefund:
        return 'Token dikembalikan penuh ke dompetmu karena sesi dibatalkan atau tutor tidak merespons.';
      case TransactionType.emergencyFaucet:
        return '1 token bantuan diberikan karena saldo kamu 0 dan masih memiliki keahlian aktif.';
    }
  }

  IconData get icon {
    switch (this) {
      case TransactionType.initialGrant:
        return Icons.school_rounded;
      case TransactionType.escrowHold:
        return Icons.lock_clock_rounded;
      case TransactionType.escrowRelease:
        return Icons.check_circle_rounded;
      case TransactionType.escrowRefund:
        return Icons.replay_rounded;
      case TransactionType.emergencyFaucet:
        return Icons.health_and_safety_rounded;
    }
  }

  Color get color {
    switch (this) {
      case TransactionType.initialGrant:
        return AppColors.primary;
      case TransactionType.escrowHold:
        return AppColors.escrowPurple;
      case TransactionType.escrowRelease:
        return AppColors.dinusGreen;
      case TransactionType.escrowRefund:
        return const Color(0xFF0284C7);
      case TransactionType.emergencyFaucet:
        return AppColors.tokenGoldDark;
    }
  }
}

/// Entitas mutasi buku besar token (Double-Entry Immutable Ledger - Invariant 1).
class TokenTransaction extends Equatable {
  final String id;
  final String transactionCode; // misal: TX-2026-0012
  final TransactionType type;
  final int amount; // Positif (kredit) atau Negatif (debit)
  final String title;
  final String description;
  final DateTime timestamp;
  final String? counterpartyName;
  final String? counterpartyNim;
  final String? bookingCode;

  const TokenTransaction({
    required this.id,
    required this.transactionCode,
    required this.type,
    required this.amount,
    required this.title,
    required this.description,
    required this.timestamp,
    this.counterpartyName,
    this.counterpartyNim,
    this.bookingCode,
  });

  bool get isCredit => amount > 0;
  bool get isDebit => amount < 0;

  String get formattedAmount => isCredit ? '+$amount Token' : '$amount Token';

  @override
  List<Object?> get props => [
        id,
        transactionCode,
        type,
        amount,
        title,
        description,
        timestamp,
        counterpartyName,
        counterpartyNim,
        bookingCode,
      ];
}

/// Ringkasan saldo dompet mahasiswa
class WalletSummary extends Equatable {
  final int availableBalance;
  final int escrowHoldBalance;
  final int trustScore;
  final bool hasActiveSkill;

  const WalletSummary({
    required this.availableBalance,
    required this.escrowHoldBalance,
    this.trustScore = 100,
    this.hasActiveSkill = true,
  });

  int get totalBalance => availableBalance + escrowHoldBalance;

  /// Emergency faucet syarat: saldo tersedia == 0 DAN memiliki minimal 1 skill aktif
  bool get canClaimEmergencyFaucet => availableBalance == 0 && hasActiveSkill;

  @override
  List<Object?> get props => [
        availableBalance,
        escrowHoldBalance,
        trustScore,
        hasActiveSkill,
      ];
}
