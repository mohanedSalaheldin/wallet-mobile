import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../data/payment_repository.dart';
import '../data/recipient.dart';

part 'recipient_state.dart';

/// Checks who owns an account before the transfer is reviewed.
class RecipientCubit extends Cubit<RecipientState> {
  RecipientCubit(this._repository) : super(const RecipientIdle());

  final PaymentRepository _repository;

  /// Returns null when the lookup failed; the state then holds the reason.
  Future<Recipient?> find(String accountNumber) async {
    if (state is RecipientLoading) return null;
    emit(const RecipientLoading());

    Recipient? recipient;
    String? errorMessage;
    try {
      recipient = await _repository.findRecipient(accountNumber);
    } on ApiException catch (error) {
      errorMessage = error.message;
    } on Exception catch (error, stackTrace) {
      addError(error, stackTrace);
      errorMessage = 'Something went wrong. Try again.';
    }

    if (!isClosed) emit(RecipientIdle(errorMessage));
    return recipient;
  }
}
