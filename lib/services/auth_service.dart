import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Mengambil profil pengguna dari koleksi "users" di Firestore.
  // Mengembalikan null kalau dokumennya tidak ada.
  Future<AppUser?> fetchProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return AppUser.fromMap(uid, doc.data()!);
  }

  // Masuk dengan email dan kata sandi.
  Future<AppUser> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final profile = await fetchProfile(cred.user!.uid);
    if (profile == null) {
      await _auth.signOut();
      throw Exception('Profil pengguna tidak ditemukan.');
    }
    return profile;
  }

  // Daftar akun baru. Selalu berperan sebagai warga.
  // Role Ketua RT atau Bendahara diubah manual lewat Firebase Console.
  Future<AppUser> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user!;

    try {
      await _db.collection('users').doc(user.uid).set({
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'role': UserRole.warga.name,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // Kalau gagal menyimpan profil, hapus akun yang baru dibuat
      // supaya tidak ada akun "setengah jadi".
      await user.delete();
      rethrow;
    }

    return AppUser(
      uid: user.uid,
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      role: UserRole.warga,
    );
  }
    // Mengubah nama dan nomor HP di profil.
  // Role dan NIK tidak ikut dikirim, jadi tidak bisa diubah dari sini.
  Future<void> updateProfile({
    required String uid,
    required String name,
    required String phone,
  }) {
    return _db.collection('users').doc(uid).update({
      'name': name.trim(),
      'phone': phone.trim(),
    });
  }

  // Ganti kata sandi. Firebase mewajibkan login ulang dengan sandi lama dulu.
  Future<void> changePassword({
    required String current,
    required String next,
  }) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw Exception('Sesi berakhir. Silakan masuk lagi.');
    }
    try {
      final cred = EmailAuthProvider.credential(
        email: email,
        password: current,
      );
      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(next);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-credential' || e.code == 'wrong-password') {
        throw Exception('Kata sandi lama salah.');
      }
      rethrow;
    }
  }
  Future<void> logout() => _auth.signOut();

  // Mengubah pesan error Firebase menjadi bahasa Indonesia.
  static String messageFor(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          return 'Email atau kata sandi salah.';
        case 'email-already-in-use':
          return 'Email sudah terdaftar.';
        case 'weak-password':
          return 'Kata sandi minimal 6 karakter.';
        case 'invalid-email':
          return 'Format email tidak valid.';
        case 'network-request-failed':
          return 'Tidak ada koneksi internet.';
        case 'too-many-requests':
          return 'Terlalu banyak percobaan. Coba lagi nanti.';
        case 'requires-recent-login':
          return 'Demi keamanan, silakan keluar lalu masuk lagi.';
      }
      return error.message ?? 'Terjadi kesalahan autentikasi.';
    }
    if (error is FirebaseException && error.code == 'permission-denied') {
      return 'Akses ditolak oleh aturan Firestore.';
    }
    return error.toString().replaceFirst('Exception: ', '');
  }
}