import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../data/ledger_entry.dart';
import '../data/wallet.dart';
import '../data/wallet_repository.dart';

part 'wallet_state.dart';

class WalletCubit extends Cubit<WalletState> {
  WalletCubit(this._repository) : super(const WalletLoading());

  final WalletRepository _repository;

  /// Also used for pull-to-refresh, so loaded data stays visible meanwhile.
  Future<void> load() async {
    if (state is WalletFailure) emit(const WalletLoading());
    final result = await _fetch();
    // The screen may have been closed while the request was running.
    if (!isClosed) emit(result);
  }

  Future<WalletState> _fetch() async {
    try {
      final wallet = await _repository.getWallet();
      final entries = await _repository.getLedger();
      return WalletLoaded(wallet: wallet, entries: entries);
    } on ApiException catch (error) {
      return WalletFailure(error.message);
    } on Exception catch (error, stackTrace) {
      addError(error, stackTrace);
      return const WalletFailure('Something went wrong. Try again.');
    }
  }
}
