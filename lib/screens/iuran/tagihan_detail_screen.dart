import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../models/tagihan.dart';
import '../../providers/auth_provider.dart';
import '../../providers/iuran_provider.dart';
import '../../services/bukti_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/bukti_image.dart';
import '../../widgets/tagihan_status_chip.dart';

class TagihanDetailScreen extends StatelessWidget {
  final String id;
  const TagihanDetailScreen({super.key, required this.id});

  // Menjalankan aksi lalu menampilkan hasilnya.
  Future<void> _jalankan(
    ScaffoldMessengerState messenger,
    Future<String?> Function() aksi,
    String pesanSukses,
  ) async {
    final error = await aksi();
    messenger.showSnackBar(SnackBar(content: Text(error ?? pesanSukses)));
  }

  Future<void> _ajukan(BuildContext context, Tagihan t) async {
    final prov = context.read<IuranProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final metode = await showModalBottomSheet<MetodeBayar>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Pilih cara bayar',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: const Text('Bayar tunai'),
              subtitle: const Text(
                  'Serahkan uang ke Bendahara, lalu tunggu verifikasi'),
              onTap: () => Navigator.pop(ctx, MetodeBayar.tunai),
            ),
            ListTile(
              leading: const Icon(Icons.account_balance_outlined),
              title: const Text('Transfer'),
              subtitle: const Text('Unggah foto bukti transfer'),
              onTap: () => Navigator.pop(ctx, MetodeBayar.transfer),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (metode == null) return;

    if (metode == MetodeBayar.tunai) {
      await _jalankan(
        messenger,
        () => prov.ajukan(t.id, MetodeBayar.tunai),
        'Pembayaran diajukan, menunggu verifikasi',
      );
      return;
    }

    if (!context.mounted) return;
    await _ajukanTransfer(context, t, prov, messenger);
  }

  Future<void> _ajukanTransfer(
    BuildContext context,
    Tagihan t,
    IuranProvider prov,
    ScaffoldMessengerState messenger,
  ) async {
    // 1. Pilih sumber foto.
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari galeri'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Ambil foto'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (source == null) return;

    // 2. Ambil dan kecilkan foto.
    String? bukti;
    try {
      bukti = await BuktiService().pilih(source);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
      return;
    }
    if (bukti == null) return; // pengguna membatalkan

    // 3. Pratinjau, lalu minta konfirmasi.
    if (!context.mounted) return;
    final kirim = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kirim bukti transfer?'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BuktiImage(data: bukti!),
              const SizedBox(height: 10),
              Text('Nominal ${rupiah(t.nominal)} untuk ${t.periodeLabel}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
    if (kirim != true) return;

    // 4. Simpan ke Firestore.
    await _jalankan(
      messenger,
      () => prov.ajukan(t.id, MetodeBayar.transfer, bukti: bukti),
      'Bukti terkirim, menunggu verifikasi',
    );
  }

  Future<void> _tolak(BuildContext context, Tagihan t) async {
    final prov = context.read<IuranProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final catatan = await showDialog<String>(
      context: context,
      builder: (_) => const _CatatanDialog(),
    );
    if (catatan == null) return;

    await _jalankan(
      messenger,
      () => prov.tolak(t.id, catatan),
      'Pembayaran ditolak',
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<IuranProvider>().byId(id);
    final user = context.watch<AuthProvider>().user;
    final prov = context.read<IuranProvider>();
    final messenger = ScaffoldMessenger.of(context);

    if (t == null || user == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Tagihan tidak ditemukan.')),
      );
    }

    final isBendahara = user.canManageIuran;
    final isOwner = !isBendahara && user.nik == t.nik;
    final adaBukti = t.bukti != null && t.bukti!.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Tagihan')),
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
                    t.periodeLabel,
                    style: TextStyle(
                      color: AppColors.ink.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    rupiah(t.nominal),
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TagihanStatusChip(status: t.status),
                  const Divider(height: 28),
                  _Baris(label: 'Nama', value: t.nama),
                  const SizedBox(height: 12),
                  _Baris(label: 'NIK', value: t.nik),
                  if (t.metode != null) ...[
                    const SizedBox(height: 12),
                    _Baris(label: 'Cara bayar', value: t.metode!.label),
                  ],
                ],
              ),
            ),
          ),
          if (adaBukti) ...[
            const SizedBox(height: 14),
            const Text('Bukti transfer',
                style: TextStyle(
                    fontWeight: FontWeight.w700, color: AppColors.ink)),
            const SizedBox(height: 8),
            BuktiImage(data: t.bukti!),
            const SizedBox(height: 4),
            Text(
              'Ketuk foto untuk memperbesar',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.ink.withValues(alpha: 0.6),
              ),
            ),
          ],
          if (t.catatan != null && t.catatan!.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFB91C1C).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                'Pembayaran ditolak: ${t.catatan}',
                style: const TextStyle(color: Color(0xFFB91C1C)),
              ),
            ),
          ],
          const SizedBox(height: 20),

          // ----- Aksi warga pemilik -----
          if (isOwner && t.status == TagihanStatus.belum)
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: () => _ajukan(context, t),
                child: const Text('Ajukan pembayaran'),
              ),
            ),
          if (isOwner && t.status == TagihanStatus.menunggu)
            const Text(
              'Pembayaran Anda sedang menunggu verifikasi Bendahara.',
              textAlign: TextAlign.center,
            ),

          // ----- Aksi Bendahara -----
          if (isBendahara && t.status == TagihanStatus.menunggu) ...[
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: () => _jalankan(
                  messenger,
                  () => prov.setujui(t.id, user.name),
                  'Pembayaran diverifikasi, status Lunas',
                ),
                child: const Text('Setujui pembayaran'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 52,
              child: OutlinedButton(
                onPressed: () => _tolak(context, t),
                child: const Text('Tolak pembayaran'),
              ),
            ),
          ],
          if (isBendahara && t.status == TagihanStatus.belum)
            SizedBox(
              height: 52,
              child: OutlinedButton(
                onPressed: () => _jalankan(
                  messenger,
                  () => prov.catatTunai(t.id, user.name),
                  'Pembayaran tunai dicatat, status Lunas',
                ),
                child: const Text('Catat bayar tunai (langsung lunas)'),
              ),
            ),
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
          width: 96,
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

// Dialog isian alasan penolakan.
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
      title: const Text('Tolak pembayaran'),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        maxLines: 2,
        decoration: const InputDecoration(
          labelText: 'Alasan penolakan',
          hintText: 'Contoh: uang belum diterima',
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
            if (teks.isEmpty) return; // alasan wajib diisi
            Navigator.pop(context, teks);
          },
          child: const Text('Tolak'),
        ),
      ],
    );
  }
}