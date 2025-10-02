import 'package:app_villagertracker/services/logger.dart';
import 'package:app_villagertracker/services/secure_storage.dart';
import 'package:dio/dio.dart';

class ErrorHandlerInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    String errorMessage = 'An unexpected error occurred.';

    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout) {
      errorMessage = 'Request Timeout. Please check your network connection.';
    } else if (err.type == DioExceptionType.connectionError) {
      errorMessage =
          'Connection Error. Please check your internet connectivity.';
    } else {
      final responseData = err.response?.data;
      if (responseData is Map &&
          responseData.containsKey('error') &&
          responseData['error'] == true) {
        if (responseData.containsKey('message')) {
          errorMessage = responseData['message'].toString();
        }
      } else {
        switch (err.response?.statusCode) {
          case 400:
            errorMessage = 'Bad Request.';
            break;
          case 401:
            errorMessage = 'Unauthorized.';
            break;
          case 403:
            errorMessage = 'Forbidden.';
            break;
          case 404:
            errorMessage = 'Not Found.';
            break;
          case 500:
            errorMessage = 'Internal Server Error.';
            break;
          case 503:
            errorMessage = 'Service Unavailable.';
            break;
        }
      }
    }

    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: errorMessage,
      ),
    );
  }
}

class TokenInterceptor extends Interceptor {
  final List<String> excluding;

  TokenInterceptor({required this.excluding});

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      if (!excluding.contains(options.path)) {
        final token = await AuthStorage.instance.getAccessToken();
        final AppLogger logger = AppLogger();
        if (token != null && token.isNotEmpty) {
          options.headers["Authorization"] = "Bearer $token";
        }
      }
    } catch (e) {
      final AppLogger logger = AppLogger();
      logger.e("Tokens Error: $e", error: e);
    }
    handler.next(options);
  }
}
