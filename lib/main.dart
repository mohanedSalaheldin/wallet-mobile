import 'package:flutter/material.dart';

import 'app.dart';
import 'core/network/api_client.dart';
import 'core/storage/token_storage.dart';
import 'core/widgets/glass/liquid_backdrop.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/payment/data/payment_repository.dart';
import 'features/wallet/data/wallet_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await LiquidGlass.load();

  const tokenStorage = TokenStorage();
  final apiClient = ApiClient(tokenStorage);

  runApp(
    WalletApp(
      authRepository: AuthRepository(apiClient, tokenStorage),
      walletRepository: WalletRepository(apiClient),
      paymentRepository: PaymentRepository(apiClient),
    ),
  );
}
