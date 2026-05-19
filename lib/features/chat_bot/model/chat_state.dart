// lib/features/chat_bot/model/chat_state.dart
import 'message.dart';

enum ConnectionState {
  disconnected,
  connecting,
  connected,
  authenticated,
}

class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final bool isTyping;
  final bool isStreaming;
  final String? currentSessionId;
  final ConnectionState connectionState;
  final String? errorMessage;
  final String? authToken;
  final bool hasMoreJobs;
  final int currentPage;
  final int totalJobs;
  final String? partialMessageId;
  final String? partialContent;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.isTyping = false,
    this.isStreaming = false,
    this.currentSessionId,
    this.connectionState = ConnectionState.disconnected,
    this.errorMessage,
    this.authToken,
    this.hasMoreJobs = false,
    this.currentPage = 1,
    this.totalJobs = 0,
    this.partialMessageId,
    this.partialContent,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    bool? isTyping,
    bool? isStreaming,
    String? currentSessionId,
    ConnectionState? connectionState,
    String? errorMessage,
    String? authToken,
    bool? hasMoreJobs,
    int? currentPage,
    int? totalJobs,
    String? partialMessageId,
    String? partialContent,
    bool clearError = false,
    bool clearPartial = false,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      isTyping: isTyping ?? this.isTyping,
      isStreaming: isStreaming ?? this.isStreaming,
      currentSessionId: currentSessionId ?? this.currentSessionId,
      connectionState: connectionState ?? this.connectionState,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      authToken: authToken ?? this.authToken,
      hasMoreJobs: hasMoreJobs ?? this.hasMoreJobs,
      currentPage: currentPage ?? this.currentPage,
      totalJobs: totalJobs ?? this.totalJobs,
      partialMessageId:
          clearPartial ? null : partialMessageId ?? this.partialMessageId,
      partialContent:
          clearPartial ? null : partialContent ?? this.partialContent,
    );
  }
}
