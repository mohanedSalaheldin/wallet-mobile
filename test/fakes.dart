import 'package:mocktail/mocktail.dart';
import 'package:wallet_mobile/core/storage/token_storage.dart';
import 'package:wallet_mobile/features/auth/data/auth_repository.dart';
import 'package:wallet_mobile/features/payment/data/payment_draft.dart';
import 'package:wallet_mobile/features/payment/data/payment_receipt.dart';
import 'package:wallet_mobile/features/payment/data/payment_repository.dart';
import 'package:wallet_mobile/features/payment/data/recipient.dart';
import 'package:wallet_mobile/features/wallet/data/ledger_entry.dart';
import 'package:wallet_mobile/features/wallet/data/wallet.dart';
import 'package:wallet_mobile/features/wallet/data/wallet_repository.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockWalletRepository extends Mock implements WalletRepository {}

class MockPaymentRepository extends Mock implements PaymentRepository {}

class FakeTokenStorage implements TokenStorage {
  FakeTokenStorage([this.token]);

  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> save(String token) async => this.token = token;

  @override
  Future<void> clear() async => token = null;
}

const testWallet = Wallet(
  accountNumber: 'WAL-4821093375',
  balance: 1358,
  currency: 'USD',
  status: 'ACTIVE',
);

const testReceipt = PaymentReceipt(
  referenceCode: 'TXN-9F2A41C7',
  amount: 42.5,
  currency: 'USD',
);

const testRecipient = Recipient(
  accountNumber: 'WAL-7730184526',
  fullName: 'Sara Ahmed',
);

PaymentDraft testDraft() => PaymentDraft(
  type: PaymentType.transfer,
  wallet: testWallet,
  amount: 42.5,
  recipient: testRecipient,
);

LedgerEntry testEntry(int id, {bool isCredit = true}) => LedgerEntry(
  id: id,
  referenceCode: 'TXN-0000000$id',
  type: 'P2P_TRANSFER',
  isCredit: isCredit,
  amount: 42.5,
  balanceAfter: 1358,
  currency: 'USD',
  createdAt: DateTime(2026, 12, 21),
);
