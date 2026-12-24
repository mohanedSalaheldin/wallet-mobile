part of 'wallet_cubit.dart';

sealed class WalletState extends Equatable {
  const WalletState();

  @override
  List<Object?> get props => [];
}

final class WalletLoading extends WalletState {
  const WalletLoading();
}

final class WalletLoaded extends WalletState {
  const WalletLoaded({required this.wallet, required this.entries});

  final Wallet wallet;
  static const _recentCount = 4;

  /// Newest first.
  final List<LedgerEntry> entries;

  List<LedgerEntry> get recentEntries => entries.take(_recentCount).toList();

  @override
  List<Object?> get props => [wallet, entries];
}

final class WalletFailure extends WalletState {
  const WalletFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
