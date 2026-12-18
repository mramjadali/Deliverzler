/// Base class for domain-level failures returned across repository boundaries.
sealed class Failure {
  const Failure(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => '$runtimeType(code: $code, message: $message)';
}

final class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.code});
}

final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'No internet connection. Please try again.',
  ]) : super(code: 'network-error');
}

final class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.code});
}

final class PermissionFailure extends Failure {
  const PermissionFailure(super.message, {super.code});
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.code});
}

final class ConfigurationFailure extends Failure {
  const ConfigurationFailure(super.message, {super.code});
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'An unexpected error occurred.'])
    : super(code: 'unexpected-error');
}
