import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/validators.dart';

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  Future<void> _ubahProfil(BuildContext context) async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    final hasil = await showDialog<({String nama, String phone})>(
      context: context,
      builder: (_) => _UbahProfilDialog(nama: user.name, phone: user.phone),
    );
    if (hasil == null || !context.mounted) return;

    final prov = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final error = await prov.updateProfile(hasil.nama, hasil.phone);
    messenger.showSnackBar(
      SnackBar(content: Text(error ?? 'Profil diperbarui')),
    );
  }

  Future<void> _gantiSandi(BuildContext context) async {
    final hasil = await showDialog<({String lama, String baru})>(
      context: context,
      builder: (_) => const _GantiSandiDialog(),
    );
    if (hasil == null || !context.mounted) return;

    final prov = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final error = await prov.changePassword(hasil.lama, hasil.baru);
    messenger.showSnackBar(
      SnackBar(content: Text(error ?? 'Kata sandi berhasil diganti')),
    );
  }

  Future<void> _keluar(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    // Simpan dulu, lalu tutup semua layar supaya tidak ada layar
    // yang tertinggal di atas halaman login.
    final nav = Navigator.of(context);
    final prov = context.read<AuthProvider>();
    nav.popUntil((route) => route.isFirst);
    await prov.logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final terhubung = user.nik.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.teal.withValues(alpha: 0.12),
              child: Text(
                user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 34,
                  color: AppColors.teal,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              user.name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.teal.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                user.roleLabel,
                style: const TextStyle(
                  color: AppColors.teal,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _Info(
                    icon: Icons.mail_outline,
                    label: 'Email',
                    value: user.email,
                  ),
                  const Divider(height: 24),
                  _Info(
                    icon: Icons.phone_outlined,
                    label: 'Nomor HP',
                    value: user.phone.isEmpty ? '-' : user.phone,
                  ),
                  const Divider(height: 24),
                  _Info(
                    icon: Icons.badge_outlined,
                    label: 'Data warga',
                    value: terhubung
                        ? 'Terhubung (NIK ${user.nik})'
                        : 'Belum dihubungkan oleh Admin',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: () => _ubahProfil(context),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Ubah profil'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () => _gantiSandi(context),
              icon: const Icon(Icons.lock_reset_rounded),
              label: const Text('Ganti kata sandi'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 52,
            child: TextButton.icon(
              onPressed: () => _keluar(context),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Keluar'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFB91C1C),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _Info({required this.icon, required this.label, required this.value});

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
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Dialog ubah nama dan nomor HP.
class _UbahProfilDialog extends StatefulWidget {
  final String nama;
  final String phone;
  const _UbahProfilDialog({required this.nama, required this.phone});

  @override
  State<_UbahProfilDialog> createState() => _UbahProfilDialogState();
}

class _UbahProfilDialogState extends State<_UbahProfilDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaCtrl;
  late final TextEditingController _phoneCtrl;

  @override
  void initState() {
    super.initState();
    _namaCtrl = TextEditingController(text: widget.nama);
    _phoneCtrl = TextEditingController(text: widget.phone);
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ubah profil'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _namaCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama lengkap'),
              validator: (v) => Validators.required(v, 'Nama'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Nomor HP'),
              validator: Validators.phone,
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
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              (nama: _namaCtrl.text, phone: _phoneCtrl.text),
            );
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

// Dialog ganti kata sandi.
class _GantiSandiDialog extends StatefulWidget {
  const _GantiSandiDialog();

  @override
  State<_GantiSandiDialog> createState() => _GantiSandiDialogState();
}

class _GantiSandiDialogState extends State<_GantiSandiDialog> {
  final _formKey = GlobalKey<FormState>();
  final _lamaCtrl = TextEditingController();
  final _baruCtrl = TextEditingController();
  final _ulangCtrl = TextEditingController();
  bool _hide = true;

  @override
  void dispose() {
    _lamaCtrl.dispose();
    _baruCtrl.dispose();
    _ulangCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ganti kata sandi'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _lamaCtrl,
                obscureText: _hide,
                decoration: InputDecoration(
                  labelText: 'Kata sandi lama',
                  suffixIcon: IconButton(
                    icon: Icon(_hide
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _hide = !_hide),
                  ),
                ),
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Kata sandi lama wajib diisi'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _baruCtrl,
                obscureText: _hide,
                decoration:
                    const InputDecoration(labelText: 'Kata sandi baru'),
                validator: Validators.password,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _ulangCtrl,
                obscureText: _hide,
                decoration:
                    const InputDecoration(labelText: 'Ulangi kata sandi baru'),
                validator: (v) =>
                    v != _baruCtrl.text ? 'Kata sandi tidak sama' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              (lama: _lamaCtrl.text, baru: _baruCtrl.text),
            );
          },
          child: const Text('Ganti'),
        ),
      ],
    );
  }
}