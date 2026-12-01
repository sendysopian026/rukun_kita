import 'dart:async';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter/foundation.dart';
import '../models/surat.dart';
import '../services/surat_service.dart';

class SuratProvider extends ChangeNotifier {
  final SuratService _service;
  SuratProvider(this._service);

  StreamSubscription<List<Surat>>? _sub;
  List<Surat> _all = [];
  bool loading = true;
  String? error;

  // Terbaru di atas. Pengajuan yang baru dikirim (waktu belum terisi) paling atas.
  List<Surat> get items {
    final list = [..._all];
    list.sort((a, b) {
      final ta = a.createdAt ?? DateTime.now();
      final tb = b.createdAt ?? DateTime.now();
      return tb.compareTo(ta);
    });
    return list;
  }

  int get jumlahMenunggu =>
      _all.where((s) => s.status == SuratStatus.menunggu).length;

  Surat? byId(String id) {
    for (final s in _all) {
      if (s.id == id) return s;
    }
    return null;
  }

  // Untuk Ketua RT dan Admin.
  void listenSemua() => _listen(_service.watchSemua());

  // Untuk warga.
  void listenMilik(String uid) => _listen(_service.watchMilik(uid));

  void _listen(Stream<List<Surat>> stream) {
    if (_sub != null) return;
    _sub = stream.listen(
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
  Future<String?> ajukan({
    required String uid,
    required String nama,
    required String nik,
    required JenisSurat jenis,
    required String keperluan,
    String? namaUsaha,
  }) {
    return _guard(() => _service.ajukan(
          uid: uid,
          nama: nama,
          nik: nik,
          jenis: jenis,
          keperluan: keperluan,
          namaUsaha: namaUsaha,
        ));
  }

  Future<String?> setujui(String id, String oleh) =>
      _guard(() => _service.setujui(id, oleh));

  Future<String?> tolak(String id, String oleh, String catatan) =>
      _guard(() => _service.tolak(id, oleh, catatan));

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