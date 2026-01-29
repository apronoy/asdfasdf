class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class BadRequestException extends ApiException {
  BadRequestException(String message, {int? statusCode})
      : super(message, statusCode: statusCode);
}

class UnauthorizedException extends ApiException {
  UnauthorizedException(String message, {int? statusCode})
      : super(message, statusCode: statusCode);
}

class ServerException extends ApiException {
  ServerException(String message, {int? statusCode})
      : super(message, statusCode: statusCode);
}

class NetworkException extends ApiException {
  NetworkException(String message) : super(message);
}

class FormatExceptionCustom extends ApiException {
  FormatExceptionCustom(String message) : super(message);
}
