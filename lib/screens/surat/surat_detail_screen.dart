import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/surat.dart';
import '../../providers/auth_provider.dart';
import '../../providers/surat_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/surat_status_chip.dart';

class SuratDetailScreen extends StatelessWidget {
  final String id;
  const SuratDetailScreen({super.key, required this.id});

  Future<void> _jalankan(
    ScaffoldMessengerState messenger,
    Future<String?> Function() aksi,
    String pesanSukses,
  ) async {
    final error = await aksi();
    messenger.showSnackBar(SnackBar(content: Text(error ?? pesanSukses)));
  }

  Future<void> _tolak(BuildContext context, Surat s, String oleh) async {
    final prov = context.read<SuratProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final catatan = await showDialog<String>(
      context: context,
      builder: (_) => const _CatatanDialog(),
    );
    if (catatan == null) return;

    await _jalankan(
      messenger,
      () => prov.tolak(s.id, oleh, catatan),
      'Pengajuan ditolak',
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SuratProvider>().byId(id);
    final user = context.watch<AuthProvider>().user;
    final prov = context.read<SuratProvider>();
    final messenger = ScaffoldMessenger.of(context);

    if (s == null || user == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Pengajuan tidak ditemukan.')),
      );
    }

    final canProcess =
        user.canApproveSurat && s.status == SuratStatus.menunggu;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pengajuan')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.jenis.label,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SuratStatusChip(status: s.status),
                  const Divider(height: 28),
                  _Baris(label: 'Pemohon', value: s.nama),
                  if (s.nik.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _Baris(label: 'NIK', value: s.nik),
                  ],
                  if (s.namaUsaha != null && s.namaUsaha!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _Baris(label: 'Nama usaha', value: s.namaUsaha!),
                  ],
                  const SizedBox(height: 12),
                  _Baris(label: 'Keperluan', value: s.keperluan),
                  if (s.createdAt != null) ...[
                    const SizedBox(height: 12),
                    _Baris(label: 'Diajukan', value: tanggal(s.createdAt!)),
                  ],
                  if (s.diprosesOleh != null) ...[
                    const SizedBox(height: 12),
                    _Baris(label: 'Diproses oleh', value: s.diprosesOleh!),
                  ],
                ],
              ),
            ),
          ),
          if (s.status == SuratStatus.ditolak &&
              s.catatan != null &&
              s.catatan!.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFB91C1C).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                'Alasan penolakan: ${s.catatan}',
                style: const TextStyle(color: Color(0xFFB91C1C)),
              ),
            ),
          ],
          if (s.status == SuratStatus.disetujui) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.teal.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Pengajuan disetujui. Silakan ambil surat ke pengurus RT.',
                style: TextStyle(color: AppColors.teal),
              ),
            ),
          ],
          const SizedBox(height: 20),
          if (canProcess) ...[
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: () => _jalankan(
                  messenger,
                  () => prov.setujui(s.id, user.name),
                  'Pengajuan disetujui',
                ),
                child: const Text('Setujui'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 52,
              child: OutlinedButton(
                onPressed: () => _tolak(context, s, user.name),
                child: const Text('Tolak'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Baris extends StatelessWidget {
  final String label;
  final String value;
  const _Baris({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 104,
          child: Text(
            label,
            style: TextStyle(color: AppColors.ink.withValues(alpha: 0.6)),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}

// Dialog isian alasan penolakan. Alasan wajib diisi.
class _CatatanDialog extends StatefulWidget {
  const _CatatanDialog();

  @override
  State<_CatatanDialog> createState() => _CatatanDialogState();
}

class _CatatanDialogState extends State<_CatatanDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tolak pengajuan'),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        maxLines: 2,
        decoration: const InputDecoration(
          labelText: 'Alasan penolakan',
          hintText: 'Contoh: data belum lengkap',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            final teks = _ctrl.text.trim();
            if (teks.isEmpty) return;
            Navigator.pop(context, teks);
          },
          child: const Text('Tolak'),
        ),
      ],
    );
  }
}