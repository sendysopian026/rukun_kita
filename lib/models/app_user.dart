// Empat jenis role pengguna di aplikasi.
enum UserRole { admin, rt, bendahara, warga }

// Mengubah teks dari Firestore (misal "rt") menjadi UserRole.
// Kalau teksnya tidak dikenal, otomatis dianggap warga (paling aman).
UserRole roleFromString(String? value) {
  return UserRole.values.firstWhere(
    (r) => r.name == value,
    orElse: () => UserRole.warga,
  );
}

class AppUser {
  final String uid; // ID unik dari Firebase Authentication
  final String name;
  final String email;
  final String phone;
  final String nik; // NIK yang dihubungkan Admin. Kosong = belum terhubung
  final UserRole role;

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
        this.nik = '',
  });
    // Membuat salinan dengan sebagian data diganti.
  AppUser copyWith({String? name, String? phone}) {
    return AppUser(
      uid: uid,
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      role: role,
      nik: nik,
    );
  }
  bool get isAdmin => role == UserRole.admin;
  bool get isRt => role == UserRole.rt;
  bool get isBendahara => role == UserRole.bendahara;
  bool get isWarga => role == UserRole.warga;

  // Nama role dalam bahasa Indonesia untuk ditampilkan di layar.
  String get roleLabel {
    switch (role) {
      case UserRole.admin:
        return 'Admin';
      case UserRole.rt:
        return 'Ketua RT';
      case UserRole.bendahara:
        return 'Bendahara';
      case UserRole.warga:
        return 'Warga';
    }
  }

  // ---------- Hak akses ----------

  // Melihat daftar dan detail data warga.
  bool get canViewWarga => isAdmin || isRt || isBendahara;

  // Tambah, ubah, hapus data warga. Hanya Admin.
  bool get canManageWarga => isAdmin;

  // Menyetujui atau menolak surat.
  // Mau khusus Ketua RT saja? Ganti menjadi: isRt
  bool get canApproveSurat => isAdmin || isRt;

  // Membuat, mengubah, menghapus pengumuman.
  bool get canManageAnnouncement => isAdmin;

  // Mengelola iuran dan memverifikasi pembayaran.
  bool get canManageIuran => isBendahara;

    // Melihat semua tagihan dan laporan kas.
  bool get canViewAllIuran => isAdmin || isBendahara;

  // Mengubah role pengguna lain.
  bool get canChangeRole => isAdmin;

  // Membuat AppUser dari data Firestore (Map).
  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    return AppUser(
      uid: uid,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      nik: map['nik'] ?? '',
      role: roleFromString(map['role']),
    );
  }
}