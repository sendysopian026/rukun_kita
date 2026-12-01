import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/tagihan.dart';
import '../../providers/auth_provider.dart';
import '../../providers/iuran_provider.dart';
import '../../providers/warga_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/tagihan_status_chip.dart';
import 'tagihan_detail_screen.dart';

class IuranScreen extends StatefulWidget {
  const IuranScreen({super.key});

  @override
  State<IuranScreen> createState() => _IuranScreenState();
}

class _IuranScreenState extends State<IuranScreen> {
  late final IuranProvider _prov;
  WargaProvider? _wargaProv;
  TagihanStatus? _filter; // null = tampilkan semua
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _prov = context.read<IuranProvider>();
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    if (user.canViewAllIuran) {
      _prov.listenSemua();
    } else if (user.nik.isNotEmpty) {
      _prov.listenMilik(user.nik);
    }

    // Bendahara butuh daftar warga untuk membuat tagihan.
    if (user.canManageIuran) {
      _wargaProv = context.read<WargaProvider>();
      _wargaProv!.startListening();
    }
  }

  @override
  void dispose() {
    _prov.stopListening();
    _wargaProv?.stopListening();
    super.dispose();
  }

  Future<void> _aturNominal() async {
    final nilai = await showDialog<int>(
      context: context,
      builder: (_) => _NominalDialog(awal: _prov.nominal),
    );
    if (nilai == null || !mounted) return;

    final error = await _prov.simpanNominal(nilai);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Nominal iuran disimpan')),
    );
  }

  Future<void> _buatTagihan() async {
    final periode = Tagihan.periodeSekarang();
    // Tagihan sementara hanya untuk mengubah "2026-11" menjadi "November 2026".
    final label = Tagihan(
      id: '',
      nik: '',
      nama: '',
      periode: periode,
      nominal: 0,
      status: TagihanStatus.belum,
    ).periodeLabel;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buat tagihan?'),
        content: Text(
          'Tagihan $label sebesar ${rupiah(_prov.nominal)} akan dibuat '
          'untuk semua warga yang belum berstatus pindah. '
          'Tagihan yang sudah ada tidak diubah.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Buat'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _busy = true);
    final hasil = await _prov.buatTagihan(
      periode: periode,
      semuaWarga: _wargaProv?.items ?? [],
    );
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(hasil.pesan)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final ip = context.watch<IuranProvider>();
    final isManager = user.canViewAllIuran;
    final canManage = user.canManageIuran;
    final linked = isManager || user.nik.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(isManager ? 'Iuran Kas' : 'Iuran Saya')),
      body: !linked
          ? const _Pesan(
              'Akun Anda belum dihubungkan ke data warga.\n'
              'Hubungi Admin untuk menghubungkannya.',
            )
          : _isi(ip, isManager, canManage),
    );
  }

  Widget _isi(IuranProvider ip, bool isManager, bool canManage) {
    if (ip.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (ip.error != null) {
      return _Pesan(ip.error!);
    }

    final all = ip.items;
    final items =
        _filter == null ? all : all.where((t) => t.status == _filter).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        if (isManager) ...[
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.teal, AppColors.tealDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total pemasukan kas',
                    style:
                        TextStyle(color: Colors.white.withValues(alpha: 0.8))),
                const SizedBox(height: 4),
                Text(
                  rupiah(ip.totalPemasukan),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${ip.jumlahBelum} belum bayar  •  '
                  '${ip.jumlahMenunggu} menunggu verifikasi',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (canManage) ...[
          Card(
            child: ListTile(
              leading: const Icon(Icons.payments_outlined,
                  color: AppColors.teal),
              title: const Text('Nominal iuran bulanan'),
              subtitle: Text(
                  ip.nominal > 0 ? rupiah(ip.nominal) : 'Belum diatur'),
              trailing: TextButton(
                onPressed: _aturNominal,
                child: const Text('Atur'),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: _busy ? null : _buatTagihan,
              icon: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add_card_rounded),
              label: const Text('Buat tagihan bulan ini'),
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (isManager)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(
                  label: 'Semua',
                  selected: _filter == null,
                  onTap: () => setState(() => _filter = null),
                ),
                for (final s in TagihanStatus.values) ...[
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: s.label,
                    selected: _filter == s,
                    onTap: () => setState(() => _filter = s),
                  ),
                ],
              ],
            ),
          ),
        if (isManager) const SizedBox(height: 12),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 48),
            child: _Pesan(
              all.isEmpty
                  ? (isManager
                      ? 'Belum ada tagihan.\nAtur nominal lalu buat tagihan bulan ini.'
                      : 'Belum ada tagihan untuk Anda.')
                  : 'Tidak ada tagihan dengan status ini.',
            ),
          ),
        for (final t in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TagihanDetailScreen(id: t.id),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isManager ? t.nama : t.periodeLabel,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isManager
                                  ? '${t.periodeLabel}  •  ${rupiah(t.nominal)}'
                                  : rupiah(t.nominal),
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.ink.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                      TagihanStatusChip(status: t.status),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _Pesan extends StatelessWidget {
  final String teks;
  const _Pesan(this.teks);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          teks,
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.ink.withValues(alpha: 0.65)),
        ),
      ),
    );
  }
}

// Dialog isian nominal. Dibuat sebagai widget sendiri supaya
// controller-nya dibersihkan dengan benar.
class _NominalDialog extends StatefulWidget {
  final int awal;
  const _NominalDialog({required this.awal});

  @override
  State<_NominalDialog> createState() => _NominalDialogState();
}

class _NominalDialogState extends State<_NominalDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(
      text: widget.awal > 0 ? widget.awal.toString() : '',
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nominal iuran bulanan'),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(
          labelText: 'Nominal per bulan',
          prefixText: 'Rp ',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, int.tryParse(_ctrl.text)),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}