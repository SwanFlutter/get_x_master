import 'dart:io' as io;

import 'package:flutter_test/flutter_test.dart';
import 'package:get_x_master/get_x_master.dart';
import 'package:http_parser/http_parser.dart';

void main() {
  test('Retry-After accepts both seconds and an HTTP date', () {
    TooManyRequestsException errorFor(String value) =>
        ExceptionHandler.fromResponse(
          Response<void>(statusCode: 429, headers: {'retry-after': value}),
        ) as TooManyRequestsException;

    expect(errorFor('10').retryAfter, const Duration(seconds: 10));
    final later = DateTime.now().add(const Duration(minutes: 1));
    expect(
      errorFor(formatHttpDate(later)).retryAfter?.inSeconds,
      inInclusiveRange(58, 60),
    );
    expect(errorFor('invalid date').retryAfter, isNull);
  });

  test('native socket and TLS exceptions still retain their error types', () {
    final uri = Uri.parse('https://example.test');
    final stack = StackTrace.current;
    final error = ExceptionHandler.fromException(
      const io.SocketException('Connection refused'),
      uri: uri,
      stackTrace: stack,
    ) as NetworkException;
    expect(error.errorType, NetworkErrorType.connectionRefused);
    expect(error.uri, uri);
    expect(error.stackTrace, same(stack));
    for (final error in [io.HandshakeException(), io.CertificateException()]) {
      final failure = ExceptionHandler.fromException(error) as NetworkException;
      expect(failure.errorType, NetworkErrorType.sslHandshakeFailed);
    }
  });
}
