import 'package:logger/logger.dart';
import 'package:flutter/foundation.dart';

class AppLogger {
  final Logger _logger;

  AppLogger()
    : _logger = Logger(
        printer: PrettyPrinter(
          methodCount: 5,
          errorMethodCount: 8,
          colors: true,
          lineLength: 120,
        ),
        level: kReleaseMode ? Level.nothing : Level.debug,
      );

  void d(dynamic message) => _logger.d(message);
  void i(dynamic message) => _logger.i(message);
  void w(dynamic message) => _logger.w(message);
  void e(dynamic message, {dynamic error, StackTrace? stackTrace}) =>
      _logger.e(message, error: error, stackTrace: stackTrace);
}
