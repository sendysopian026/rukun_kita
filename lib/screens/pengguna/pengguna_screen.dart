import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/app_user.dart';
import '../../models/warga.dart';
import '../../providers/auth_provider.dart';
import '../../providers/pengguna_provider.dart';
import '../../providers/warga_provider.dart';
import '../../utils/app_theme.dart';

String _roleLabel(UserRole r) {
  switch (r) {
    case UserRole.admin:
      return 'Admin';
    case UserRole.rt:
      return 'Ketua RT';
    case UserRole.bendahara:
      return 'Bendahara';
    case UserRole.warga:
      return 'Warga';
  }
}

class PenggunaScreen extends StatefulWidget {
  const PenggunaScreen({super.key});

  @override
  State<PenggunaScreen> createState() => _PenggunaScreenState();
}

class _PenggunaScreenState extends State<PenggunaScreen> {
  late final PenggunaProvider _prov;
  late final WargaProvider _wargaProv;
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _prov = context.read<PenggunaProvider>();
    _wargaProv = context.read<WargaProvider>();
    _prov.startListening();
    _wargaProv.startListening(); // daftar warga untuk dipilih
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _prov.stopListening();
    _wargaProv.stopListening();
    super.dispose();
  }

  Future<void> _edit(AppUser u, bool isSelf) async {
    final hasil = await showDialog<({UserRole role, String nik})>(
      context: context,
      builder: (_) => _EditDialog(
        user: u,
        isSelf: isSelf,
        warga: _wargaProv.items,
      ),
    );
    if (hasil == null || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final error = await _prov.update(u.uid, role: hasil.role, nik: hasil.nik);
    messenger.showSnackBar(
      SnackBar(content: Text(error ?? 'Perubahan disimpan')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final me = context.watch<AuthProvider>().user;
    final pp = context.watch<PenggunaProvider>();

    final q = _query.trim().toLowerCase();
    final items = q.isEmpty
        ? pp.items
        : pp.items
            .where((u) =>
                u.name.toLowerCase().contains(q) ||
                u.email.toLowerCase().contains(q))
            .toList();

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
          'Pengguna tidak ditemukan.',
          style: TextStyle(color: AppColors.ink.withValues(alpha: 0.65)),
        ),
      );
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final u = items[i];
          final isSelf = u.uid == me?.uid;
          return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _edit(u, isSelf),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.teal.withValues(alpha: 0.12),
                      child: Text(
                        u.name.isEmpty ? '?' : u.name[0].toUpperCase(),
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
                            isSelf ? '${u.name} (Anda)' : u.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          Text(
                            u.email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.ink.withValues(alpha: 0.6),
                            ),
                          ),
                          Text(
                            u.nik.isEmpty
                                ? 'Belum dihubungkan ke warga'
                                : 'Terhubung ke warga',
                            style: TextStyle(
                              fontSize: 12,
                              color: u.nik.isEmpty
                                  ? AppColors.amber
                                  : AppColors.teal,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.teal.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _roleLabel(u.role),
                        style: const TextStyle(
                          color: AppColors.teal,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('Kelola Pengguna (${pp.items.length})')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Cari nama atau email',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}

// Dialog ubah role dan hubungan ke data warga.
class _EditDialog extends StatefulWidget {
  final AppUser user;
  final bool isSelf;
  final List<Warga> warga;
  const _EditDialog({
    required this.user,
    required this.isSelf,
    required this.warga,
  });

  @override
  State<_EditDialog> createState() => _EditDialogState();
}

class _EditDialogState extends State<_EditDialog> {
  late UserRole _role;
  late String _nik;

  @override
  void initState() {
    super.initState();
    _role = widget.user.role;
    _nik = widget.user.nik;
  }

  String? get _namaWarga {
    for (final w in widget.warga) {
      if (w.nik == _nik) return w.nama;
    }
    return null;
  }

  Future<void> _pilihWarga() async {
    final w = await showDialog<Warga>(
      context: context,
      builder: (_) => _PilihWargaDialog(warga: widget.warga),
    );
    if (w != null && mounted) setState(() => _nik = w.nik);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.user.name),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.user.email),
            const SizedBox(height: 16),
            DropdownButtonFormField<UserRole>(
              initialValue: _role,
              decoration: InputDecoration(
                labelText: 'Role',
                helperText: widget.isSelf
                    ? 'Role akun Anda sendiri tidak dapat diubah'
                    : null,
              ),
              items: [
                for (final r in UserRole.values)
                  DropdownMenuItem(value: r, child: Text(_roleLabel(r))),
              ],
              onChanged: widget.isSelf
                  ? null
                  : (v) {
                      if (v != null) setState(() => _role = v);
                    },
            ),
            const SizedBox(height: 20),
            const Text(
              'Hubungan ke data warga',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              _nik.isEmpty
                  ? 'Belum dihubungkan'
                  : '${_namaWarga ?? 'Warga'}\nNIK $_nik',
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton(
                  onPressed: _pilihWarga,
                  child: Text(_nik.isEmpty ? 'Pilih warga' : 'Ganti warga'),
                ),
                if (_nik.isNotEmpty)
                  TextButton(
                    onPressed: () => setState(() => _nik = ''),
                    child: const Text('Lepas'),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, (role: _role, nik: _nik)),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

// Dialog memilih warga dengan pencarian.
class _PilihWargaDialog extends StatefulWidget {
  final List<Warga> warga;
  const _PilihWargaDialog({required this.warga});

  @override
  State<_PilihWargaDialog> createState() => _PilihWargaDialogState();
}

class _PilihWargaDialogState extends State<_PilihWargaDialog> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final list = q.isEmpty
        ? widget.warga
        : widget.warga
            .where((w) => w.nama.toLowerCase().contains(q) || w.nik.contains(q))
            .toList();

    return AlertDialog(
      title: const Text('Pilih warga'),
      content: SizedBox(
        width: double.maxFinite,
        height: 360,
        child: Column(
          children: [
            TextField(
              autofocus: true,
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Cari nama atau NIK',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: list.isEmpty
                  ? const Center(child: Text('Warga tidak ditemukan.'))
                  : ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final w = list[i];
                        return ListTile(
                          title: Text(w.nama),
                          subtitle: Text(w.nikMasked),
                          onTap: () => Navigator.pop(context, w),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
      ],
    );
  }
}