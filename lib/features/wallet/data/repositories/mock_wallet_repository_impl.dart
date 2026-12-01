import '../../domain/entities/token_transaction.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../datasources/mock_wallet_data_source.dart';

class MockWalletRepositoryImpl implements WalletRepository {
  final MockWalletDataSource _dataSource;

  MockWalletRepositoryImpl([MockWalletDataSource? dataSource])
      : _dataSource = dataSource ?? MockWalletDataSource();

  @override
  Future<WalletSummary> getWalletSummary() {
    return _dataSource.getWalletSummary();
  }

  @override
  Future<List<TokenTransaction>> getTransactions() {
    return _dataSource.getTransactions();
  }

  @override
  Future<WalletSummary> claimEmergencyFaucet() {
    return _dataSource.claimEmergencyFaucet();
  }
}
