import '../services/local_storage.dart';

class SessionManager {
  SessionManager._();
  static final SessionManager instance = SessionManager._();

  static const _kCustomerId = 'customerId';
  static const _kEmail = 'email';

  String? customerId;
  String? email;

  bool get isLoggedIn => customerId != null && customerId!.isNotEmpty;

  Future<void> loadFromPrefs() async {
    customerId = LocalStorage.getString(_kCustomerId);
    email = LocalStorage.getString(_kEmail);
  }

  Future<void> saveLogin({required String customerId, required String email}) async {
    this.customerId = customerId;
    this.email = email;
    await LocalStorage.setString(_kCustomerId, customerId);
    await LocalStorage.setString(_kEmail, email);
  }

  Future<void> logout() async {
    customerId = null;
    email = null;
    await LocalStorage.remove(_kCustomerId);
    await LocalStorage.remove(_kEmail);
  }
}
