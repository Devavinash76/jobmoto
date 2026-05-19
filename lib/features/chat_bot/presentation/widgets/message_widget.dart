// lib/features/chat_bot/presentation/widgets/message_widget.dart
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../model/message.dart';
import 'bot_avatar.dart';
import 'job_card_widget.dart';
import 'resume_upload_widget.dart';
import 'typing_indicator.dart';

class MessageWidget extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback? onLoadMore;
  final String? searchQuery;

  const MessageWidget({
    super.key,
    required this.message,
    this.onLoadMore,
    this.searchQuery,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == MessageRole.user;

    switch (message.type) {
      case MessageType.typing:
        return _BotRow(
          child: const TypingIndicator(label: 'Analyzing your resume…'),
        );

      case MessageType.jobCard:
        return _JobCardRow(
          message: message,
          onLoadMore: onLoadMore,
          searchQuery: searchQuery,
        );

      case MessageType.resumeUploadRequired:
      case MessageType.uploadPrompt:
        return _BotRow(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (message.content.isNotEmpty) _TextBubble(text: message.content, isUser: false, timestamp: message.timestamp),
              ResumeUploadWidget(
                onUploaded: () {},
              ),
            ],
          ),
        );

      case MessageType.error:
        return _BotRow(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.errorLight,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
              ),
              border: Border.all(color: AppColors.errorBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.warning_amber_rounded,
                    size: 16, color: AppColors.error),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    message.content,
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.error),
                  ),
                ),
              ],
            ),
          ),
        );

      case MessageType.markdown:
        return _BotRow(
          child: Container(
            constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.botBubble,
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
            child: MarkdownBody(
              data: message.content,
              styleSheet: MarkdownStyleSheet(
                p: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    height: 1.55),
                code: const TextStyle(
                    fontSize: 12,
                    fontFamily: 'monospace',
                    backgroundColor: Color(0xFFF3F4F6)),
                codeblockDecoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        );

      default:
        // plainText
        return isUser
            ? _UserRow(
                message: message,
              )
            : _BotRow(
                child: _TextBubble(
                    text: message.content,
                    isUser: false,
                    timestamp: message.timestamp),
              );
    }
  }
}

// ── User row ─────────────────────────────────────────────────────────────────
class _UserRow extends StatelessWidget {
  final ChatMessage message;
  const _UserRow({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: _TextBubble(
              text: message.content,
              isUser: true,
              timestamp: message.timestamp,
            ),
          ),
          const SizedBox(width: 8),
          const UserAvatar(),
        ],
      ),
    );
  }
}

// ── Bot row wrapper ───────────────────────────────────────────────────────────
class _BotRow extends StatelessWidget {
  final Widget child;
  const _BotRow({required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const BotAvatar(),
          const SizedBox(width: 8),
          Flexible(child: child),
        ],
      ),
    );
  }
}

// ── Text bubble ───────────────────────────────────────────────────────────────
class _TextBubble extends StatelessWidget {
  final String text;
  final bool isUser;
  final DateTime? timestamp;
  const _TextBubble(
      {required this.text, required this.isUser, this.timestamp});

  @override
  Widget build(BuildContext context) {
    final timeStr = timestamp != null
        ? DateFormat('hh:mm a').format(timestamp!)
        : null;
    return Column(
      crossAxisAlignment:
          isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Container(
          constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.72),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isUser ? AppColors.userBubble : AppColors.botBubble,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomRight: Radius.circular(isUser ? 4 : 18),
              bottomLeft: Radius.circular(isUser ? 18 : 4),
            ),
            border: Border.all(
                color: isUser ? AppColors.primaryBorder : AppColors.borderLight),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x12000000),
                  blurRadius: 4,
                  offset: Offset(0, 1))
            ],
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              height: 1.55,
              color: isUser ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ),
        if (timeStr != null) ...[
          const SizedBox(height: 3),
          Text(
            timeStr,
            style: const TextStyle(
                fontSize: 10, color: AppColors.textTertiary),
          ),
        ],
      ],
    );
  }
}

// ── Job card list ─────────────────────────────────────────────────────────────
class _JobCardRow extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback? onLoadMore;
  final String? searchQuery;

  const _JobCardRow(
      {required this.message, this.onLoadMore, this.searchQuery});

  @override
  Widget build(BuildContext context) {
    final jobs = message.metadata.jobs;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (message.content.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _BotRow(
                child: _TextBubble(
                    text: message.content,
                    isUser: false,
                    timestamp: message.timestamp),
              ),
            ),
          // Offset job cards to align with bot message
          Padding(
            padding: const EdgeInsets.only(left: 42),
            child: Column(
              children: [
                ...jobs.asMap().entries.map(
                      (e) => JobCardWidget(job: e.value, index: e.key),
                    ),
                if (message.metadata.hasMore) ...[
                  const SizedBox(height: 4),
                  OutlinedButton.icon(
                    onPressed: onLoadMore,
                    icon: const Icon(Icons.expand_more_rounded, size: 18),
                    label: Text(
                        'Load more jobs (${message.metadata.total - jobs.length} remaining)'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(
                          color: AppColors.border,
                          width: 1.5,
                          style: BorderStyle.solid),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      minimumSize:
                          const Size(double.infinity, 42),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Partial/streaming message ─────────────────────────────────────────────────
class PartialMessageWidget extends StatelessWidget {
  final String content;
  const PartialMessageWidget({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const BotAvatar(),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.72),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.botBubble,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                  bottomLeft: Radius.circular(4),
                ),
                border: Border.all(color: AppColors.borderLight),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x12000000),
                      blurRadius: 4,
                      offset: Offset(0, 1))
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Flexible(
                    child: Text(
                      content,
                      style: const TextStyle(
                          fontSize: 14,
                          height: 1.55,
                          color: AppColors.textPrimary),
                    ),
                  ),
                  const SizedBox(width: 4),
                  // Blinking cursor
                  _BlinkingCursor(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlinkingCursor extends StatefulWidget {
  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _ctrl,
      child: Container(
        width: 8,
        height: 14,
        margin: const EdgeInsets.only(bottom: 1),
        decoration: BoxDecoration(
          color: const Color(0xFF93C5FD),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}
