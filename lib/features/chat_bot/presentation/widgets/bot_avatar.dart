// lib/features/chat_bot/presentation/widgets/bot_avatar.dart
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class BotAvatar extends StatelessWidget {
  final double size;
  const BotAvatar({super.key, this.size = 34});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.avatarGradientStart, AppColors.avatarGradientEnd],
        ),
      ),
      child: Icon(Icons.smart_toy_rounded,
          color: Colors.white, size: size * 0.52),
    );
  }
}

class UserAvatar extends StatelessWidget {
  final String initials;
  final double size;
  const UserAvatar({super.key, this.initials = 'AR', this.size = 30});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary,
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: size * 0.4),
      ),
    );
  }
}
