import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_mobile/core/network/api_exception.dart';

void main() {
  test('says the server may be waking up when it is slow to answer', () {
    final error = ApiException.fromDio(
      DioException(
        requestOptions: RequestOptions(path: '/x'),
        type: DioExceptionType.receiveTimeout,
      ),
    );

    expect(error.message, contains('starting up'));
    // A payment may still have gone through.
    expect(error.isOutcomeUnknown, isTrue);
  });
}
