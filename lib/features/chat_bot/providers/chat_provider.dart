// lib/features/chat_bot/providers/chat_provider.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/auth_service.dart';
import '../../../core/constants.dart';
import '../../../core/websocket/websocket_manager.dart'
    as ws;
import '../model/chat_state.dart';
import '../model/message.dart';

final chatProvider =
    StateNotifierProvider<ChatNotifier, ChatState>((ref) => ChatNotifier());

class ChatNotifier extends StateNotifier<ChatState> {
  ChatNotifier() : super(const ChatState()) {
    _init();
  }

  final _wsManager = ws.WebSocketManager();
  StreamSubscription? _msgSub;
  StreamSubscription? _connSub;

  // ── Init ────────────────────────────────────────────────────────────────────
  Future<void> _init() async {
    state = state.copyWith(connectionState: ConnectionState.connecting);
    final token = await AuthService.getOrFetchToken();
    if (token == null) {
      state = state.copyWith(
        connectionState: ConnectionState.disconnected,
        errorMessage: 'Authentication failed. Check credentials.',
      );
      return;
    }
    state = state.copyWith(authToken: token);
    _listenWs();
    await _wsManager.connect(AppConstants.wsUrl, token);
  }

  void _listenWs() {
    _connSub = _wsManager.connectionStateStream.listen((s) {
      ConnectionState cs;
      switch (s) {
        case ws.WsConnectionState.authenticated:
          cs = ConnectionState.authenticated;
          break;
        case ws.WsConnectionState.connected:
          cs = ConnectionState.connected;
          break;
        case ws.WsConnectionState.connecting:
          cs = ConnectionState.connecting;
          break;
        default:
          cs = ConnectionState.disconnected;
      }
      state = state.copyWith(connectionState: cs);
    });

    _msgSub = _wsManager.messageStream.listen(_handleServerEvent);
  }

  void _handleServerEvent(Map<String, dynamic> json) {
    final event = json['event'] as String?;
    final data = json['data'] as Map<String, dynamic>? ?? {};

    switch (event) {
      case AppConstants.evSessionStatus:
        state = state.copyWith(currentSessionId: data['session_id']?.toString());
        break;

      case AppConstants.evTypingStatus:
        final typing = data['isTyping'] == true;
        // Remove any existing typing placeholder
        final msgs = state.messages
            .where((m) => m.type != MessageType.typing)
            .toList();
        if (typing) msgs.add(ChatMessage.typing());
        state = state.copyWith(messages: msgs, isTyping: typing);
        break;

      case AppConstants.evReceiveMessage:
        _handleReceiveMessage(data);
        break;

      case AppConstants.evError:
        _removeTyping();
        _appendMessage(ChatMessage.error(
            data['message']?.toString() ?? 'An error occurred.'));
        break;

      default:
        break;
    }
  }

  void _handleReceiveMessage(Map<String, dynamic> data) {
    final isPartial = data['metadata']?['partial'] == true;
    final msgId = data['id']?.toString() ??
        DateTime.now().millisecondsSinceEpoch.toString();
    final content = data['content']?.toString() ?? '';

    if (isPartial) {
      // Streaming: accumulate into partialContent
      state = state.copyWith(
        partialMessageId: msgId,
        partialContent: content,
        isStreaming: true,
      );
    } else {
      // Complete message
      _removeTyping();
      final msg = ChatMessage.fromJson(data);

      // Update partial → full OR append
      List<ChatMessage> msgs;
      if (state.partialMessageId == msgId) {
        msgs = state.messages.map((m) => m.id == msgId ? msg : m).toList();
        // If not found (partial was separate), append
        if (!msgs.any((m) => m.id == msgId)) msgs.add(msg);
      } else {
        msgs = [...state.messages, msg];
      }

      state = state.copyWith(
        messages: msgs,
        isStreaming: false,
        clearPartial: true,
        hasMoreJobs: msg.metadata.hasMore,
        totalJobs: msg.metadata.total,
        currentPage: msg.metadata.currentPage,
      );
    }
  }

  void _removeTyping() {
    final msgs =
        state.messages.where((m) => m.type != MessageType.typing).toList();
    state = state.copyWith(messages: msgs, isTyping: false);
  }

  void _appendMessage(ChatMessage msg) {
    state = state.copyWith(messages: [...state.messages, msg]);
  }

  // ── Public API ──────────────────────────────────────────────────────────────
  void sendMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _appendMessage(ChatMessage.user(trimmed));
    if (state.connectionState == ConnectionState.authenticated) {
      _wsManager.sendEvent(AppConstants.evSendMessage, {'message': trimmed});
    } else {
      _appendMessage(ChatMessage.error('Not connected. Reconnecting…'));
      _reconnect();
    }
  }

  void loadMoreJobs(String searchQuery) {
    final nextPage = state.currentPage + 1;
    _wsManager.sendEvent(AppConstants.evLoadMoreJobs, {
      'page': nextPage,
      'searchQuery': searchQuery,
    });
    state = state.copyWith(currentPage: nextPage);
  }

  void createNewChat() {
    state = const ChatState();
    _wsManager.sendEvent(AppConstants.evCreateNewChat, {});
  }

  void _reconnect() async {
    final token = state.authToken ?? await AuthService.getOrFetchToken();
    if (token != null) {
      await _wsManager.connect(AppConstants.wsUrl, token);
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  @override
  void dispose() {
    _msgSub?.cancel();
    _connSub?.cancel();
    _wsManager.dispose();
    super.dispose();
  }
}
