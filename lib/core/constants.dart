// lib/core/constants.dart

class AppConstants {
  // ── Auth ────────────────────────────────────────────────────────────────────
  static const String authUrl =
      'https://backend-v1.jobmato.com/api/auth/login';
  static const String authIdentifier = 'hackyabhay2@gmail.com';
  static const String authPassword = '191557232';
  static const String authUserType = 'private';

  // ── Chatbot ─────────────────────────────────────────────────────────────────
  static const bool isProduction = true;
  static const String baseUrl = isProduction
      ? 'https://chatbotv2.jobmato.com'
      : 'http://127.0.0.1:8000';
  static String get wsUrl => isProduction
      ? 'wss://chatbotv2.jobmato.com/ws/chat'
      : 'ws://127.0.0.1:8000/ws/chat';
  static const String resumeUploadUrl =
      'https://backend-v1.jobmato.com/api/rag/resume/upload';

  // ── Prefs keys ──────────────────────────────────────────────────────────────
  static const String tokenKey = 'auth_token';

  // ── WS events (client → server) ─────────────────────────────────────────────
  static const String evConnect = 'connect';
  static const String evSendMessage = 'send_message';
  static const String evCreateNewChat = 'create_new_chat';
  static const String evLoadMoreJobs = 'load_more_jobs';
  static const String evPing = 'ping';

  // ── WS events (server → client) ─────────────────────────────────────────────
  static const String evAuthStatus = 'auth_status';
  static const String evSessionStatus = 'session_status';
  static const String evReceiveMessage = 'receive_message';
  static const String evTypingStatus = 'typing_status';
  static const String evError = 'error';

  // ── Responsive breakpoints ──────────────────────────────────────────────────
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;

  // ── Reconnect ───────────────────────────────────────────────────────────────
  static const int pingIntervalSeconds = 25;
  static const int maxReconnectDelaySeconds = 30;
}
