import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:smartbus/core/services/api_exception.dart';

typedef TokenReader = Future<String?> Function();

/// Thin wrapper around Dio: base URL, timeouts, bearer token, and mapping of
/// every failure to [ApiException].
class ApiClient {
  ApiClient({
    required String baseUrl,
    required TokenReader readToken,
    this.onUnauthorized,
    Dio? dio,
  }) : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: const Duration(seconds: 10),
              sendTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 20),
              headers: {'Accept': 'application/json'},
            )) {
    _dio.interceptors.add(_AuthInterceptor(readToken, () => onUnauthorized));
  }

  final Dio _dio;

  /// Called when an authenticated request comes back 401.
  void Function()? onUnauthorized;

  Dio get dio => _dio;

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => _dio.get<dynamic>(path, queryParameters: _clean(query)));

  Future<dynamic> post(String path,
          {Object? body, Map<String, dynamic>? headers}) =>
      _send(() => _dio.post<dynamic>(path,
          data: body ?? const <String, dynamic>{},
          options: Options(headers: headers)));

  Future<dynamic> patch(String path, {Object? body}) =>
      _send(() => _dio.patch<dynamic>(path, data: body));

  Future<Uint8List> getBytes(String path) async {
    final res = await _send(() => _dio.get<List<int>>(path,
        options: Options(
          responseType: ResponseType.bytes,
          receiveTimeout: const Duration(seconds: 40),
        )));
    return Uint8List.fromList((res as List).cast<int>());
  }

  Future<dynamic> _send(Future<Response<dynamic>> Function() call) async {
    try {
      final res = await call();
      return res.data;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  static Map<String, dynamic>? _clean(Map<String, dynamic>? q) {
    if (q == null) return null;
    final out = <String, dynamic>{};
    q.forEach((k, v) {
      if (v == null) return;
      if (v is String && v.isEmpty) return;
      out[k] = v;
    });
    return out;
  }
}

class _AuthInterceptor extends Interceptor {
  _AuthInterceptor(this.readToken, this.unauthorized);
  final TokenReader readToken;
  final void Function()? Function() unauthorized;

  @override
  Future<void> onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await readToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final hadAuth = err.requestOptions.headers.containsKey('Authorization');
    if (err.response?.statusCode == 401 && hadAuth) {
      unauthorized()?.call();
    }
    handler.next(err);
  }
}
