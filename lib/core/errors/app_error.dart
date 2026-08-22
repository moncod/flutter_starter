enum AppErrorType {
  network,
  timeout,
  badRequest,
  authentication,
  forbidden,
  notFound,
  validation,
  rateLimited,
  server,
  api,
  unknown,
}

class AppError implements Exception {
  const AppError(
    this.type,
    this.message, {
    this.statusCode,
    this.fieldErrors = const {},
  });

  final AppErrorType type;
  final String message;
  final int? statusCode;
  final Map<String, List<String>> fieldErrors;

  @override
  String toString() => 'AppError($type): $message';
}
