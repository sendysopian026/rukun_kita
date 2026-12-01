import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/warga.dart';
import '../../providers/warga_provider.dart';
import '../../utils/validators.dart';

class WargaFormScreen extends StatefulWidget {
  // null = tambah warga baru. Terisi = ubah data warga ini.
  final Warga? warga;
  const WargaFormScreen({super.key, this.warga});

  @override
  State<WargaFormScreen> createState() => _WargaFormScreenState();
}

class _WargaFormScreenState extends State<WargaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nikCtrl;
  late final TextEditingController _namaCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _alamatCtrl;
  late WargaStatus _status;
  bool _saving = false;

  bool get _isEdit => widget.warga != null;

  @override
  void initState() {
    super.initState();
    final w = widget.warga;
    _nikCtrl = TextEditingController(text: w?.nik ?? '');
    _namaCtrl = TextEditingController(text: w?.nama ?? '');
    _phoneCtrl = TextEditingController(text: w?.phone ?? '');
    _alamatCtrl = TextEditingController(text: w?.alamat ?? '');
    _status = w?.status ?? WargaStatus.tetap;
  }

  @override
  void dispose() {
    _nikCtrl.dispose();
    _namaCtrl.dispose();
    _phoneCtrl.dispose();
    _alamatCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final data = Warga(
      nik: _nikCtrl.text.trim(),
      nama: _namaCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      alamat: _alamatCtrl.text.trim(),
      status: _status,
    );

    // Simpan dulu sebelum await, supaya aman dipakai sesudahnya.
    final prov = context.read<WargaProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);

    final error = _isEdit ? await prov.update(data) : await prov.create(data);

    if (!mounted) return;
    setState(() => _saving = false);

    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    nav.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(_isEdit ? 'Data warga diperbarui' : 'Warga ditambahkan'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Ubah Data Warga' : 'Tambah Warga'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nikCtrl,
                  enabled: !_isEdit,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(16),
                  ],
                  decoration: InputDecoration(
                    labelText: 'NIK (16 digit)',
                    prefixIcon: const Icon(Icons.badge_outlined),
                    helperText: _isEdit ? 'NIK tidak dapat diubah' : null,
                  ),
                  validator: Validators.nik,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _namaCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama lengkap',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (v) => Validators.required(v, 'Nama'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Nomor HP',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: Validators.phone,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _alamatCtrl,
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Alamat',
                    prefixIcon: Icon(Icons.home_outlined),
                  ),
                  validator: (v) => Validators.required(v, 'Alamat'),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<WargaStatus>(
                  initialValue: _status,
                  decoration: const InputDecoration(
                    labelText: 'Status warga',
                    prefixIcon: Icon(Icons.home_work_outlined),
                  ),
                  items: [
                    for (final s in WargaStatus.values)
                      DropdownMenuItem(value: s, child: Text(s.label)),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _status = v);
                  },
                ),
                const SizedBox(height: 28),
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
                        : Text(_isEdit ? 'Simpan perubahan' : 'Simpan'),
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