import '../api/http_manager.dart';
import 'session.dart';

class AuthRepository {
  AuthRepository(this._http);
  final HttpManager _http;

  static const termsVersion = 'finance-v4.0-2026-12-10';

  Future<Session?> restore() async {
    try {
      final data = await _http.getAuth('auth/me');
      return Session.fromJson(data);
    } on ApiException catch (error) {
      if (error.code == 'UNAUTHENTICATED') return null;
      rethrow;
    }
  }

  Future<Session> login(String email, String password) async {
    final data = await _http.postAuth('auth/login', {'email': email, 'password': password});
    return Session.fromJson(data);
  }

  Future<void> register({required String name, required String email, required String password, required String termsVersion}) async {
    await _http.postAuth('auth/signup', {
      'name': name,
      'email': email,
      'password': password,
      'termsAccepted': true,
      'termsVersion': termsVersion,
    });
  }

  Future<void> recoverPassword(String email) async {
    await _http.postAuth('auth/recover', {'email': email});
  }

  Future<void> logout() async {
    await _http.postAuth('auth/logout');
  }
}
