import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/warga.dart';
import '../../providers/auth_provider.dart';
import '../../providers/warga_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/warga_status_chip.dart';
import 'warga_form_screen.dart';

class WargaDetailScreen extends StatelessWidget {
  final String id;
  const WargaDetailScreen({super.key, required this.id});

  Future<void> _confirmDelete(BuildContext context, Warga w) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus data warga?'),
        content: Text('Data ${w.nama} akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    // Simpan dulu sebelum await, supaya aman dipakai sesudahnya.
    final prov = context.read<WargaProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);

    final error = await prov.remove(w.nik);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    nav.pop();
    messenger.showSnackBar(SnackBar(content: Text('Data ${w.nama} dihapus')));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.watch<WargaProvider>().byId(id);
    final canManage =
        context.watch<AuthProvider>().user?.canManageWarga ?? false;

    // Terjadi sesaat setelah data dihapus.
    if (w == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Data tidak ditemukan.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Warga'),
        actions: [
          if (canManage) ...[
            IconButton(
              tooltip: 'Ubah',
              icon: const Icon(Icons.edit_rounded),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => WargaFormScreen(warga: w),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Hapus',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => _confirmDelete(context, w),
            ),
          ],
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 36,
              backgroundColor: AppColors.teal.withValues(alpha: 0.12),
              child: Text(
                w.nama.isEmpty ? '?' : w.nama[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 30,
                  color: AppColors.teal,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              w.nama,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(child: WargaStatusChip(status: w.status)),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _InfoRow(
                      icon: Icons.badge_outlined, label: 'NIK', value: w.nik),
                  const Divider(height: 24),
                  _InfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Nomor HP',
                      value: w.phone.isEmpty ? '-' : w.phone),
                  const Divider(height: 24),
                  _InfoRow(
                      icon: Icons.home_outlined,
                      label: 'Alamat',
                      value: w.alamat),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.teal, size: 22),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.ink.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.ink,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}