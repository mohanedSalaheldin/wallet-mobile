part of 'payment_cubit.dart';

sealed class PaymentState extends Equatable {
  const PaymentState();

  @override
  List<Object?> get props => [];
}

final class PaymentReady extends PaymentState {
  const PaymentReady([this.errorMessage]);

  final String? errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

final class PaymentSubmitting extends PaymentState {
  const PaymentSubmitting();
}

final class PaymentCompleted extends PaymentState {
  const PaymentCompleted(this.receipt);

  final PaymentReceipt receipt;

  @override
  List<Object?> get props => [receipt];
}
