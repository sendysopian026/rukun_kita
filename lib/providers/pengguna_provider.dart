import 'dart:async';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter/foundation.dart';
import '../models/app_user.dart';
import '../services/pengguna_service.dart';

class PenggunaProvider extends ChangeNotifier {
  final PenggunaService _service;
  PenggunaProvider(this._service);

  StreamSubscription<List<AppUser>>? _sub;
  List<AppUser> _all = [];
  bool loading = true;
  String? error;

  List<AppUser> get items {
    final list = [..._all];
    list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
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

  // Mengembalikan null kalau sukses, atau pesan error.
  Future<String?> update(String uid,
      {required UserRole role, required String nik}) async {
    try {
      await _service.update(uid, role: role, nik: nik);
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