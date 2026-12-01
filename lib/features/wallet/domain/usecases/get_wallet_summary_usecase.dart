import '../entities/token_transaction.dart';
import '../repositories/wallet_repository.dart';

class GetWalletSummaryUseCase {
  final WalletRepository repository;
  GetWalletSummaryUseCase(this.repository);

  Future<WalletSummary> call() {
    return repository.getWalletSummary();
  }
}
