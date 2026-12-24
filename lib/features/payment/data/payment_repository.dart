import '../../../core/network/api_client.dart';
import 'payment_draft.dart';
import 'payment_receipt.dart';
import 'recipient.dart';

class PaymentRepository {
  const PaymentRepository(this._api);

  final ApiClient _api;

  Future<Recipient> findRecipient(String accountNumber) async {
    final path = '/wallets/recipients/${Uri.encodeComponent(accountNumber)}';
    return Recipient.fromJson(await _api.get<Map<String, dynamic>>(path));
  }

  Future<PaymentReceipt> submit(PaymentDraft draft) async {
    final data = await _api.post<Map<String, dynamic>>(
      switch (draft.type) {
        PaymentType.deposit => '/wallets/deposit',
        PaymentType.transfer => '/wallets/transfer',
      },
      headers: {'Idempotency-Key': draft.idempotencyKey},
      body: {
        'amount': draft.amount,
        'targetAccountNumber': ?draft.recipient?.accountNumber,
        'description': ?draft.note,
      },
    );
    return PaymentReceipt.fromJson(data);
  }
}
