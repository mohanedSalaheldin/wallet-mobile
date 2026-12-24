import 'package:equatable/equatable.dart';

class Recipient extends Equatable {
  const Recipient({required this.accountNumber, required this.fullName});

  factory Recipient.fromJson(Map<String, dynamic> json) => Recipient(
    accountNumber: json['accountNumber'] as String,
    fullName: json['fullName'] as String,
  );

  final String accountNumber;
  final String fullName;

  @override
  List<Object?> get props => [accountNumber, fullName];
}
