import 'dart:async';

import 'package:dio/dio.dart';

import '../storage/token_storage.dart';
import 'api_exception.dart';

/// Talks to the wallet API and unwraps its `{success, message, data}` envelope.
class ApiClient {
  ApiClient(this._tokenStorage, {Dio? dio}) : _dio = dio ?? Dio(_options) {
    _dio.interceptors.add(
      InterceptorsWrapper(onRequest: _addToken, onError: _detectExpiredSession),
    );
  }

  /// The deployed server. For a local backend use for example
  /// `--dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1` (Android emulator).
  static const _baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://wallet-backend-otfy.onrender.com/api/v1',
  );

  /// A sleeping free Render instance takes about a minute to answer its first
  /// request, so the wait for a response is long.
  static final _options = BaseOptions(
    baseUrl: _baseUrl,
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 90),
  );

  static const _authHeader = 'Authorization';

  final Dio _dio;
  final TokenStorage _tokenStorage;
  final _sessionExpired = StreamController<void>.broadcast();

  /// Fires when the server rejects the stored token.
  Stream<void> get sessionExpired => _sessionExpired.stream;

  Future<T> get<T>(String path) => _send(() => _dio.get<dynamic>(path));

  Future<T> post<T>(
    String path, {
    required Map<String, dynamic> body,
    Map<String, String>? headers,
  }) => _send(
    () => _dio.post<dynamic>(
      path,
      data: body,
      options: Options(headers: headers),
    ),
  );

  Future<T> _send<T>(Future<Response<dynamic>> Function() request) async {
    try {
      final body = (await request()).data;
      if (body is Map && body['data'] is T) return body['data'] as T;
      throw const ApiException('Unexpected response from the server.');
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> _addToken(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokenStorage.read();
    if (token != null) options.headers[_authHeader] = 'Bearer $token';
    handler.next(options);
  }

  void _detectExpiredSession(
    DioException error,
    ErrorInterceptorHandler handler,
  ) {
    // A 401 without a token is just a wrong password on the login screen.
    final hadToken = error.requestOptions.headers.containsKey(_authHeader);
    if (error.response?.statusCode == 401 && hadToken) {
      _sessionExpired.add(null);
    }
    handler.next(error);
  }
}
