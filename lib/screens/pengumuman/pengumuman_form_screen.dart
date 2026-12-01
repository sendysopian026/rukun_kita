import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/pengumuman.dart';
import '../../providers/auth_provider.dart';
import '../../providers/pengumuman_provider.dart';
import '../../utils/validators.dart';

class PengumumanFormScreen extends StatefulWidget {
  // null = buat baru. Terisi = ubah pengumuman ini.
  final Pengumuman? pengumuman;
  const PengumumanFormScreen({super.key, this.pengumuman});

  @override
  State<PengumumanFormScreen> createState() => _PengumumanFormScreenState();
}

class _PengumumanFormScreenState extends State<PengumumanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulCtrl;
  late final TextEditingController _isiCtrl;
  bool _saving = false;

  bool get _isEdit => widget.pengumuman != null;

  @override
  void initState() {
    super.initState();
    _judulCtrl = TextEditingController(text: widget.pengumuman?.judul ?? '');
    _isiCtrl = TextEditingController(text: widget.pengumuman?.isi ?? '');
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _isiCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    setState(() => _saving = true);

    final prov = context.read<PengumumanProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);

    final error = _isEdit
        ? await prov.ubah(
            widget.pengumuman!.id,
            judul: _judulCtrl.text,
            isi: _isiCtrl.text,
          )
        : await prov.buat(
            judul: _judulCtrl.text,
            isi: _isiCtrl.text,
            penulis: user.name,
          );

    if (!mounted) return;
    setState(() => _saving = false);

    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    nav.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          _isEdit ? 'Pengumuman diperbarui' : 'Pengumuman diterbitkan',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Ubah Pengumuman' : 'Buat Pengumuman'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _judulCtrl,
                  maxLength: 100,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Judul',
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                  validator: (v) => Validators.required(v, 'Judul'),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _isiCtrl,
                  maxLines: 8,
                  maxLength: 2000,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Isi pengumuman',
                    alignLabelWithHint: true,
                  ),
                  validator: (v) => Validators.required(v, 'Isi pengumuman'),
                ),
                const SizedBox(height: 16),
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
                        : Text(_isEdit ? 'Simpan perubahan' : 'Terbitkan'),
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