abstract class AppException implements Exception {
  final String message;
  final String? code;
  final Object? originalError;

  const AppException({
    required this.message,
    this.code,
    this.originalError,
  });

  @override
  String toString() => '$runtimeType[$code]: $message';
}

class NetworkException extends AppException {
  const NetworkException({required super.message, super.code, super.originalError});
}

class AuthException extends AppException {
  const AuthException({required super.message, super.code, super.originalError});
}

class DatabaseException extends AppException {
  const DatabaseException({required super.message, super.code, super.originalError});
}

class StorageException extends AppException {
  const StorageException({required super.message, super.code, super.originalError});
}

class GeminiException extends AppException {
  const GeminiException({required super.message, super.code, super.originalError});
}

class ValidationException extends AppException {
  const ValidationException({required super.message, super.code, super.originalError});
}

class LocationException extends AppException {
  const LocationException({required super.message, super.code, super.originalError});
}

class PermissionException extends AppException {
  const PermissionException({required super.message, super.code, super.originalError});
}

class NotFoundException extends AppException {
  const NotFoundException({required super.message, super.code, super.originalError});
}

class UnexpectedException extends AppException {
  const UnexpectedException({required super.message, super.code, super.originalError});
}
