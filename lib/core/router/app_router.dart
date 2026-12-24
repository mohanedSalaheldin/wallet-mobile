import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/cubit/auth_cubit.dart';
import '../../features/auth/ui/login_screen.dart';
import '../../features/auth/ui/register_screen.dart';
import '../../features/payment/cubit/payment_cubit.dart';
import '../../features/payment/cubit/recipient_cubit.dart';
import '../../features/payment/data/payment_draft.dart';
import '../../features/payment/data/payment_repository.dart';
import '../../features/payment/ui/payment_form_screen.dart';
import '../../features/payment/ui/review_screen.dart';
import '../../features/wallet/cubit/wallet_cubit.dart';
import '../../features/wallet/data/wallet.dart';
import '../../features/wallet/data/wallet_repository.dart';
import '../../features/wallet/ui/activity_screen.dart';
import '../../features/wallet/ui/home_screen.dart';
import '../widgets/app_background.dart';
import 'app_routes.dart';

GoRouter createAppRouter(AuthCubit authCubit) => GoRouter(
  initialLocation: AppRoutes.splash,
  refreshListenable: _StreamListenable(authCubit.stream),
  redirect: (_, routerState) =>
      _redirect(authCubit.state, routerState.matchedLocation),
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (_, _) => const AppBackground(child: SizedBox.expand()),
    ),
    GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
    GoRoute(
      path: AppRoutes.register,
      builder: (_, _) => const RegisterScreen(),
    ),
    // Signed-in screens share one WalletCubit, discarded on sign out.
    ShellRoute(
      builder: (_, _, child) => BlocProvider(
        create: (context) =>
            WalletCubit(context.read<WalletRepository>())..load(),
        child: child,
      ),
      routes: [
        GoRoute(path: AppRoutes.home, builder: (_, _) => const HomeScreen()),
        GoRoute(
          path: AppRoutes.activity,
          builder: (_, _) => const ActivityScreen(),
        ),
        _paymentFormRoute(AppRoutes.deposit, PaymentType.deposit),
        _paymentFormRoute(AppRoutes.transfer, PaymentType.transfer),
        GoRoute(
          path: AppRoutes.review,
          redirect: _requireExtra<PaymentDraft>,
          builder: (_, state) => BlocProvider(
            create: (context) => PaymentCubit(
              context.read<PaymentRepository>(),
              state.extra! as PaymentDraft,
            ),
            child: const ReviewScreen(),
          ),
        ),
      ],
    ),
  ],
);

GoRoute _paymentFormRoute(String path, PaymentType type) => GoRoute(
  path: path,
  redirect: _requireExtra<Wallet>,
  builder: (_, state) => BlocProvider(
    create: (context) => RecipientCubit(context.read<PaymentRepository>()),
    child: PaymentFormScreen(type: type, wallet: state.extra! as Wallet),
  ),
);

/// Sends routes opened without their data (e.g. by a deep link) home.
String? _requireExtra<T>(BuildContext context, GoRouterState state) =>
    state.extra is T ? null : AppRoutes.home;

/// Every screen except login and register needs a signed-in user.
String? _redirect(AuthState authState, String location) {
  final onAuthScreen =
      location == AppRoutes.login || location == AppRoutes.register;

  return switch (authState) {
    AuthInitial() => AppRoutes.splash,
    AuthLoading() || Unauthenticated() => onAuthScreen ? null : AppRoutes.login,
    Authenticated() =>
      onAuthScreen || location == AppRoutes.splash ? AppRoutes.home : null,
  };
}

/// Lets GoRouter re-run its redirect whenever the auth state changes.
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
