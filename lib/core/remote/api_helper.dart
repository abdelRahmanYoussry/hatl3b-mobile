import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../utils/events.dart';
import 'api_config.dart';
import 'failure.dart';

/// The only gateway to the backend. Repos depend on the abstract [ApiHelper] so
/// it can be mocked in tests. Every method returns the decoded JSON body or throws a [Failure].
///
/// Token and language are added by an interceptor, so repos don't pass them on every call.
abstract class ApiHelper {
  Future<dynamic> get(String path, {Map<String, dynamic>? query});

  Future<dynamic> post(String path, {Object? data, Map<String, dynamic>? query});

  Future<dynamic> put(String path, {Object? data});

  Future<dynamic> patch(String path, {Object? data});

  Future<dynamic> delete(String path, {Object? data});
}

class DioApiHelper implements ApiHelper {
  DioApiHelper({
    required String? Function() tokenProvider,
    required String Function() langProvider,
    Dio? dio,
  }) : _dio = dio ?? Dio() {
    _dio.options = BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      headers: {'Accept': 'application/json'},
    );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = tokenProvider();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          final lang = langProvider();
          options.headers['lang'] = lang;
          options.headers['Accept-Language'] = lang;
          handler.next(options);
        },
      ),
    );
    if (kDebugMode) {
      _dio.interceptors.add(PrettyDioLogger(requestBody: true, compact: true));
    }
  }

  final Dio _dio;

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _request(() => _dio.get(path, queryParameters: query));

  @override
  Future<dynamic> post(String path, {Object? data, Map<String, dynamic>? query}) =>
      _request(() => _dio.post(path, data: data, queryParameters: query));

  @override
  Future<dynamic> put(String path, {Object? data}) => _request(() => _dio.put(path, data: data));

  @override
  Future<dynamic> patch(String path, {Object? data}) => _request(() => _dio.patch(path, data: data));

  @override
  Future<dynamic> delete(String path, {Object? data}) => _request(() => _dio.delete(path, data: data));

  Future<dynamic> _request(Future<Response<dynamic>> Function() call) async {
    try {
      final response = await call();
      return response.data;
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Failure _mapDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      default:
        final status = e.response?.statusCode;
        if (status == 401) {
          eventBus.fire(UserLoggedOutEvent());
          return const UnauthorizedFailure();
        }
        final data = e.response?.data;
        final message = data is Map && data['message'] is String ? data['message'] as String : 'server_error';
        return ServerFailure(message, status);
    }
  }
}
