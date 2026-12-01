import 'package:equatable/equatable.dart';
import '../../domain/entities/token_transaction.dart';

enum LedgerFilter {
  all,
  credits, // Masuk (+)
  debits, // Keluar (-)
  escrow, // Terkait Escrow
}

abstract class WalletState extends Equatable {
  const WalletState();

  @override
  List<Object?> get props => [];
}

class WalletInitial extends WalletState {}

class WalletLoading extends WalletState {}

class WalletLoaded extends WalletState {
  final WalletSummary summary;
  final List<TokenTransaction> transactions;
  final LedgerFilter activeFilter;
  final bool isClaimingFaucet;
  final String? errorMessage;
  final String? successMessage;

  const WalletLoaded({
    required this.summary,
    required this.transactions,
    this.activeFilter = LedgerFilter.all,
    this.isClaimingFaucet = false,
    this.errorMessage,
    this.successMessage,
  });

  List<TokenTransaction> get filteredTransactions {
    switch (activeFilter) {
      case LedgerFilter.all:
        return transactions;
      case LedgerFilter.credits:
        return transactions.where((t) => t.isCredit).toList();
      case LedgerFilter.debits:
        return transactions.where((t) => t.isDebit).toList();
      case LedgerFilter.escrow:
        return transactions
            .where((t) =>
                t.type == TransactionType.escrowHold ||
                t.type == TransactionType.escrowRelease ||
                t.type == TransactionType.escrowRefund)
            .toList();
    }
  }

  WalletLoaded copyWith({
    WalletSummary? summary,
    List<TokenTransaction>? transactions,
    LedgerFilter? activeFilter,
    bool? isClaimingFaucet,
    String? errorMessage,
    String? successMessage,
  }) {
    return WalletLoaded(
      summary: summary ?? this.summary,
      transactions: transactions ?? this.transactions,
      activeFilter: activeFilter ?? this.activeFilter,
      isClaimingFaucet: isClaimingFaucet ?? this.isClaimingFaucet,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }

  @override
  List<Object?> get props => [
        summary,
        transactions,
        activeFilter,
        isClaimingFaucet,
        errorMessage,
        successMessage,
      ];
}

class WalletError extends WalletState {
  final String message;
  const WalletError(this.message);

  @override
  List<Object?> get props => [message];
}
