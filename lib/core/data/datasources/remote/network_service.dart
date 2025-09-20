import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

@singleton
class NetworkService {
  late final Dio _dio;
  final Logger _logger;

  NetworkService(this._logger) {
    _dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _setupInterceptors();
  }

  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          _logger.d('REQUEST: ${options.method} ${options.uri}');
          _logger.d('HEADERS: ${options.headers}');
          if (options.data != null) {
            _logger.d('DATA: ${options.data}');
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          _logger.d(
              'RESPONSE: ${response.statusCode} ${response.requestOptions.uri}');
          _logger.d('DATA: ${response.data}');
          handler.next(response);
        },
        onError: (error, handler) {
          _logger.e(
              'ERROR: ${error.requestOptions.method} ${error.requestOptions.uri}');
          _logger.e('MESSAGE: ${error.message}');
          _logger.e('DATA: ${error.response?.data}');
          handler.next(error);
        },
      ),
    );
  }

  Dio get dio => _dio;

  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void removeAuthToken() {
    _dio.options.headers.remove('Authorization');
  }

  void updateBaseUrl(String baseUrl) {
    _dio.options.baseUrl = baseUrl;
  }
}
