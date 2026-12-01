import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../dashboard/dashboard_screen.dart';
import 'login_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  // true selama aplikasi baru dibuka dan sedang mengecek sesi lama.
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  // Kalau pengguna sebelumnya sudah login dan aplikasi dibuka ulang,
  // ambil lagi profilnya supaya tidak perlu login dari awal.
  Future<void> _restore() async {
    final auth = context.read<AuthProvider>();
    final current = FirebaseAuth.instance.currentUser;

    if (current != null) {
      try {
        await auth.restoreSession(current.uid);
        // Akun ada di Authentication tapi profilnya tidak ada: keluarkan.
        if (auth.user == null) await auth.logout();
      } catch (_) {
        await auth.logout();
      }
    }

    if (mounted) setState(() => _checking = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final user = context.watch<AuthProvider>().user;
    return user == null ? const LoginScreen() : const DashboardScreen();
  }
}