import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wallet_mobile/core/network/api_exception.dart';
import 'package:wallet_mobile/features/auth/cubit/auth_cubit.dart';
import 'package:wallet_mobile/features/payment/cubit/payment_cubit.dart';
import 'package:wallet_mobile/features/payment/data/payment_draft.dart';
import 'package:wallet_mobile/features/wallet/cubit/wallet_cubit.dart';

import 'fakes.dart';

void main() {
  group('AuthCubit', () {
    late MockAuthRepository repository;
    late StreamController<void> expired;

    setUp(() {
      repository = MockAuthRepository();
      expired = StreamController<void>.broadcast();
      when(() => repository.sessionExpired).thenAnswer((_) => expired.stream);
      when(() => repository.logout()).thenAnswer((_) async {});
    });

    Future<void> login() => repository.login(
      identifier: any(named: 'identifier'),
      password: any(named: 'password'),
    );

    blocTest<AuthCubit, AuthState>(
      'restores a stored session',
      setUp: () =>
          when(() => repository.hasSession()).thenAnswer((_) async => true),
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.restoreSession(),
      expect: () => const [Authenticated()],
    );

    blocTest<AuthCubit, AuthState>(
      'signs in',
      setUp: () => when(login).thenAnswer((_) async {}),
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.login(identifier: 'a', password: 'b'),
      expect: () => const [AuthLoading(), Authenticated()],
    );

    blocTest<AuthCubit, AuthState>(
      'shows why sign in failed',
      setUp: () => when(login).thenThrow(const ApiException('Bad Credentials')),
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.login(identifier: 'a', password: 'b'),
      expect: () => const [AuthLoading(), Unauthenticated('Bad Credentials')],
    );

    blocTest<AuthCubit, AuthState>(
      'signs out once when several requests find the session expired',
      build: () => AuthCubit(repository),
      seed: () => const Authenticated(),
      act: (_) => expired
        ..add(null)
        ..add(null),
      expect: () => const [
        Unauthenticated('Your session expired. Sign in again.'),
      ],
      verify: (_) => verify(() => repository.logout()).called(1),
    );
  });

  group('PaymentCubit', () {
    late MockPaymentRepository repository;
    late PaymentDraft draft;

    setUp(() {
      repository = MockPaymentRepository();
      draft = testDraft();
    });

    blocTest<PaymentCubit, PaymentState>(
      'ignores a second tap while submitting',
      setUp: () => when(
        () => repository.submit(draft),
      ).thenAnswer((_) async => testReceipt),
      build: () => PaymentCubit(repository, draft),
      act: (cubit) => [cubit.confirm(), cubit.confirm()].wait,
      expect: () => const [PaymentSubmitting(), PaymentCompleted(testReceipt)],
      verify: (_) => verify(() => repository.submit(draft)).called(1),
    );

    blocTest<PaymentCubit, PaymentState>(
      'shows why the server refused',
      setUp: () => when(
        () => repository.submit(draft),
      ).thenThrow(const ApiException('Insufficient balance', statusCode: 400)),
      build: () => PaymentCubit(repository, draft),
      act: (cubit) => cubit.confirm(),
      expect: () => const [
        PaymentSubmitting(),
        PaymentReady('Insufficient balance'),
      ],
    );

    blocTest<PaymentCubit, PaymentState>(
      'says a lost connection is safe to retry',
      setUp: () => when(
        () => repository.submit(draft),
      ).thenThrow(const ApiException('offline')),
      build: () => PaymentCubit(repository, draft),
      act: (cubit) => cubit.confirm(),
      expect: () => [
        const PaymentSubmitting(),
        isA<PaymentReady>().having(
          (state) => state.errorMessage,
          'errorMessage',
          contains("won't be processed twice"),
        ),
      ],
    );
  });

  group('WalletCubit', () {
    late MockWalletRepository repository;

    setUp(() {
      repository = MockWalletRepository();
      when(() => repository.getWallet()).thenAnswer((_) async => testWallet);
    });

    blocTest<WalletCubit, WalletState>(
      'loads the wallet and highlights the four newest entries',
      setUp: () => when(
        () => repository.getLedger(),
      ).thenAnswer((_) async => [for (var i = 0; i < 6; i++) testEntry(i)]),
      build: () => WalletCubit(repository),
      act: (cubit) => cubit.load(),
      expect: () => [
        WalletLoaded(
          wallet: testWallet,
          entries: [for (var i = 0; i < 6; i++) testEntry(i)],
        ),
      ],
      verify: (cubit) => expect(
        (cubit.state as WalletLoaded).recentEntries.map((entry) => entry.id),
        [0, 1, 2, 3],
      ),
    );

    blocTest<WalletCubit, WalletState>(
      'fails with the server message',
      setUp: () => when(
        () => repository.getLedger(),
      ).thenThrow(const ApiException('Server is down')),
      build: () => WalletCubit(repository),
      act: (cubit) => cubit.load(),
      expect: () => const [WalletFailure('Server is down')],
    );
  });
}
