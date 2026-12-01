import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/claim_emergency_faucet_usecase.dart';
import '../../domain/usecases/get_transactions_usecase.dart';
import '../../domain/usecases/get_wallet_summary_usecase.dart';
import 'wallet_state.dart';

class WalletCubit extends Cubit<WalletState> {
  final GetWalletSummaryUseCase getWalletSummary;
  final GetTransactionsUseCase getTransactions;
  final ClaimEmergencyFaucetUseCase claimEmergencyFaucet;

  WalletCubit({
    required this.getWalletSummary,
    required this.getTransactions,
    required this.claimEmergencyFaucet,
  }) : super(WalletInitial());

  Future<void> loadWallet() async {
    emit(WalletLoading());
    try {
      final summary = await getWalletSummary();
      final txs = await getTransactions();
      emit(WalletLoaded(
        summary: summary,
        transactions: txs,
      ));
    } catch (e) {
      emit(WalletError(e.toString()));
    }
  }

  void setFilter(LedgerFilter filter) {
    if (state is WalletLoaded) {
      final current = state as WalletLoaded;
      emit(current.copyWith(activeFilter: filter));
    }
  }

  Future<void> claimFaucet() async {
    if (state is! WalletLoaded) return;
    final current = state as WalletLoaded;
    emit(current.copyWith(isClaimingFaucet: true));

    try {
      final newSummary = await claimEmergencyFaucet();
      final newTxs = await getTransactions();
      emit(current.copyWith(
        summary: newSummary,
        transactions: newTxs,
        isClaimingFaucet: false,
        successMessage: '1 token bantuan berhasil ditambahkan ke dompetmu.',
      ));
    } catch (e) {
      emit(current.copyWith(
        isClaimingFaucet: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }
}
