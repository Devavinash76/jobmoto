// lib/core/websocket/websocket_manager.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as ws_status;

enum WsConnectionState {
  disconnected,
  connecting,
  connected,
  authenticated,
}

class WebSocketManager {
  WebSocketChannel? _channel;
  StreamSubscription? _subscription;
  Timer? _pingTimer;
  Timer? _reconnectTimer;

  WsConnectionState _connectionState = WsConnectionState.disconnected;
  bool _disposed = false;
  int _reconnectDelaySec = 1;
  String? _token;

  final _connectionStateController =
      StreamController<WsConnectionState>.broadcast();
  final _messageController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<WsConnectionState> get connectionStateStream =>
      _connectionStateController.stream;
  Stream<Map<String, dynamic>> get messageStream => _messageController.stream;
  WsConnectionState get connectionState => _connectionState;

  void _setConnectionState(WsConnectionState state) {
    _connectionState = state;
    if (!_connectionStateController.isClosed) {
      _connectionStateController.add(state);
    }
  }

  Future<void> connect(String wsUrl, String token) async {
    if (_disposed) return;
    _token = token;
    _setConnectionState(WsConnectionState.connecting);

    try {
      await _disconnect(reconnect: false);
      final uri = Uri.parse(wsUrl);
      _channel = WebSocketChannel.connect(uri);

      _subscription = _channel!.stream.listen(
        _onMessage,
        onError: _onError,
        onDone: () => _onDone(wsUrl),
        cancelOnError: false,
      );

      _setConnectionState(WsConnectionState.connected);
      _sendRaw({'event': 'connect', 'data': {'token': token}});
      _startPing(wsUrl);
    } catch (e) {
      debugPrint('[WS] connect error: $e');
      _setConnectionState(WsConnectionState.disconnected);
      _scheduleReconnect(wsUrl);
    }
  }

  void _onMessage(dynamic raw) {
    try {
      final json = jsonDecode(raw as String) as Map<String, dynamic>;
      if (!_messageController.isClosed) {
        _messageController.add(json);
      }
      if (json['event'] == 'auth_status') {
        final data = json['data'] as Map<String, dynamic>;
        if (data['status'] == 'success') {
          _setConnectionState(WsConnectionState.authenticated);
          _reconnectDelaySec = 1;
        } else {
          _setConnectionState(WsConnectionState.disconnected);
        }
      }
    } catch (e) {
      debugPrint('[WS] parse error: $e');
    }
  }

  void _onError(Object error) {
    debugPrint('[WS] error: $error');
    _setConnectionState(WsConnectionState.disconnected);
  }

  void _onDone(String wsUrl) {
    debugPrint('[WS] connection closed');
    if (!_disposed) {
      _setConnectionState(WsConnectionState.disconnected);
      _scheduleReconnect(wsUrl);
    }
  }

  void _scheduleReconnect(String wsUrl) {
    if (_disposed) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(Duration(seconds: _reconnectDelaySec), () {
      if (!_disposed && _token != null) {
        connect(wsUrl, _token!);
      }
    });
    _reconnectDelaySec = (_reconnectDelaySec * 2).clamp(1, 30);
  }

  void _startPing(String wsUrl) {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(const Duration(seconds: 25), (_) {
      if (_connectionState == WsConnectionState.authenticated) {
        sendEvent('ping', {});
      }
    });
  }

  void sendEvent(String event, Map<String, dynamic> data) {
    _sendRaw({'event': event, 'data': data});
  }

  void _sendRaw(Map<String, dynamic> payload) {
    try {
      if (_channel != null) {
        _channel!.sink.add(jsonEncode(payload));
      }
    } catch (e) {
      debugPrint('[WS] send error: $e');
    }
  }

  Future<void> _disconnect({bool reconnect = true}) async {
    _pingTimer?.cancel();
    if (!reconnect) _reconnectTimer?.cancel();
    await _subscription?.cancel();
    _subscription = null;
    try {
      await _channel?.sink.close(ws_status.normalClosure);
    } catch (_) {}
    _channel = null;
  }

  Future<void> disconnect() async {
    _disposed = true;
    await _disconnect(reconnect: false);
    await _connectionStateController.close();
    await _messageController.close();
  }

  void dispose() {
    _disposed = true;
    _pingTimer?.cancel();
    _reconnectTimer?.cancel();
    _subscription?.cancel();
    _channel?.sink.close();
  }
}
