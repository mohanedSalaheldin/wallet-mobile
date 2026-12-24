import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../data/auth_repository.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthInitial()) {
    _expirySubscription = _repository.sessionExpired.listen(
      (_) => _onSessionExpired(),
    );
  }

  final AuthRepository _repository;
  late final StreamSubscription<void> _expirySubscription;

  Future<void> restoreSession() async {
    try {
      emit(
        await _repository.hasSession()
            ? const Authenticated()
            : const Unauthenticated(),
      );
    } on Exception catch (error, stackTrace) {
      // Unreadable secure storage (e.g. after a device restore): sign in again.
      addError(error, stackTrace);
      emit(const Unauthenticated());
    }
  }

  Future<void> login({required String identifier, required String password}) =>
      _authenticate(
        () => _repository.login(identifier: identifier, password: password),
      );

  Future<void> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
  }) => _authenticate(
    () => _repository.register(
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      password: password,
    ),
  );

  Future<void> logout() async {
    await _repository.logout();
    emit(const Unauthenticated());
  }

  void clearError() {
    if (state is Unauthenticated) emit(const Unauthenticated());
  }

  Future<void> _authenticate(Future<void> Function() request) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    try {
      await request();
      emit(const Authenticated());
    } on ApiException catch (error) {
      emit(Unauthenticated(error.message));
    } on Exception catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(const Unauthenticated('Something went wrong. Try again.'));
    }
  }

  Future<void> _onSessionExpired() async {
    // Several requests can fail together; handle the expiry once.
    if (state is! Authenticated) return;
    emit(const Unauthenticated('Your session expired. Sign in again.'));
    await _repository.logout();
  }

  @override
  Future<void> close() async {
    await _expirySubscription.cancel();
    return super.close();
  }
}
