import 'dart:async';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter/foundation.dart';
import '../models/tagihan.dart';
import '../models/warga.dart';
import '../services/iuran_service.dart';

class IuranProvider extends ChangeNotifier {
  final IuranService _service;
  IuranProvider(this._service);

  StreamSubscription<List<Tagihan>>? _subTagihan;
  StreamSubscription<int>? _subNominal;

  List<Tagihan> _all = [];
  int nominal = 0;
  bool loading = true;
  String? error;

  // Urut: bulan terbaru dulu, lalu nama.
  List<Tagihan> get items {
    final list = [..._all];
    list.sort((a, b) {
      final p = b.periode.compareTo(a.periode);
      return p != 0 ? p : a.nama.toLowerCase().compareTo(b.nama.toLowerCase());
    });
    return list;
  }

  Tagihan? byId(String id) {
    for (final t in _all) {
      if (t.id == id) return t;
    }
    return null;
  }

  // ---------- Ringkasan untuk dashboard dan laporan kas ----------
  int get totalPemasukan => _all
      .where((t) => t.status == TagihanStatus.lunas)
      .fold(0, (sum, t) => sum + t.nominal);

  int get jumlahBelum =>
      _all.where((t) => t.status == TagihanStatus.belum).length;

  int get jumlahMenunggu =>
      _all.where((t) => t.status == TagihanStatus.menunggu).length;

  // ---------- Mulai dan berhenti mendengarkan ----------

  // Untuk Bendahara dan Admin.
  void listenSemua() => _listen(_service.watchSemua());

  // Untuk warga, berdasarkan NIK yang dihubungkan Admin.
  void listenMilik(String nik) => _listen(_service.watchMilik(nik));

  void _listen(Stream<List<Tagihan>> stream) {
    if (_subTagihan != null) return;
    _subTagihan = stream.listen(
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
    _subNominal = _service.watchNominal().listen(
      (n) {
        nominal = n;
        notifyListeners();
      },
      onError: (Object e) {
        error = _message(e);
        notifyListeners();
      },
    );
  }

  void stopListening() {
    _subTagihan?.cancel();
    _subNominal?.cancel();
    _subTagihan = null;
    _subNominal = null;
    _all = [];
    nominal = 0;
    loading = true;
    error = null;
  }

  // ---------- Aksi. Semua mengembalikan null kalau sukses, atau pesan error ----------

  Future<String?> simpanNominal(int value) {
    if (value <= 0) return Future.value('Nominal harus lebih dari 0.');
    return _guard(() => _service.setNominal(value));
  }

  // Hasil: pesan sukses atau pesan error. Pakai [berhasil] untuk membedakan.
  Future<({bool berhasil, String pesan})> buatTagihan({
    required String periode,
    required List<Warga> semuaWarga,
  }) async {
    if (nominal <= 0) {
      return (berhasil: false, pesan: 'Atur nominal iuran dulu.');
    }
    final target = semuaWarga
        .where((w) => w.status != WargaStatus.pindah)
        .toList();
    if (target.isEmpty) {
      return (berhasil: false, pesan: 'Belum ada warga yang bisa ditagih.');
    }
    try {
      final n = await _service.buatTagihanBulan(
        periode: periode,
        nominal: nominal,
        target: target,
      );
      return (
        berhasil: true,
        pesan: n == 0
            ? 'Semua tagihan bulan ini sudah ada.'
            : '$n tagihan dibuat.',
      );
    } catch (e) {
      return (berhasil: false, pesan: _message(e));
    }
  }

  Future<String?> ajukan(String id, MetodeBayar metode, {String? bukti}) =>
      _guard(() => _service.ajukan(id, metode, bukti: bukti));

  Future<String?> setujui(String id, String oleh) =>
      _guard(() => _service.setujui(id, oleh));

  Future<String?> tolak(String id, String catatan) =>
      _guard(() => _service.tolak(id, catatan));

  Future<String?> catatTunai(String id, String oleh) =>
      _guard(() => _service.catatTunai(id, oleh));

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
    _subTagihan?.cancel();
    _subNominal?.cancel();
    super.dispose();
  }
}