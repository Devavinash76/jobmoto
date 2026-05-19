// lib/features/chat_bot/presentation/widgets/welcome_screen.dart
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class WelcomeContent extends StatelessWidget {
  final ValueChanged<String> onSend;
  const WelcomeContent({super.key, required this.onSend});

  static const _sectors = ['Healthcare', 'Technology', 'Finance', 'Remote Work'];
  static const _suggestions = [
    'Show me Product Designer jobs in Noida',
    'Find Software Engineer roles in Bangalore',
    'Remote Data Analyst jobs ₹10-15 LPA',
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Hero ──────────────────────────────────────────────────────────
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo
                Center(
                  child: Column(
                    children: [
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            fontWeight: FontWeight.w900,
                            fontSize: 30,
                            letterSpacing: -1,
                            color: AppColors.textPrimary,
                          ),
                          children: [
                            TextSpan(text: 'J'),
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: _LogoOrb(),
                            ),
                            TextSpan(text: 'BMATO'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                          children: [
                            TextSpan(text: 'Your '),
                            TextSpan(
                              text: 'personalised',
                              style: TextStyle(fontStyle: FontStyle.italic),
                            ),
                            TextSpan(text: ' job assistant'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Tagline + location btn
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(
                      child: Text(
                        'Match to the jobs for your\nskillset today AND tomorrow.',
                        style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                            height: 1.5),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        border: Border.all(color: AppColors.primaryBorder),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.location_on_rounded,
                              size: 14, color: AppColors.primary),
                          SizedBox(width: 4),
                          Text('Use my location',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Sector filters
                Row(
                  children: [
                    const Text(
                      'Filter by Trending Jobs Sectors ',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary),
                    ),
                    const Text('↗',
                        style: TextStyle(
                            fontSize: 14, color: AppColors.success)),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: _sectors
                      .map((s) => GestureDetector(
                            onTap: () => onSend('Show me $s jobs'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.chipBg,
                                border: Border.all(color: AppColors.border),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(s,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMuted,
                                      fontWeight: FontWeight.w500)),
                            ),
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // ── Suggestions ───────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TRY ASKING',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textTertiary,
                      letterSpacing: 0.8),
                ),
                const SizedBox(height: 10),
                ..._suggestions.map((s) => GestureDetector(
                      onTap: () => onSend(s),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 13),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(s,
                                  style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textMuted,
                                      fontWeight: FontWeight.w500)),
                            ),
                            const Icon(Icons.arrow_forward_rounded,
                                size: 16, color: AppColors.textTertiary),
                          ],
                        ),
                      ),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _LogoOrb extends StatelessWidget {
  const _LogoOrb();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.avatarGradientStart, AppColors.avatarGradientEnd],
        ),
      ),
    );
  }
}
