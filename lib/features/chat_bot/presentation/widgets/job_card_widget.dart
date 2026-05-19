// lib/features/chat_bot/presentation/widgets/job_card_widget.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_theme.dart';
import '../../model/message.dart';

class JobCardWidget extends StatelessWidget {
  final JobListing job;
  final int index;

  const JobCardWidget({super.key, required this.job, this.index = 0});

  static const List<Color> _bgColors = [
    Color(0xFFE8F4FD),
    Color(0xFFEDF7EE),
    Color(0xFFFEF3E2),
    Color(0xFFF3EBFD),
  ];
  static const List<Color> _textColors = [
    Color(0xFF1565C0),
    Color(0xFF2E7D32),
    Color(0xFFE65100),
    Color(0xFF6A1B9A),
  ];

  @override
  Widget build(BuildContext context) {
    final colorIdx = index % 4;
    final initials =
        (job.companyName ?? '?').length >= 2
            ? (job.companyName ?? '?').substring(0, 2).toUpperCase()
            : (job.companyName ?? '?').toUpperCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
              color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 2))
        ],
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 20, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row
                Row(
                  children: [
                    // Company logo
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _bgColors[colorIdx],
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: Colors.black.withOpacity(0.06)),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: job.logoUrl != null
                          ? CachedNetworkImage(
                              imageUrl: job.logoUrl!,
                              fit: BoxFit.contain,
                              errorWidget: (_, __, ___) => Center(
                                child: Text(
                                  initials,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                      color: _textColors[colorIdx]),
                                ),
                              ),
                            )
                          : Center(
                              child: Text(
                                initials,
                                style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    color: _textColors[colorIdx]),
                              ),
                            ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        job.companyName ?? '',
                        style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    // Apply button
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border, width: 2),
                      ),
                      child: const Icon(Icons.arrow_forward_rounded,
                          size: 17, color: AppColors.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Job title
                Text(
                  job.title ?? '',
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary),
                ),
                const SizedBox(height: 6),
                // Highlights
                ...job.highlights.take(2).map(
                      (h) => Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(
                          '• $h',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ),
                    ),
                const SizedBox(height: 12),
                // Chips row
                Row(
                  children: [
                    _Chip(
                        icon: '📍',
                        label: job.location ?? 'Delhi'),
                    const SizedBox(width: 6),
                    _Chip(
                        icon: '💰',
                        label: job.salary ?? '₹85,000/Month',
                        green: true),
                    const SizedBox(width: 6),
                    _Chip(icon: '⭐', label: job.type ?? 'Full time'),
                    const Spacer(),
                    const Icon(Icons.bookmark,
                        color: AppColors.primary, size: 20),
                  ],
                ),
              ],
            ),
          ),
          // Source badge
          Positioned(
            top: 12,
            left: -8,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              child: Text(
                job.source ?? 'Naukri.com',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String icon;
  final String label;
  final bool green;
  const _Chip({required this.icon, required this.label, this.green = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.chipBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 11)),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: green ? AppColors.success : AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
