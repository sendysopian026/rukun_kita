import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/app_user.dart';
import '../models/pengumuman.dart';
import '../models/surat.dart';
import '../models/tagihan.dart';
import '../services/iuran_service.dart';
import '../services/pengumuman_service.dart';
import '../services/surat_service.dart';
import '../services/warga_service.dart';

// Menyimpan angka ringkasan untuk dashboard.
// Nilai null berarti belum tersedia (masih memuat, atau tidak berlaku untuk role ini).
class DashboardProvider extends ChangeNotifier {
  final WargaService _warga;
  final IuranService _iuran;
  final SuratService _surat;
  final PengumumanService _pengumuman;

  DashboardProvider(this._warga, this._iuran, this._surat, this._pengumuman);

  final List<StreamSubscription<dynamic>> _subs = [];
  bool _started = false;

  int? jumlahWarga;
  int? totalKas;
  int? belumBayar;
  int? suratMenunggu;
  Pengumuman? pengumumanTerbaru;
  bool pengumumanSiap = false;

  // Mulai mendengarkan, hanya data yang boleh dibaca oleh role ini.
  void start(AppUser user) {
    if (_started) return;
    _started = true;

    if (user.canViewWarga) {
      _subs.add(_warga.watchAll().listen((list) {
        jumlahWarga = list.length;
        notifyListeners();
      }, onError: (Object _) {}));
    }

    if (user.canViewAllIuran) {
      _subs.add(_iuran.watchSemua().listen(
            (list) => _hitungTagihan(list, semua: true),
            onError: (Object _) {},
          ));
    } else if (user.nik.isNotEmpty) {
      _subs.add(_iuran.watchMilik(user.nik).listen(
            (list) => _hitungTagihan(list, semua: false),
            onError: (Object _) {},
          ));
    }

    final suratStream = user.canApproveSurat
        ? _surat.watchSemua()
        : _surat.watchMilik(user.uid);
    _subs.add(suratStream.listen((list) {
      suratMenunggu =
          list.where((s) => s.status == SuratStatus.menunggu).length;
      notifyListeners();
    }, onError: (Object _) {}));

    _subs.add(_pengumuman.watchAll().listen((list) {
      list.sort((a, b) {
        final ta = a.createdAt ?? DateTime.now();
        final tb = b.createdAt ?? DateTime.now();
        return tb.compareTo(ta);
      });
      pengumumanTerbaru = list.isEmpty ? null : list.first;
      pengumumanSiap = true;
      notifyListeners();
    }, onError: (Object _) {}));
  }

  void _hitungTagihan(List<Tagihan> list, {required bool semua}) {
    belumBayar = list.where((t) => t.status == TagihanStatus.belum).length;
    if (semua) {
      totalKas = list
          .where((t) => t.status == TagihanStatus.lunas)
          .fold<int>(0, (sum, t) => sum + t.nominal);
    }
    notifyListeners();
  }

  void stop() {
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
    _started = false;
    jumlahWarga = null;
    totalKas = null;
    belumBayar = null;
    suratMenunggu = null;
    pengumumanTerbaru = null;
    pengumumanSiap = false;
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}