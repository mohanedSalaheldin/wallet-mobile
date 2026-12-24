abstract final class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const home = '/';
  static const activity = '/activity';

  /// [deposit] and [transfer] need a `Wallet` as `extra`.
  static const deposit = '/deposit';
  static const transfer = '/transfer';

  /// Needs a `PaymentDraft` as `extra`.
  static const review = '/review';
}
