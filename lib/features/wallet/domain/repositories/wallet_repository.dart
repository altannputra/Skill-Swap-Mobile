import '../entities/token_transaction.dart';

abstract class WalletRepository {
  Future<WalletSummary> getWalletSummary();
  Future<List<TokenTransaction>> getTransactions();
  Future<WalletSummary> claimEmergencyFaucet();
}
