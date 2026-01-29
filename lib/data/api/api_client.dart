import 'package:dio/dio.dart';
import 'api_exception.dart';
import 'endpoints.dart';
import '../../core/services/storage_service.dart';

class ApiClient {
  late final Dio _dio;

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {"Accept": "application/json"},
      ),
    );

    // Add logging
    _dio.interceptors.add(
      LogInterceptor(requestBody: true, responseBody: true),
    );

    // Add authorization interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final storage = StorageService();
          final token = await storage.getAccessToken();
          if (token != null && !options.headers.containsKey('Authorization')) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (e, handler) async {
          if (e.response?.statusCode == 401) {
            final storage = StorageService();
            final refreshToken = await storage.getRefreshToken();

            if (refreshToken != null) {
              try {
                // Separate Dio instance for refresh to avoid interceptor loop
                final refreshDio = Dio(
                  BaseOptions(baseUrl: ApiEndpoints.baseUrl),
                );
                final response = await refreshDio.post(
                  ApiEndpoints.refreshToken,
                  data: {"refresh": refreshToken},
                );

                if (response.statusCode == 200 && response.data != null) {
                  final newAccess = response.data['access'];
                  final newRefresh = response.data['refresh'] ?? refreshToken;

                  if (newAccess != null) {
                    await storage.saveTokens(
                      accessToken: newAccess,
                      refreshToken: newRefresh,
                    );

                    // Retry the original request with new token
                    e.requestOptions.headers['Authorization'] =
                        'Bearer $newAccess';
                    final retryResponse = await _dio.fetch(e.requestOptions);
                    return handler.resolve(retryResponse);
                  }
                }
              } catch (refreshError) {
                // Only clear tokens if it is a response error (likely invalid refresh token)
                // Do NOT clear on network errors (timeouts, etc.)
                if (refreshError is DioException &&
                    refreshError.type == DioExceptionType.badResponse) {
                  await storage.clearTokens();
                }
                // If it's a network error, keep tokens so user isn't logged out violently
              }
            }
          }
          return handler.next(e);
        },
      ),
    );
  }

  Future<Response> post(String path, dynamic data, {Options? options}) async {
    try {
      final response = await _dio.post(path, data: data, options: options);
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw NetworkException("Something went wrong. Please try again.");
    }
  }

  Future<Response> get(String path, {Options? options}) async {
    try {
      final response = await _dio.get(path, options: options);
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw NetworkException("Something went wrong. Please try again.");
    }
  }

  Future<Response> patch(String path, dynamic data, {Options? options}) async {
    try {
      final response = await _dio.patch(path, data: data, options: options);
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw NetworkException("Something went wrong. Please try again.");
    }
  }

  Future<Response> delete(String path, {Options? options}) async {
    try {
      final response = await _dio.delete(path, options: options);
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw NetworkException("Something went wrong. Please try again.");
    }
  }

  ApiException _handleDioError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return NetworkException("Connection timeout. Please try again.");
    }

    if (e.response != null) {
      final status = e.response?.statusCode ?? 0;
      final dynamic data = e.response?.data;
      String message = "Something went wrong";

      if (data is Map) {
        message = data["message"] ?? data["detail"] ?? "Something went wrong";
      } else if (data is String) {
        // Check if message is HTML
        if (data.trim().startsWith("<!DOCTYPE html>") ||
            data.trim().startsWith("<html")) {
          message = "Endpoint not found (404) or Server Error";
        } else {
          message = data;
        }
      } else if (data is List && data.isNotEmpty) {
        message = data.first.toString();
      }

      if (status == 400)
        return BadRequestException(message, statusCode: status);
      if (status == 401)
        return UnauthorizedException("Invalid credentials", statusCode: status);
      if (status >= 500)
        return ServerException("Server error", statusCode: status);

      return ApiException(message, statusCode: status);
    }

    return NetworkException("No internet connection");
  }
}
