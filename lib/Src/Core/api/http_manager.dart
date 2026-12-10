import 'package:dio/dio.dart';
import 'package:dio/browser.dart';
import '../config/app_config.dart';

class HttpManager {
  HttpManager(AppConfig config)
      : _dio = Dio(BaseOptions(
          baseUrl: '${config.apiBaseUrl}/',
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 30),
          headers: const {'Content-Type': 'application/json'},
        )) {
    _dio.httpClientAdapter = BrowserHttpClientAdapter()..withCredentials = true;
  }

  final Dio _dio;
  String? _csrfToken;

  Future<void> prepareCsrf() async {
    final response = await _dio.get<Map<String, dynamic>>('auth/csrf');
    _csrfToken = response.data?['data']?['csrfToken']?.toString();
  }

  Future<Map<String, dynamic>> postAuth(String path, [Map<String, dynamic> body = const {}]) async {
    if (_csrfToken == null) await prepareCsrf();
    return _post(path, body);
  }

  Future<Map<String, dynamic>> postFunction(String endpoint, [Map<String, dynamic> body = const {}]) async {
    if (_csrfToken == null) await prepareCsrf();
    return _post('functions/$endpoint', body);
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    final response = await _dio.post<Map<String, dynamic>>(
      path,
      data: body,
      options: Options(headers: _csrfToken == null ? null : {'x-csrf-token': _csrfToken}),
    );
    final transport = response.data;
    if (transport == null) throw const FormatException('Resposta vazia da API.');
    final envelope = transport['result'] is Map<String, dynamic>
        ? transport['result'] as Map<String, dynamic>
        : transport;
    if (envelope['ok'] != true) {
      final error = (envelope['error'] as Map?)?.cast<String, dynamic>() ?? {};
      throw ApiException(error['code']?.toString() ?? 'UNKNOWN_ERROR', error['message']?.toString() ?? 'Não foi possível concluir a solicitação.', error['correlationId']?.toString());
    }
    if (envelope['csrfToken'] != null) _csrfToken = envelope['csrfToken'].toString();
    return (envelope['data'] as Map?)?.cast<String, dynamic>() ?? {};
  }

  Future<Map<String, dynamic>> getAuth(String path) async {
    final response = await _dio.get<Map<String, dynamic>>(path);
    final value = response.data ?? {};
    if (value['ok'] == false) {
      final error = (value['error'] as Map?)?.cast<String, dynamic>() ?? {};
      throw ApiException(error['code']?.toString() ?? 'UNKNOWN_ERROR', error['message']?.toString() ?? 'Falha de comunicação.', error['correlationId']?.toString());
    }
    return (value['data'] as Map?)?.cast<String, dynamic>() ?? value;
  }
}

class ApiException implements Exception {
  const ApiException(this.code, this.message, [this.correlationId]);
  final String code;
  final String message;
  final String? correlationId;
}
