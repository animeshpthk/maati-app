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
