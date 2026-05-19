// lib/features/chat_bot/presentation/widgets/chat_input.dart
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class ChatInput extends StatefulWidget {
  final ValueChanged<String> onSend;
  final bool enabled;

  const ChatInput({super.key, required this.onSend, this.enabled = true});

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() {
      final has = _ctrl.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  void _send() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    widget.onSend(text);
    _ctrl.clear();
    setState(() => _hasText = false);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Divider(height: 1, color: AppColors.borderLight),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.inputBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border, width: 1.5),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Search icon
                    const Padding(
                      padding: EdgeInsets.fromLTRB(14, 0, 0, 10),
                      child: Icon(Icons.search_rounded,
                          color: AppColors.textTertiary, size: 20),
                    ),
                    // Text field
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        focusNode: _focus,
                        enabled: widget.enabled,
                        maxLines: 5,
                        minLines: 1,
                        textInputAction: TextInputAction.newline,
                        keyboardType: TextInputType.multiline,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                          height: 1.5,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Show my jobs of AI Architect...',
                          hintStyle: TextStyle(
                              color: AppColors.textTertiary, fontSize: 14),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 10, vertical: 10),
                          isDense: true,
                        ),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    // Voice button
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 0, 6, 7),
                      child: IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.graphic_eq_rounded,
                            color: AppColors.primary, size: 22),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                            minWidth: 32, minHeight: 32),
                        splashRadius: 18,
                      ),
                    ),
                    // Send button
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 0, 8, 7),
                      child: GestureDetector(
                        onTap: _hasText && widget.enabled ? _send : null,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _hasText && widget.enabled
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                          child: const Icon(Icons.send_rounded,
                              color: Colors.white, size: 17),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Bottom navigation
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 4, 0, 0),
              child: Row(
                children: [
                  _NavItem(icon: Icons.article_outlined, label: 'Feed', active: false),
                  _NavItem(icon: Icons.description_outlined, label: 'CV Builder', active: true),
                  _NavItem(icon: Icons.assignment_turned_in_outlined, label: 'CV Optimiser', active: false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  const _NavItem(
      {required this.icon, required this.label, required this.active});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              Icon(icon,
                  size: 24,
                  color: active ? AppColors.primary : AppColors.textTertiary),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: active ? AppColors.primary : AppColors.textTertiary,
                  fontWeight:
                      active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
