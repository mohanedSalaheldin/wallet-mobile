import '../../../core/network/api_client.dart';
import 'ledger_entry.dart';
import 'wallet.dart';

class WalletRepository {
  const WalletRepository(this._api);

  final ApiClient _api;

  Future<Wallet> getWallet() async =>
      Wallet.fromJson(await _api.get<Map<String, dynamic>>('/wallets/me'));

  /// Newest first.
  Future<List<LedgerEntry>> getLedger() async {
    final items = await _api.get<List<dynamic>>('/wallets/me/ledger');
    return [
      for (final item in items)
        LedgerEntry.fromJson(item as Map<String, dynamic>),
    ];
  }
}
