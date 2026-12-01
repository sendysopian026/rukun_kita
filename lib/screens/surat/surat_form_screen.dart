import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/surat.dart';
import '../../providers/auth_provider.dart';
import '../../providers/surat_provider.dart';
import '../../utils/validators.dart';

class SuratFormScreen extends StatefulWidget {
  const SuratFormScreen({super.key});

  @override
  State<SuratFormScreen> createState() => _SuratFormScreenState();
}

class _SuratFormScreenState extends State<SuratFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _keperluanCtrl = TextEditingController();
  final _usahaCtrl = TextEditingController();
  JenisSurat _jenis = JenisSurat.pengantar;
  bool _saving = false;

  @override
  void dispose() {
    _keperluanCtrl.dispose();
    _usahaCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    setState(() => _saving = true);

    // Simpan dulu sebelum await, supaya aman dipakai sesudahnya.
    final prov = context.read<SuratProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);

    final error = await prov.ajukan(
      uid: user.uid,
      nama: user.name,
      nik: user.nik,
      jenis: _jenis,
      keperluan: _keperluanCtrl.text,
      namaUsaha: _usahaCtrl.text,
    );

    if (!mounted) return;
    setState(() => _saving = false);

    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    nav.pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Pengajuan terkirim, menunggu persetujuan')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajukan Surat')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                DropdownButtonFormField<JenisSurat>(
                  initialValue: _jenis,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Jenis surat',
                    prefixIcon: Icon(Icons.description_outlined),
                  ),
                  items: [
                    for (final j in JenisSurat.values)
                      DropdownMenuItem(value: j, child: Text(j.label)),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _jenis = v);
                  },
                ),
                if (_jenis == JenisSurat.usaha) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _usahaCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Nama usaha',
                      prefixIcon: Icon(Icons.storefront_outlined),
                    ),
                    validator: (v) => Validators.required(v, 'Nama usaha'),
                  ),
                ],
                const SizedBox(height: 16),
                TextFormField(
                  controller: _keperluanCtrl,
                  maxLines: 4,
                  maxLength: 500,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Keperluan',
                    hintText: 'Contoh: untuk melamar pekerjaan',
                    alignLabelWithHint: true,
                  ),
                  validator: (v) => Validators.required(v, 'Keperluan'),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: _saving ? null : _submit,
                    child: _saving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : const Text('Kirim pengajuan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}