import '../api/http_manager.dart';
import 'session.dart';

class AuthRepository {
  AuthRepository(this._http);
  final HttpManager _http;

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

  Future<void> logout() async {
    await _http.postAuth('auth/logout');
  }
}
