import 'package:logger/logger.dart';
import '../config/env_config.dart';

class AppLogger {
  AppLogger._();

  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
    level: EnvConfig.isProduction ? Level.warning : Level.trace,
  );

  static void d(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.d(message, error: error, stackTrace: stackTrace);

  static void i(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.i(message, error: error, stackTrace: stackTrace);

  static void w(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.w(message, error: error, stackTrace: stackTrace);

  static void e(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.e(message, error: error, stackTrace: stackTrace);

  static void gemini(String message) =>
      _logger.i('[GEMINI] $message');

  static void agent(String agentName, String message) =>
      _logger.i('[AGENT:$agentName] $message');

  static void firebase(String message) =>
      _logger.d('[FIREBASE] $message');

  static void network(String message) =>
      _logger.d('[NETWORK] $message');
}
