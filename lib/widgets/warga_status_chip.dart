import 'package:flutter/material.dart';
import '../models/warga.dart';
import '../utils/app_theme.dart';

class WargaStatusChip extends StatelessWidget {
  final WargaStatus status;
  const WargaStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final Color color = switch (status) {
      WargaStatus.tetap => AppColors.teal,
      WargaStatus.kontrak => AppColors.amber,
      WargaStatus.pindah => Colors.grey,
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