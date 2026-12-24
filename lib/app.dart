import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_scroll_behavior.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/payment/data/payment_repository.dart';
import 'features/wallet/data/wallet_repository.dart';

class WalletApp extends StatefulWidget {
  const WalletApp({
    super.key,
    required this.authRepository,
    required this.walletRepository,
    required this.paymentRepository,
  });

  final AuthRepository authRepository;
  final WalletRepository walletRepository;
  final PaymentRepository paymentRepository;

  @override
  State<WalletApp> createState() => _WalletAppState();
}

class _WalletAppState extends State<WalletApp> {
  late final AuthCubit _authCubit = AuthCubit(widget.authRepository);
  late final GoRouter _router = createAppRouter(_authCubit);

  @override
  void initState() {
    super.initState();
    _authCubit.restoreSession();
  }

  @override
  void dispose() {
    _router.dispose();
    _authCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: widget.walletRepository),
        RepositoryProvider.value(value: widget.paymentRepository),
      ],
      child: BlocProvider.value(
        value: _authCubit,
        child: MaterialApp.router(
          title: 'Wallet',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          scrollBehavior: const AppScrollBehavior(),
          routerConfig: _router,
        ),
      ),
    );
  }
}
