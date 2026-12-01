import 'package:flutter/material.dart';
import '../models/surat.dart';
import '../utils/app_theme.dart';

class SuratStatusChip extends StatelessWidget {
  final SuratStatus status;
  const SuratStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final Color color = switch (status) {
      SuratStatus.menunggu => AppColors.amber,
      SuratStatus.disetujui => AppColors.teal,
      SuratStatus.ditolak => const Color(0xFFB91C1C),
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