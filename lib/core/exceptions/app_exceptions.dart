/// Typed exceptions thrown at the data or infrastructure layer.
sealed class AppException implements Exception {
  const AppException(this.message, {this.code, this.cause});

  final String message;
  final String? code;
  final Object? cause;

  @override
  String toString() => '$runtimeType(code: $code, message: $message)';
}

final class NetworkException extends AppException {
  const NetworkException([
    super.message = 'Network request failed.',
    Object? cause,
  ]) : super(code: 'network-error', cause: cause);
}

final class ServerException extends AppException {
  const ServerException(super.message, {super.code, super.cause});
}

final class AuthException extends AppException {
  const AuthException(super.message, {super.code, super.cause});
}

final class PermissionException extends AppException {
  const PermissionException(super.message, {super.code, super.cause});
}

final class ConfigurationException extends AppException {
  const ConfigurationException(super.message, {super.code, super.cause});
}
