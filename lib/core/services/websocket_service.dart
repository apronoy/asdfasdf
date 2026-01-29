import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;

class ChatWebSocketService {
  WebSocketChannel? _channel;
  StreamSubscription? _subscription;
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  void connect(
    String url, {
    Function(dynamic)? onMessage,
    Function(dynamic)? onError,
    Function? onDone,
  }) {
    print("Connecting to WebSocket: $url");
    try {
      // Ensure any previous connection is closed
      disconnect();

      _channel = WebSocketChannel.connect(Uri.parse(url));
      _isConnected = true;

      _subscription = _channel!.stream.listen(
        (message) {
          try {
            print("WS Received: $message");
            if (onMessage != null) onMessage(jsonDecode(message));
          } catch (e) {
            print("Error decoding WS message: $e");
          }
        },
        onError: (error) {
          print("WS Error: $error");
          _isConnected = false;
          if (onError != null) onError(error);
        },
        onDone: () {
          print("WS Closed");
          _isConnected = false;
          if (onDone != null) onDone();
        },
        cancelOnError: false,
      );
    } catch (e) {
      print("WS Connection Exception: $e");
      _isConnected = false;
      if (onError != null) onError(e);
    }
  }

  bool sendMessage(Map<String, dynamic> message) {
    if (_channel != null && _isConnected) {
      try {
        final encoded = jsonEncode(message);
        print("WS Sending: $encoded");
        _channel!.sink.add(encoded);
        return true;
      } catch (e) {
        print("Error sending WS message: $e");
        _isConnected = false;
        return false;
      }
    } else {
      print(
        "WS Cannot send message: channel is null or not connected. isConnected: $_isConnected",
      );
      return false;
    }
  }

  void disconnect() {
    _isConnected = false;
    _subscription?.cancel();
    _subscription = null;
    if (_channel != null) {
      _channel!.sink.close(status.goingAway);
      _channel = null;
    }
  }
}
