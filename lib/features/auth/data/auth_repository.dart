import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';

class AuthRepository {
  const AuthRepository(this._api, this._tokenStorage);

  final ApiClient _api;
  final TokenStorage _tokenStorage;

  Stream<void> get sessionExpired => _api.sessionExpired;

  Future<bool> hasSession() async => await _tokenStorage.read() != null;

  Future<void> login({required String identifier, required String password}) =>
      _authenticate('/auth/login', {
        'identifier': identifier.trim(),
        'password': password,
      });

  Future<void> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
  }) => _authenticate('/auth/register', {
    'fullName': fullName.trim(),
    'email': email.trim(),
    'phoneNumber': phoneNumber.trim(),
    'password': password,
  });

  Future<void> logout() => _tokenStorage.clear();

  Future<void> _authenticate(String path, Map<String, dynamic> body) async {
    final data = await _api.post<Map<String, dynamic>>(path, body: body);
    await _tokenStorage.save(data['token'] as String);
  }
}
