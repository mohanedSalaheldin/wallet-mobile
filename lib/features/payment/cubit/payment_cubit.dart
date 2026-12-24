import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../data/payment_draft.dart';
import '../data/payment_receipt.dart';
import '../data/payment_repository.dart';

part 'payment_state.dart';

class PaymentCubit extends Cubit<PaymentState> {
  PaymentCubit(this._repository, this.draft) : super(const PaymentReady());

  final PaymentRepository _repository;
  final PaymentDraft draft;

  Future<void> confirm() async {
    if (state is! PaymentReady) return;
    emit(const PaymentSubmitting());
    final result = await _submit();
    if (!isClosed) emit(result);
  }

  Future<PaymentState> _submit() async {
    try {
      return PaymentCompleted(await _repository.submit(draft));
    } on ApiException catch (error) {
      // Without an answer from the server the payment may have gone through.
      return PaymentReady(
        error.isOutcomeUnknown
            ? "Couldn't confirm the payment. Try again, "
                  "it won't be processed twice."
            : error.message,
      );
    } on Exception catch (error, stackTrace) {
      addError(error, stackTrace);
      return const PaymentReady('Something went wrong. Try again.');
    }
  }
}
