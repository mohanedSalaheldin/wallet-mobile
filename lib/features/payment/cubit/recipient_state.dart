part of 'recipient_cubit.dart';

sealed class RecipientState extends Equatable {
  const RecipientState();

  @override
  List<Object?> get props => [];
}

final class RecipientIdle extends RecipientState {
  const RecipientIdle([this.errorMessage]);

  final String? errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

final class RecipientLoading extends RecipientState {
  const RecipientLoading();
}
