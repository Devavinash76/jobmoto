// lib/features/chat_bot/presentation/screens/chat_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../model/chat_state.dart' as cs;
import '../../model/message.dart';
import '../../providers/chat_provider.dart';
import '../widgets/chat_input.dart';
import '../widgets/message_widget.dart';
import '../widgets/welcome_screen.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool animated = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollCtrl.hasClients) return;
      if (animated) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      } else {
        _scrollCtrl.jumpTo(_scrollCtrl.position.maxScrollExtent);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chatProvider);
    final notifier = ref.read(chatProvider.notifier);

    // Auto-scroll on new messages / typing
    ref.listen(chatProvider, (prev, next) {
      final prevLen = prev?.messages.length ?? 0;
      final nextLen = next.messages.length;
      if (nextLen > prevLen || next.isTyping || next.isStreaming) {
        _scrollToBottom();
      }
    });

    final showWelcome = state.messages.isEmpty &&
        !state.isTyping &&
        state.partialContent == null;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.scaffold,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // ── App Bar ────────────────────────────────────────────────────
              _ChatAppBar(
                connectionState: state.connectionState,
                onNewChat: notifier.createNewChat,
              ),

              // ── Auth error banner ─────────────────────────────────────────
              if (state.errorMessage != null)
                _ErrorBanner(
                  message: state.errorMessage!,
                  onDismiss: notifier.clearError,
                ),

              // ── Body ───────────────────────────────────────────────────────
              Expanded(
                child: showWelcome
                    ? WelcomeContent(
                        onSend: notifier.sendMessage,
                      )
                    : _MessageList(
                        scrollCtrl: _scrollCtrl,
                        state: state,
                        onLoadMore: (searchQuery) =>
                            notifier.loadMoreJobs(searchQuery),
                      ),
              ),

              // ── Input ─────────────────────────────────────────────────────
              ChatInput(
                onSend: notifier.sendMessage,
                enabled: state.connectionState ==
                        cs.ConnectionState.authenticated ||
                    state.messages.isNotEmpty,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── App Bar ───────────────────────────────────────────────────────────────────
class _ChatAppBar extends StatelessWidget {
  final cs.ConnectionState connectionState;
  final VoidCallback onNewChat;

  const _ChatAppBar(
      {required this.connectionState, required this.onNewChat});

  Color get _dotColor {
    switch (connectionState) {
      case cs.ConnectionState.authenticated:
        return AppColors.green;
      case cs.ConnectionState.connected:
      case cs.ConnectionState.connecting:
        return AppColors.warning;
      default:
        return AppColors.error;
    }
  }

  String get _statusText {
    switch (connectionState) {
      case cs.ConnectionState.authenticated:
        return 'Connected';
      case cs.ConnectionState.connected:
        return 'Authenticating…';
      case cs.ConnectionState.connecting:
        return 'Connecting…';
      default:
        return 'Reconnecting…';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          // Hamburger
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.menu_rounded,
                color: AppColors.textMuted, size: 24),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          ),
          // Connection status (center)
          Expanded(
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _dotColor,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _statusText,
                    style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textTertiary,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
          // Right actions
          Row(
            children: [
              // New chat
              GestureDetector(
                onTap: onNewChat,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 6),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded,
                          size: 15, color: AppColors.primary),
                      SizedBox(width: 3),
                      Text('New',
                          style: TextStyle(
                              fontSize: 11,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Bookmark
              _AppBarBtn(
                icon: Icons.bookmark_rounded,
                color: AppColors.primary,
                onTap: () {},
              ),
              const SizedBox(width: 6),
              // Notifications
              Stack(
                children: [
                  _AppBarBtn(
                    icon: Icons.notifications_rounded,
                    color: AppColors.primary,
                    onTap: () {},
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.white, width: 1.5),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AppBarBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _AppBarBtn(
      {required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primaryLight,
        ),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }
}

// ── Message list ──────────────────────────────────────────────────────────────
class _MessageList extends StatelessWidget {
  final ScrollController scrollCtrl;
  final dynamic state;
  final ValueChanged<String> onLoadMore;

  const _MessageList({
    required this.scrollCtrl,
    required this.state,
    required this.onLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollCtrl,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
      itemCount: _itemCount(state),
      itemBuilder: (context, index) => _buildItem(context, index, state),
    );
  }

  int _itemCount(dynamic state) {
    int count = 1; // welcome banner always first
    count += (state.messages as List).length;
    if (state.partialContent != null) count++;
    return count;
  }

  Widget _buildItem(BuildContext context, int index, dynamic state) {
    // Welcome banner
    if (index == 0) return _WelcomeBanner();

    final msgIndex = index - 1;
    final msgs = state.messages as List<ChatMessage>;

    if (msgIndex < msgs.length) {
      final msg = msgs[msgIndex];
      return MessageWidget(
        message: msg,
        onLoadMore: msg.type == MessageType.jobCard
            ? () => onLoadMore(msg.metadata.searchQuery ?? '')
            : null,
        searchQuery: msg.metadata.searchQuery,
      );
    }

    // Partial streaming message
    if (state.partialContent != null) {
      return PartialMessageWidget(content: state.partialContent!);
    }

    return const SizedBox.shrink();
  }
}

class _WelcomeBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppColors.avatarGradientStart,
                  AppColors.avatarGradientEnd
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Icon(Icons.smart_toy_rounded,
                color: Colors.white, size: 18),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                  bottomLeft: Radius.circular(4),
                ),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x12000000),
                      blurRadius: 4,
                      offset: Offset(0, 1))
                ],
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome to Jobmato!',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.55),
                      children: [
                        TextSpan(text: 'How to get the best results:\n'),
                        TextSpan(
                          text:
                              '"Show me a Product Designer job with 2 years of experience, salary range ₹10–18 LPA, in Noida only."',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Error Banner ──────────────────────────────────────────────────────────────
class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onDismiss;
  const _ErrorBanner({required this.message, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.errorLight,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(message,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.error)),
          ),
          GestureDetector(
            onTap: onDismiss,
            child: const Text('Retry',
                style: TextStyle(
                    fontSize: 12,
                    color: AppColors.error,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
