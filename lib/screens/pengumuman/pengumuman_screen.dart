import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/pengumuman.dart';
import '../../providers/auth_provider.dart';
import '../../providers/pengumuman_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/format.dart';
import 'pengumuman_form_screen.dart';

class PengumumanScreen extends StatefulWidget {
  const PengumumanScreen({super.key});

  @override
  State<PengumumanScreen> createState() => _PengumumanScreenState();
}

class _PengumumanScreenState extends State<PengumumanScreen> {
  late final PengumumanProvider _prov;

  @override
  void initState() {
    super.initState();
    _prov = context.read<PengumumanProvider>();
    _prov.startListening();
  }

  @override
  void dispose() {
    _prov.stopListening();
    super.dispose();
  }

  Future<void> _hapus(Pengumuman p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus pengumuman?'),
        content: Text('"${p.judul}" akan dihapus permanen.'),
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
    if (ok != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final error = await _prov.hapus(p.id);
    messenger.showSnackBar(
      SnackBar(content: Text(error ?? 'Pengumuman dihapus')),
    );
  }

  void _baca(Pengumuman p) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.8,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.judul,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _info(p),
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.ink.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 16),
              Text(p.isi, style: const TextStyle(fontSize: 15, height: 1.5)),
            ],
          ),
        ),
      ),
    );
  }

  String _info(Pengumuman p) {
    final tgl = p.createdAt == null ? 'Baru saja' : tanggal(p.createdAt!);
    final diubah = p.updatedAt == null ? '' : '  •  diubah ${tanggal(p.updatedAt!)}';
    return '$tgl  •  ${p.penulis}$diubah';
  }

  @override
  Widget build(BuildContext context) {
    final canManage =
        context.watch<AuthProvider>().user?.canManageAnnouncement ?? false;
    final pp = context.watch<PengumumanProvider>();
    final items = pp.items;

    Widget body;
    if (pp.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (pp.error != null) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(pp.error!, textAlign: TextAlign.center),
        ),
      );
    } else if (items.isEmpty) {
      body = Center(
        child: Text(
          'Belum ada pengumuman.',
          style: TextStyle(color: AppColors.ink.withValues(alpha: 0.65)),
        ),
      );
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final p = items[i];
          return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _baca(p),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.judul,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _info(p),
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.ink.withValues(alpha: 0.6),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            p.isi,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (canManage)
                      PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'ubah') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    PengumumanFormScreen(pengumuman: p),
                              ),
                            );
                          } else {
                            _hapus(p);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'ubah', child: Text('Ubah')),
                          PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                        ],
                      )
                    else
                      const SizedBox(width: 8),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pengumuman')),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PengumumanFormScreen(),
                ),
              ),
              icon: const Icon(Icons.campaign_rounded),
              label: const Text('Buat'),
            )
          : null,
      body: body,
    );
  }
}