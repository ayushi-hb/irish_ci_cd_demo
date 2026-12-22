class AppExceptions implements Exception {
  final prefix;

  AppExceptions([this.prefix]);

  @override
  String toString() {
    return "$prefix";
  }
}

class ConnectionExceptions extends AppExceptions {
  ConnectionExceptions([String? message]) : super('No Internet');
}

class ConnectionTimeoutException extends AppExceptions {
  ConnectionTimeoutException([String? message]) : super('Request Timeout');
}

class ConnectionException extends AppExceptions {
  ConnectionException([String? message]) : super('No Internet Connection!!!');
}

class InvalidUrlException extends AppExceptions {
  InvalidUrlException([String? message]) : super('Url Not Found!!!');
}

class InternalServerException extends AppExceptions {
  InternalServerException([String? message])
      : super('Internal Server Error!!!');
}

class BadResponseException extends AppExceptions {
  BadResponseException([String? message])
      : super('Bad Response Error!!! Check Api URL or parameters are invalid');
}
