class ApiExceptions implements Exception {
  final Object? message;
  final Object? prefix;
  ApiExceptions([this.message, this.prefix]);
}
