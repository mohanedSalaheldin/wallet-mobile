import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wallet_mobile/app.dart';
import 'package:wallet_mobile/core/network/api_exception.dart';
import 'package:wallet_mobile/core/utils/dates.dart';
import 'package:wallet_mobile/core/utils/money.dart';
import 'package:wallet_mobile/features/payment/data/payment_draft.dart';

import 'fakes.dart';

void main() {
  late MockAuthRepository auth;
  late MockWalletRepository wallet;
  late MockPaymentRepository payment;

  setUpAll(() => registerFallbackValue(testDraft()));

  setUp(() {
    auth = MockAuthRepository();
    wallet = MockWalletRepository();
    payment = MockPaymentRepository();
    when(() => auth.sessionExpired).thenAnswer((_) => const Stream.empty());
    when(() => auth.hasSession()).thenAnswer((_) async => false);
    when(() => auth.logout()).thenAnswer((_) async {});
    when(
      () => auth.login(
        identifier: any(named: 'identifier'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => payment.findRecipient(any()),
    ).thenAnswer((_) async => testRecipient);
    when(() => wallet.getWallet()).thenAnswer((_) async => testWallet);
    when(() => wallet.getLedger()).thenAnswer((_) async => [testEntry(1)]);
  });

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WalletApp(
        authRepository: auth,
        walletRepository: wallet,
        paymentRepository: payment,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('signs in, shows the balance, then signs out', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(find.text('Enter your password'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'a@b.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'test-pass');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('USD 1,358.00'), findsOneWidget);
    expect(find.text('+ 42.50'), findsOneWidget);

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('opens register and validates its fields', (tester) async {
    await pumpApp(tester);

    await tester.ensureVisible(find.text('New here? Create an account'));
    await tester.tap(find.text('New here? Create an account'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pump();

    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Use at least 8 characters'), findsOneWidget);
  });

  Future<void> pumpHome(WidgetTester tester) async {
    when(() => auth.hasSession()).thenAnswer((_) async => true);
    await pumpApp(tester);
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('retries a transfer with the same key, then completes', (
    tester,
  ) async {
    final keys = <String>[];
    when(() => payment.submit(any())).thenAnswer((invocation) async {
      final draft = invocation.positionalArguments.single as PaymentDraft;
      keys.add(draft.idempotencyKey);
      if (keys.length < 3) throw const ApiException('offline');
      return testReceipt;
    });
    await pumpHome(tester);
    await tapText(tester, 'Send');

    await tester.enterText(find.byType(TextFormField).at(0), '42.505');
    expect(find.text('42.505'), findsNothing);
    await tester.enterText(find.byType(TextFormField).at(0), '42.50');
    // Pasting the full number keeps only the digits; WAL- is shown as a prefix.
    await tester.enterText(find.byType(TextFormField).at(1), 'wal-7730184526');
    expect(find.text('7730184526'), findsOneWidget);
    expect(find.text('WAL-'), findsOneWidget);
    await tapText(tester, 'Review');
    verify(() => payment.findRecipient('WAL-7730184526')).called(1);
    expect(find.text('Sara Ahmed'), findsOneWidget);
    expect(find.text('WAL-7730184526'), findsOneWidget);
    expect(find.text('USD 42.50'), findsOneWidget);

    await tapText(tester, 'Confirm');
    await tapText(tester, 'Confirm');
    expect(find.textContaining("won't be processed twice"), findsOneWidget);

    // Leaving the review and coming back is still the same payment.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Review');
    await tapText(tester, 'Confirm');

    expect(find.text('Money sent'), findsOneWidget);
    expect(find.text('TXN-9F2A41C7'), findsOneWidget);
    expect(keys, hasLength(3));
    expect(keys.toSet(), hasLength(1));

    // The system back button must not return to a form that was already paid.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('My wallet'), findsOneWidget);
    verify(() => wallet.getWallet()).called(2);
  });

  testWidgets('blocks overspending and sending to yourself', (tester) async {
    await pumpHome(tester);
    await tapText(tester, 'Send');
    await tester.enterText(find.byType(TextFormField).at(0), '1358.01');
    await tester.enterText(find.byType(TextFormField).at(1), '4821093375');
    await tapText(tester, 'Review');

    expect(find.text('This is more than your balance'), findsOneWidget);
    expect(find.text('This is your own account'), findsOneWidget);
  });

  testWidgets('does not review a transfer to an unknown account', (
    tester,
  ) async {
    when(() => payment.findRecipient(any())).thenThrow(
      const ApiException('Recipient wallet not found', statusCode: 404),
    );
    await pumpHome(tester);
    await tapText(tester, 'Send');
    await tester.enterText(find.byType(TextFormField).at(0), '10');
    await tester.enterText(find.byType(TextFormField).at(1), '123');
    await tapText(tester, 'Review');
    expect(find.text('Account numbers have 10 digits'), findsOneWidget);
    verifyNever(() => payment.findRecipient(any()));

    await tester.enterText(find.byType(TextFormField).at(1), '12a34-5678 90');
    expect(find.text('1234567890'), findsOneWidget);
    await tapText(tester, 'Review');
    verify(() => payment.findRecipient('WAL-1234567890')).called(1);

    expect(find.text('Recipient wallet not found'), findsOneWidget);
    expect(find.text('Send money'), findsOneWidget);
    expect(find.text('Confirm'), findsNothing);
  });

  testWidgets('deposits without asking for an account', (tester) async {
    when(() => payment.submit(any())).thenAnswer((_) async => testReceipt);
    await pumpHome(tester);
    await tapText(tester, 'Deposit');
    await tester.enterText(find.byType(TextFormField).at(0), '5000');
    await tapText(tester, 'Review');
    await tapText(tester, 'Confirm');
    expect(find.text('Deposit completed'), findsOneWidget);
    verifyNever(() => payment.findRecipient(any()));
    await tapText(tester, 'Done');
    expect(find.text('My wallet'), findsOneWidget);
  });

  testWidgets('copies the account number without the WAL- prefix', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await pumpHome(tester);
    await tester.tap(find.byTooltip('Copy account number'));
    await tester.pump();

    expect(copied, '4821093375');
    expect(find.text('Account number copied'), findsOneWidget);
  });

  testWidgets('keeps the header still and avoids the stretch effect', (
    tester,
  ) async {
    await pumpHome(tester);
    final signOut = find.byTooltip('Sign out');
    final before = tester.getTopLeft(signOut);

    final drag = await tester.startGesture(const Offset(195, 600));
    await drag.moveBy(const Offset(0, -80));
    await drag.moveBy(const Offset(0, -300));
    await tester.pump();

    expect(tester.getTopLeft(signOut), before);
    expect(find.byType(StretchingOverscrollIndicator), findsNothing);
    await drag.up();
    await tester.pumpAndSettle();
  });

  testWidgets('filters activity by direction', (tester) async {
    when(
      () => wallet.getLedger(),
    ).thenAnswer((_) async => [testEntry(1), testEntry(2, isCredit: false)]);
    await pumpHome(tester);
    await tapText(tester, 'See all');
    expect(find.text('Transfer received'), findsOneWidget);
    expect(find.text('Transfer sent'), findsOneWidget);

    await tapText(tester, 'Out');
    expect(find.text('Transfer received'), findsNothing);
    expect(find.text('Transfer sent'), findsOneWidget);
  });

  test('labels days', () {
    final now = DateTime(2027, 1, 1, 9);
    expect(formatDay(DateTime(2027, 1, 1, 1), now: now), 'Today');
    expect(formatDay(DateTime(2026, 12, 31, 23), now: now), 'Yesterday');
    expect(formatDay(DateTime(2026, 12, 21), now: now), '21 Dec 2026');
  });

  test('formats money', () {
    expect(formatMoney(0), '0.00');
    expect(formatMoney(999.5), '999.50');
    expect(formatMoney(1234567.891), '1,234,567.89');
  });
}
