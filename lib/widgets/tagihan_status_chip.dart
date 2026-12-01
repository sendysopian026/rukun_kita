import 'package:flutter/material.dart';
import '../models/tagihan.dart';
import '../utils/app_theme.dart';

class TagihanStatusChip extends StatelessWidget {
  final TagihanStatus status;
  const TagihanStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final Color color = switch (status) {
      TagihanStatus.belum => const Color(0xFFB91C1C),
      TagihanStatus.menunggu => AppColors.amber,
      TagihanStatus.lunas => AppColors.teal,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}