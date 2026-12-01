import 'dart:async';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter/foundation.dart';
import '../models/warga.dart';
import '../services/warga_service.dart';

class WargaProvider extends ChangeNotifier {
  final WargaService _service;
  WargaProvider(this._service);

  StreamSubscription<List<Warga>>? _sub;
  List<Warga> _all = [];
  String _query = '';

  bool loading = true;
  String? error;

  int get total => _all.length;

  // Daftar yang sudah disaring oleh kolom pencarian (nama atau NIK).
  List<Warga> get items {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _all;
    return _all
        .where((w) => w.nama.toLowerCase().contains(q) || w.nik.contains(q))
        .toList();
  }

  Warga? byId(String id) {
    for (final w in _all) {
      if (w.id == id) return w;
    }
    return null;
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  // Mulai mendengarkan data. Dipanggil saat layar daftar warga dibuka.
  void startListening() {
    if (_sub != null) return;
    _sub = _service.watchAll().listen(
      (list) {
        list.sort(
          (a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()),
        );
        _all = list;
        loading = false;
        error = null;
        notifyListeners();
      },
      onError: (Object e) {
        error = _message(e);
        loading = false;
        notifyListeners();
      },
    );
  }

  // Berhenti mendengarkan. Dipanggil saat layar daftar ditutup.
  void stopListening() {
    _sub?.cancel();
    _sub = null;
    _all = [];
    _query = '';
    loading = true;
    error = null;
  }

  // Ketiga method di bawah mengembalikan null kalau sukses,
  // atau teks pesan error kalau gagal.
  Future<String?> create(Warga w) => _guard(() => _service.create(w));
  Future<String?> update(Warga w) => _guard(() => _service.update(w));
  Future<String?> remove(String nik) => _guard(() => _service.delete(nik));

  Future<String?> _guard(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } catch (e) {
      return _message(e);
    }
  }

  String _message(Object e) {
    if (e is FirebaseException) {
      if (e.code == 'permission-denied') {
        return 'Anda tidak punya izin untuk tindakan ini.';
      }
      if (e.code == 'unavailable') {
        return 'Tidak ada koneksi internet.';
      }
      return e.message ?? 'Terjadi kesalahan pada database.';
    }
    return e.toString().replaceFirst('Exception: ', '');
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}