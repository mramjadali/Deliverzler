import 'package:deliverzler/core/errors/failures.dart';
import 'package:deliverzler/core/exceptions/app_exceptions.dart';

/// Maps data/infrastructure exceptions to user-safe domain [Failure]s.
abstract final class ErrorMapper {
  static Failure mapException(Object error) {
    return switch (error) {
      NetworkException() => NetworkFailure(error.message),
      AuthException() => AuthFailure(error.message, code: error.code),
      PermissionException() => PermissionFailure(
        error.message,
        code: error.code,
      ),
      ConfigurationException() => ConfigurationFailure(
        error.message,
        code: error.code,
      ),
      ServerException() => ServerFailure(error.message, code: error.code),
      _ => const UnexpectedFailure(),
    };
  }
}
