class Validators {
  // Kolom tidak boleh kosong.
  static String? required(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email wajib diisi';
    }
    final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());
    return valid ? null : 'Format email tidak valid';
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kata sandi wajib diisi';
    }
    if (value.length < 6) {
      return 'Kata sandi minimal 6 karakter';
    }
    return null;
  }

  // Nomor HP Indonesia, diawali 08 atau +62, panjang 10-14 digit.
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nomor HP wajib diisi';
    }
    final valid = RegExp(r'^(08|\+628)\d{8,12}$').hasMatch(value.trim());
    return valid ? null : 'Nomor HP tidak valid (contoh: 08123456789)';
  }

  // NIK harus tepat 16 digit angka.
  static String? nik(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'NIK wajib diisi';
    }
    final valid = RegExp(r'^\d{16}$').hasMatch(value.trim());
    return valid ? null : 'NIK harus 16 digit angka';
  }
}