import 'package:equatable/equatable.dart';

class LedgerEntry extends Equatable {
  const LedgerEntry({
    required this.id,
    required this.referenceCode,
    required this.type,
    required this.isCredit,
    required this.amount,
    required this.balanceAfter,
    required this.currency,
    required this.createdAt,
  });

  factory LedgerEntry.fromJson(Map<String, dynamic> json) => LedgerEntry(
    id: json['id'] as int,
    referenceCode: json['referenceCode'] as String,
    type: json['type'] as String,
    isCredit: json['direction'] == 'CREDIT',
    amount: json['amount'] as num,
    balanceAfter: json['balanceAfter'] as num,
    currency: json['currency'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
  );

  final int id;
  final String referenceCode;
  final String type;
  final bool isCredit;
  final num amount;
  final num balanceAfter;
  final String currency;
  final DateTime createdAt;

  String get title => switch (type) {
    'DEPOSIT' => 'Deposit',
    'P2P_TRANSFER' => isCredit ? 'Transfer received' : 'Transfer sent',
    'REVERSAL' => 'Reversal',
    _ => 'Transaction',
  };

  @override
  List<Object?> get props => [
    id,
    referenceCode,
    type,
    isCredit,
    amount,
    balanceAfter,
    currency,
    createdAt,
  ];
}
