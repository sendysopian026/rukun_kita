import 'dart:async';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter/foundation.dart';
import '../models/pengumuman.dart';
import '../services/pengumuman_service.dart';

class PengumumanProvider extends ChangeNotifier {
  final PengumumanService _service;
  PengumumanProvider(this._service);

  StreamSubscription<List<Pengumuman>>? _sub;
  List<Pengumuman> _all = [];
  bool loading = true;
  String? error;

  // Terbaru di atas. Yang baru dikirim (waktu belum terisi) paling atas.
  List<Pengumuman> get items {
    final list = [..._all];
    list.sort((a, b) {
      final ta = a.createdAt ?? DateTime.now();
      final tb = b.createdAt ?? DateTime.now();
      return tb.compareTo(ta);
    });
    return list;
  }

  void startListening() {
    if (_sub != null) return;
    _sub = _service.watchAll().listen(
      (list) {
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

  void stopListening() {
    _sub?.cancel();
    _sub = null;
    _all = [];
    loading = true;
    error = null;
  }

  // Semua aksi mengembalikan null kalau sukses, atau pesan error.
  Future<String?> buat({
    required String judul,
    required String isi,
    required String penulis,
  }) {
    return _guard(
      () => _service.buat(judul: judul, isi: isi, penulis: penulis),
    );
  }

  Future<String?> ubah(String id,
      {required String judul, required String isi}) {
    return _guard(() => _service.ubah(id, judul: judul, isi: isi));
  }

  Future<String?> hapus(String id) => _guard(() => _service.hapus(id));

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
      if (e.code == 'unavailable') return 'Tidak ada koneksi internet.';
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