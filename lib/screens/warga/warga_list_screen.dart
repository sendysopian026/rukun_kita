import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/warga.dart';
import '../../providers/auth_provider.dart';
import '../../providers/warga_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/warga_status_chip.dart';
import 'warga_detail_screen.dart';
import 'warga_form_screen.dart';

class WargaListScreen extends StatefulWidget {
  const WargaListScreen({super.key});

  @override
  State<WargaListScreen> createState() => _WargaListScreenState();
}

class _WargaListScreenState extends State<WargaListScreen> {
  late final WargaProvider _prov;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Simpan provider supaya aman dipakai saat layar ditutup.
    _prov = context.read<WargaProvider>();
    _prov.startListening();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _prov.stopListening();
    super.dispose();
  }

  Widget _body(WargaProvider wp, List<Warga> items) {
    if (wp.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (wp.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(wp.error!, textAlign: TextAlign.center),
        ),
      );
    }
    if (items.isEmpty) {
      return Center(
        child: Text(
          wp.total == 0 ? 'Belum ada data warga.' : 'Warga tidak ditemukan.',
          style: TextStyle(color: AppColors.ink.withValues(alpha: 0.6)),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final w = items[i];
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => WargaDetailScreen(id: w.id),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.teal.withValues(alpha: 0.12),
                    child: Text(
                      w.nama.isEmpty ? '?' : w.nama[0].toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.teal,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          w.nama,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          w.nikMasked,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.ink.withValues(alpha: 0.6),
                          ),
                        ),
                        Text(
                          w.alamat,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.ink.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  WargaStatusChip(status: w.status),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final wp = context.watch<WargaProvider>();
    final canManage =
        context.watch<AuthProvider>().user?.canManageWarga ?? false;
    final items = wp.items;

    return Scaffold(
      appBar: AppBar(title: Text('Data Warga (${wp.total})')),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WargaFormScreen()),
              ),
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text('Tambah'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: wp.setQuery,
              decoration: InputDecoration(
                hintText: 'Cari nama atau NIK',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchCtrl.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchCtrl.clear();
                          wp.setQuery('');
                        },
                      ),
              ),
            ),
          ),
          Expanded(child: _body(wp, items)),
        ],
      ),
    );
  }
}