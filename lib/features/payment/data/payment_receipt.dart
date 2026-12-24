import 'package:equatable/equatable.dart';

class PaymentReceipt extends Equatable {
  const PaymentReceipt({
    required this.referenceCode,
    required this.amount,
    required this.currency,
  });

  factory PaymentReceipt.fromJson(Map<String, dynamic> json) => PaymentReceipt(
    referenceCode: json['referenceCode'] as String,
    amount: json['amount'] as num,
    currency: json['currency'] as String,
  );

  final String referenceCode;
  final num amount;
  final String currency;

  @override
  List<Object?> get props => [referenceCode, amount, currency];
}
