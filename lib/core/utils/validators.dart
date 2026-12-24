/// Same rules as the backend, so most mistakes are caught before a request.
abstract final class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? Function(String?) required(String message) =>
      (value) => _clean(value).isEmpty ? message : null;

  static String? fullName(String? value) {
    final name = _clean(value);
    if (name.isEmpty) return 'Enter your full name';
    return name.length > 100 ? 'Use 100 characters or fewer' : null;
  }

  static String? email(String? value) =>
      _email.hasMatch(_clean(value)) ? null : 'Enter a valid email';

  static String? phone(String? value) {
    final length = _clean(value).length;
    return length >= 8 && length <= 20 ? null : 'Use 8 to 20 characters';
  }

  static String? newPassword(String? value) =>
      _clean(value).length >= 8 ? null : 'Use at least 8 characters';

  static String? note(String? value) =>
      _clean(value).length <= 255 ? null : 'Use 255 characters or fewer';

  static String _clean(String? value) => value?.trim() ?? '';
}
