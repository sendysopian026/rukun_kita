import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/surat.dart';
import '../../providers/auth_provider.dart';
import '../../providers/surat_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/surat_status_chip.dart';
import 'surat_detail_screen.dart';
import 'surat_form_screen.dart';

class SuratScreen extends StatefulWidget {
  const SuratScreen({super.key});

  @override
  State<SuratScreen> createState() => _SuratScreenState();
}

class _SuratScreenState extends State<SuratScreen> {
  late final SuratProvider _prov;
  SuratStatus? _filter; // null = tampilkan semua

  @override
  void initState() {
    super.initState();
    _prov = context.read<SuratProvider>();
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    // Ketua RT dan Admin melihat semua. Yang lain hanya miliknya sendiri.
    if (user.canApproveSurat) {
      _prov.listenSemua();
    } else {
      _prov.listenMilik(user.uid);
    }
  }

  @override
  void dispose() {
    _prov.stopListening();
    super.dispose();
  }

  Widget _pesan(String teks) {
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

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final sp = context.watch<SuratProvider>();
    final isApprover = user.canApproveSurat;

    final all = sp.items;
    final items =
        _filter == null ? all : all.where((s) => s.status == _filter).toList();

    Widget body;
    if (sp.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (sp.error != null) {
      body = _pesan(sp.error!);
    } else {
      body = ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        children: [
          if (isApprover) ...[
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.teal, AppColors.tealDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.pending_actions_rounded,
                      color: Colors.white, size: 32),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      sp.jumlahMenunggu == 0
                          ? 'Tidak ada pengajuan yang menunggu'
                          : '${sp.jumlahMenunggu} pengajuan menunggu persetujuan',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('Semua'),
                    selected: _filter == null,
                    onSelected: (_) => setState(() => _filter = null),
                  ),
                  for (final s in SuratStatus.values) ...[
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(s.label),
                      selected: _filter == s,
                      onSelected: (_) => setState(() => _filter = s),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 48),
              child: _pesan(
                all.isEmpty
                    ? (isApprover
                        ? 'Belum ada pengajuan surat.'
                        : 'Belum ada pengajuan.\nTekan Ajukan untuk membuat surat.')
                    : 'Tidak ada pengajuan dengan status ini.',
              ),
            ),
          for (final s in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SuratDetailScreen(id: s.id),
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
                                s.jenis.label,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isApprover ? s.nama : s.keperluan,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.ink.withValues(alpha: 0.6),
                                ),
                              ),
                              if (s.createdAt != null)
                                Text(
                                  tanggal(s.createdAt!),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color:
                                        AppColors.ink.withValues(alpha: 0.6),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        SuratStatusChip(status: s.status),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isApprover ? 'Persetujuan Surat' : 'Surat Saya'),
      ),
      floatingActionButton: isApprover
          ? null
          : FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SuratFormScreen()),
              ),
              icon: const Icon(Icons.edit_document),
              label: const Text('Ajukan'),
            ),
      body: body,
    );
  }
}