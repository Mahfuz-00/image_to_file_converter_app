abstract class Failure {
  final String message;
  const Failure(this.message);
}

class CacheFailure extends Failure {
  const CacheFailure([String message = 'Cache error']) : super(message);
}

class FileNotFoundFailure extends Failure {
  const FileNotFoundFailure([String message = 'File no longer exists'])
      : super(message);
}

class PermissionFailure extends Failure {
  const PermissionFailure([String message = 'Permission denied'])
      : super(message);
}

class UnknownFailure extends Failure {
  const UnknownFailure([String message = 'Unknown error']) : super(message);
}