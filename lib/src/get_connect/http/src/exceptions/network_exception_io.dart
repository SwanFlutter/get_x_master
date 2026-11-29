import 'dart:io';

import 'exceptions.dart';

NetworkException? classifyPlatformNetworkException(
  Object error,
  Uri? uri,
  StackTrace? stackTrace,
) => switch (error) {
  SocketException(:final message, :final osError) => NetworkException(
    'Network connection failed: $message',
    uri: uri,
    errorType: _classifySocketError(message, osError?.message ?? ''),
    stackTrace: stackTrace,
  ),
  HandshakeException(:final message) => NetworkException(
    'SSL/TLS handshake failed: $message',
    uri: uri,
    errorType: NetworkErrorType.sslHandshakeFailed,
    stackTrace: stackTrace,
  ),
  CertificateException(:final message) => NetworkException(
    'Certificate verification failed: $message',
    uri: uri,
    errorType: NetworkErrorType.sslHandshakeFailed,
    stackTrace: stackTrace,
  ),
  _ => null,
};

NetworkErrorType _classifySocketError(String message, String osError) {
  final text = message.toLowerCase();
  final osText = osError.toLowerCase();
  if (text.contains('no route to host') ||
      text.contains('network is unreachable') ||
      osText.contains('no internet')) {
    return NetworkErrorType.noInternet;
  }
  if (text.contains('failed host lookup') ||
      text.contains('getaddrinfo') ||
      osText.contains('name or service not known')) {
    return NetworkErrorType.dnsLookupFailed;
  }
  if (text.contains('connection refused') ||
      osText.contains('connection refused')) {
    return NetworkErrorType.connectionRefused;
  }
  if (text.contains('connection reset') ||
      osText.contains('connection reset')) {
    return NetworkErrorType.connectionReset;
  }
  return NetworkErrorType.unknown;
}
