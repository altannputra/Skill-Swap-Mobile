import '../entities/token_transaction.dart';
import '../repositories/wallet_repository.dart';

class ClaimEmergencyFaucetUseCase {
  final WalletRepository repository;
  ClaimEmergencyFaucetUseCase(this.repository);

  Future<WalletSummary> call() {
    return repository.claimEmergencyFaucet();
  }
}
