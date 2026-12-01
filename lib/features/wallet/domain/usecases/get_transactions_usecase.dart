import '../entities/token_transaction.dart';
import '../repositories/wallet_repository.dart';

class GetTransactionsUseCase {
  final WalletRepository repository;
  GetTransactionsUseCase(this.repository);

  Future<List<TokenTransaction>> call() {
    return repository.getTransactions();
  }
}
