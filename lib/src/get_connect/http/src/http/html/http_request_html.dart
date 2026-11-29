import 'dart:async' hide TimeoutException;
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart'
    show Event, EventStreamProvider, XHRGetters, XMLHttpRequest;

import '../../certificates/certificates.dart';
import '../../exceptions/exceptions.dart';
import '../../request/request.dart';
import '../../response/response.dart';
import '../interface/request_base.dart';
import '../utils/body_decoder.dart';

class HttpRequestImpl implements IClient {
  HttpRequestImpl({
    bool allowAutoSignedCert = true,
    List<TrustedCertificate>? trustedCertificates,
    this.withCredentials = false,
    String Function(Uri url)? findProxy,
  });

  final _xhrs = <XMLHttpRequest>{};
  final bool withCredentials;

  @override
  Future<Response<T>> send<T>(Request<T> request) async {
    if (_isClosed) {
      throw GetHttpException(
        'HTTP request failed. Client is already closed.',
        uri: request.url,
      );
    }

    final bytes = await request.bodyBytes.toBytes();
    if (_isClosed) {
      throw RequestCancelledException('HTTP client closed.', uri: request.url);
    }
    final requestTimeout = timeout;
    final xhr = XMLHttpRequest()
      ..open(request.method, '${request.url}', true)
      ..timeout = (requestTimeout ?? Duration.zero).inMilliseconds
      ..responseType = 'arraybuffer'
      ..withCredentials = withCredentials;

    request.headers.forEach((key, value) => xhr.setRequestHeader(key, value));

    final completed = Completer<void>();
    void fail(Object error) {
      if (!completed.isCompleted) completed.completeError(error);
    }

    final listeners = [
      xhr.onLoad.listen((_) {
        if (!completed.isCompleted) completed.complete();
      }),
      xhr.onError.listen((_) {
        fail(NetworkException('XMLHttpRequest error.', uri: request.url));
      }),
      const EventStreamProvider<Event>('timeout').forTarget(xhr).listen((_) {
        fail(
          TimeoutException(
            'Request timed out.',
            uri: request.url,
            duration: requestTimeout,
          ),
        );
      }),
      const EventStreamProvider<Event>('abort').forTarget(xhr).listen((_) {
        fail(RequestCancelledException('Request canceled.', uri: request.url));
      }),
    ];
    _xhrs.add(xhr);
    try {
      xhr.send(bytes.toJS);
      await completed.future;
      if (request.responseInterceptor != null) {
        throw GetHttpException(
          'Response interception is not supported on web.',
          uri: request.url,
        );
      }

      final responseBytes =
          (xhr.response as JSArrayBuffer?)?.toDart.asUint8List() ??
          Uint8List(0);
      final headers = xhr.responseHeaders;
      final stringBody = await bodyBytesToString(
        Stream.value(responseBytes),
        headers,
      );
      return Response<T>(
        bodyBytes: Stream.value(responseBytes),
        statusCode: xhr.status,
        request: request,
        headers: headers,
        statusText: xhr.statusText,
        body: bodyDecoded<T>(
          request,
          stringBody,
          headers['content-type'] ?? 'application/json',
        ),
        bodyString: stringBody,
      );
    } finally {
      _xhrs.remove(xhr);
      for (final listener in listeners) {
        await listener.cancel();
      }
    }
  }

  @override
  void close() {
    _isClosed = true;
    for (var xhr in _xhrs) {
      xhr.abort();
    }
    _xhrs.clear();
  }

  @override
  Duration? timeout;
  bool _isClosed = false;
}

extension on XMLHttpRequest {
  Map<String, String> get responseHeaders {
    var headers = <String, String>{};
    var headersString = getAllResponseHeaders();
    var headersList = headersString.split('\r\n');
    for (var header in headersList) {
      if (header.isEmpty) continue;

      var splitIdx = header.indexOf(': ');
      if (splitIdx == -1) continue;

      var key = header.substring(0, splitIdx).toLowerCase();
      var value = header.substring(splitIdx + 2);
      if (headers.containsKey(key)) {
        headers[key] = '${headers[key]}, $value';
      } else {
        headers[key] = value;
      }
    }
    return headers;
  }
}
