import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as html;

import '../../../get_core/get_core.dart';
import 'socket_notifier.dart';

class BaseWebSocket {
  String url;
  html.WebSocket? socket;
  SocketNotifier? socketNotifier = SocketNotifier();
  Duration ping;
  bool isDisposed = false;
  bool allowSelfSigned;

  ConnectionStatus? connectionStatus;
  Timer? _t;
  BaseWebSocket(
    this.url, {
    this.ping = const Duration(seconds: 5),
    this.allowSelfSigned = true,
  }) {
    url = url.startsWith('https')
        ? url.replaceAll('https:', 'wss:')
        : url.replaceAll('http:', 'ws:');
  }

  void close([int? status, String? reason]) {
    // This weird code is fault of web package, they are not using null safety yet
    // See https://github.com/dart-lang/web/blob/main/web/lib/src/dom/websockets.dart#L60
    if (status != null && reason != null) {
      socket?.close(status, reason);
    } else if (status != null) {
      socket?.close(status);
    } else {
      socket?.close();
    }
  }

  // ignore: use_setters_to_change_properties
  void connect() {
    if (isDisposed ||
        socket?.readyState == html.WebSocket.CONNECTING ||
        socket?.readyState == html.WebSocket.OPEN) {
      return;
    }

    try {
      connectionStatus = ConnectionStatus.connecting;
      final connection = html.WebSocket(url)..binaryType = 'arraybuffer';
      socket = connection;
      connection.onOpen.listen((_) {
        if (!identical(socket, connection)) return;
        connectionStatus = ConnectionStatus.connected;
        _t = Timer.periodic(ping, (_) {
          if (connection.readyState == html.WebSocket.OPEN) {
            connection.send(''.toJS);
          }
        });
        socketNotifier?.open();
      });

      connection.onMessage.listen((event) {
        if (!identical(socket, connection)) return;
        final data = event.data;
        if (data.isA<JSString>()) {
          socketNotifier?.notifyData((data as JSString).toDart);
        } else if (data.isA<JSArrayBuffer>()) {
          socketNotifier?.notifyData(
            (data as JSArrayBuffer).toDart.asUint8List(),
          );
        }
      });

      connection.onClose.listen((e) {
        if (!identical(socket, connection)) return;
        _t?.cancel();

        connectionStatus = ConnectionStatus.closed;
        socketNotifier?.notifyClose(Close(e.reason, e.code));
      });
      connection.onError.listen((event) {
        if (!identical(socket, connection)) return;
        _t?.cancel();
        connectionStatus = ConnectionStatus.closed;
        socketNotifier?.notifyError(Close(event.toString(), 0));
      });
    } on Exception catch (e) {
      _t?.cancel();
      connectionStatus = ConnectionStatus.closed;
      socketNotifier?.notifyError(Close(e.toString(), 500));
    }
  }

  void dispose() {
    isDisposed = true;
    _t?.cancel();
    close();
    socket = null;
    socketNotifier?.dispose();
    socketNotifier = null;
    connectionStatus = ConnectionStatus.closed;
  }

  void emit(String event, dynamic data) {
    send(jsonEncode({'type': event, 'data': data}));
  }

  void on(String event, MessageSocket message) {
    socketNotifier!.addEvents(event, message);
  }

  void onClose(CloseSocket fn) {
    socketNotifier!.addCloses(fn);
  }

  void onError(CloseSocket fn) {
    socketNotifier!.addErrors(fn);
  }

  void onMessage(MessageSocket fn) {
    socketNotifier!.addMessages(fn);
  }

  // ignore: use_setters_to_change_properties
  void onOpen(OpenSocket fn) {
    socketNotifier!.open = fn;
  }

  void send(Object data) {
    if (isDisposed) return;
    if (connectionStatus == ConnectionStatus.closed) {
      connect();
    }
    if (socket != null && socket!.readyState == html.WebSocket.OPEN) {
      socket!.send(switch (data) {
        String text => text.toJS,
        Uint8List bytes => bytes.toJS,
        List<int> bytes => Uint8List.fromList(bytes).toJS,
        _ => throw ArgumentError.value(data, 'data', 'Expected text or bytes'),
      });
    } else {
      Get.log('WebSocket not connected, message $data not sent');
    }
  }
}

enum ConnectionStatus { connecting, connected, closed }
