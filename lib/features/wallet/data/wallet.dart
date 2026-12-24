import 'package:equatable/equatable.dart';

class Wallet extends Equatable {
  const Wallet({
    required this.accountNumber,
    required this.balance,
    required this.currency,
    required this.status,
  });

  factory Wallet.fromJson(Map<String, dynamic> json) => Wallet(
    accountNumber: json['accountNumber'] as String,
    balance: json['balance'] as num,
    currency: json['currency'] as String,
    status: json['status'] as String,
  );

  final String accountNumber;
  final num balance;
  final String currency;
  final String status;

  bool get isActive => status == 'ACTIVE';

  @override
  List<Object?> get props => [accountNumber, balance, currency, status];
}
