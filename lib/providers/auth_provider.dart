import 'package:flutter/foundation.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _service;
  AuthProvider(this._service);

  AppUser? user; // null berarti belum login
  bool loading = false;
  String? error;

  Future<bool> login(String email, String password) {
    return _run(() async {
      user = await _service.login(email, password);
    });
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) {
    return _run(() async {
      user = await _service.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );
    });
  }

  // Dipakai saat aplikasi dibuka ulang dan pengguna masih tercatat login.
  Future<void> restoreSession(String uid) async {
    user = await _service.fetchProfile(uid);
    notifyListeners();
  }
  Future<String?> updateProfile(String name, String phone) async {
    final current = user;
    if (current == null) return 'Sesi berakhir. Silakan masuk lagi.';
    try {
      await _service.updateProfile(uid: current.uid, name: name, phone: phone);
      user = current.copyWith(name: name.trim(), phone: phone.trim());
      notifyListeners();
      return null;
    } catch (e) {
      return AuthService.messageFor(e);
    }
  }

  Future<String?> changePassword(String current, String next) async {
    try {
      await _service.changePassword(current: current, next: next);
      return null;
    } catch (e) {
      return AuthService.messageFor(e);
    }
  }
  void clearError() {
    error = null;
    notifyListeners();
  }

  Future<void> logout() async {
    await _service.logout();
    user = null;
    notifyListeners();
  }

  // Pembungkus: mengatur loading dan menangkap error, supaya tidak diulang.
  Future<bool> _run(Future<void> Function() action) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (e) {
      error = AuthService.messageFor(e);
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}