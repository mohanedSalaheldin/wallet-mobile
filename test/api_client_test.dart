import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_mobile/core/network/api_client.dart';
import 'package:wallet_mobile/core/network/api_exception.dart';

import 'fakes.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.status, this.body);

  /// 0 simulates being offline.
  final int status;
  final Object? body;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    if (status == 0) throw const FormatException('offline');
    return ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

(ApiClient, _StubAdapter) _build(int status, Object? body, {String? token}) {
  final adapter = _StubAdapter(status, body);
  final dio = Dio(BaseOptions(baseUrl: 'http://test'))
    ..httpClientAdapter = adapter;
  return (ApiClient(FakeTokenStorage(token), dio: dio), adapter);
}

Matcher _throwsApi(String message, [int? statusCode]) => throwsA(
  isA<ApiException>()
      .having((e) => e.message, 'message', contains(message))
      .having((e) => e.statusCode, 'statusCode', statusCode),
);

void main() {
  test('sends the token and unwraps data', () async {
    final (api, adapter) = _build(200, {
      'success': true,
      'data': {'id': 1},
    }, token: 'abc');

    expect(await api.get<Map<String, dynamic>>('/x'), {'id': 1});
    expect(adapter.lastRequest!.headers['Authorization'], 'Bearer abc');
  });

  test('surfaces the server message', () async {
    final (api, _) = _build(409, {'message': 'Email is already registered'});

    await expectLater(
      api.get<Object>('/x'),
      _throwsApi('Email is already registered', 409),
    );
  });

  test('explains a connection failure', () async {
    final (api, _) = _build(0, null);

    await expectLater(
      api.get<Object>('/x'),
      _throwsApi("Couldn't reach the server"),
    );
  });

  test('reports an expired session only when a token was sent', () async {
    for (final (token, expected) in [('abc', 1), (null, 0)]) {
      final (api, _) = _build(401, null, token: token);
      var events = 0;
      api.sessionExpired.listen((_) => events++);

      await expectLater(
        api.get<Object>('/x'),
        _throwsApi('Something went wrong', 401),
      );
      await pumpEventQueue();

      expect(events, expected);
    }
  });
}
