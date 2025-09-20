import 'dart:async';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:dartz/dartz.dart';
import '../../domain/failures/failures.dart';

class NetworkService {
  final Dio _dio;
  final Logger _logger;

  NetworkService({
    required Dio dio,
    required Logger logger,
  })  : _dio = dio,
        _logger = logger;

  // Base API URL - should be configured via environment
  static const String _baseUrl = 'https://api.openai.com/v1';

  Future<Either<Failure, Response<T>>> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      _logger.d('GET Request: $endpoint');
      final response = await _dio.get<T>(
        '$_baseUrl$endpoint',
        queryParameters: queryParameters,
        options: options,
      );
      _logger.d('GET Response: ${response.statusCode}');
      return Right(response);
    } on DioException catch (e) {
      _logger.e('GET Error: ${e.message}');
      return Left(_handleDioException(e));
    } catch (e) {
      _logger.e('GET Unknown Error: $e');
      return Left(UnknownFailure(message: 'Unexpected error occurred: $e'));
    }
  }

  Future<Either<Failure, Response<T>>> post<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      _logger.d('POST Request: $endpoint');
      final response = await _dio.post<T>(
        '$_baseUrl$endpoint',
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      _logger.d('POST Response: ${response.statusCode}');
      return Right(response);
    } on DioException catch (e) {
      _logger.e('POST Error: ${e.message}');
      return Left(_handleDioException(e));
    } catch (e) {
      _logger.e('POST Unknown Error: $e');
      return Left(UnknownFailure(message: 'Unexpected error occurred: $e'));
    }
  }

  Future<Either<Failure, Response<T>>> put<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      _logger.d('PUT Request: $endpoint');
      final response = await _dio.put<T>(
        '$_baseUrl$endpoint',
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      _logger.d('PUT Response: ${response.statusCode}');
      return Right(response);
    } on DioException catch (e) {
      _logger.e('PUT Error: ${e.message}');
      return Left(_handleDioException(e));
    } catch (e) {
      _logger.e('PUT Unknown Error: $e');
      return Left(UnknownFailure(message: 'Unexpected error occurred: $e'));
    }
  }

  Future<Either<Failure, Response<T>>> delete<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      _logger.d('DELETE Request: $endpoint');
      final response = await _dio.delete<T>(
        '$_baseUrl$endpoint',
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      _logger.d('DELETE Response: ${response.statusCode}');
      return Right(response);
    } on DioException catch (e) {
      _logger.e('DELETE Error: ${e.message}');
      return Left(_handleDioException(e));
    } catch (e) {
      _logger.e('DELETE Unknown Error: $e');
      return Left(UnknownFailure(message: 'Unexpected error occurred: $e'));
    }
  }

  Stream<Either<Failure, String>> postStream(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async* {
    try {
      _logger.d('POST Stream Request: $endpoint');

      final response = await _dio.post<ResponseBody>(
        '$_baseUrl$endpoint',
        data: data,
        queryParameters: queryParameters,
        options:
            (options ?? Options()).copyWith(responseType: ResponseType.stream),
      );

      if (response.data != null) {
        await for (final chunk
            in response.data!.stream.transform(StreamTransformer.fromHandlers(
          handleData: (data, sink) {
            final str = String.fromCharCodes(data);
            sink.add(str);
          },
        ))) {
          yield Right(chunk as String);
        }
      }
    } on DioException catch (e) {
      _logger.e('POST Stream Error: ${e.message}');
      yield Left(_handleDioException(e));
    } catch (e) {
      _logger.e('POST Stream Unknown Error: $e');
      yield Left(UnknownFailure(message: 'Unexpected error occurred: $e'));
    }
  }

  Failure _handleDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkFailure(
          message: 'Connection timeout. Please check your internet connection.',
          code: 'TIMEOUT',
          details: e.message,
        );

      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        switch (statusCode) {
          case 400:
            return ValidationFailure(
              message: 'Bad request. Please check your input.',
              code: 'BAD_REQUEST',
              details: e.response?.data,
            );
          case 401:
            return AuthenticationFailure(
              message: 'Authentication failed. Please check your API key.',
              code: 'UNAUTHORIZED',
              details: e.response?.data,
            );
          case 403:
            return PermissionFailure(
              message:
                  'Access forbidden. You don\'t have permission to perform this action.',
              code: 'FORBIDDEN',
              details: e.response?.data,
            );
          case 404:
            return ServerFailure(
              message: 'Resource not found.',
              code: 'NOT_FOUND',
              details: e.response?.data,
            );
          case 429:
            return ServerFailure(
              message: 'Too many requests. Please try again later.',
              code: 'RATE_LIMIT',
              details: e.response?.data,
            );
          case 500:
          case 502:
          case 503:
          case 504:
            return ServerFailure(
              message: 'Server error. Please try again later.',
              code: 'SERVER_ERROR',
              details: e.response?.data,
            );
          default:
            return ServerFailure(
              message:
                  'Server error: ${e.response?.statusMessage ?? 'Unknown error'}',
              code: 'HTTP_$statusCode',
              details: e.response?.data,
            );
        }

      case DioExceptionType.cancel:
        return NetworkFailure(
          message: 'Request was cancelled.',
          code: 'CANCELLED',
          details: e.message,
        );

      case DioExceptionType.connectionError:
        return NetworkFailure(
          message: 'Connection error. Please check your internet connection.',
          code: 'CONNECTION_ERROR',
          details: e.message,
        );

      default:
        return UnknownFailure(
          message: 'An unexpected error occurred: ${e.message}',
          code: 'UNKNOWN',
          details: e,
        );
    }
  }
}
