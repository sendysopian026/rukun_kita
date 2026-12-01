// Status tempat tinggal warga.
enum WargaStatus { tetap, kontrak, pindah }

extension WargaStatusLabel on WargaStatus {
  String get label {
    switch (this) {
      case WargaStatus.tetap:
        return 'Tetap';
      case WargaStatus.kontrak:
        return 'Kontrak';
      case WargaStatus.pindah:
        return 'Pindah';
    }
  }
}

// Kalau teks dari Firestore tidak dikenal, dianggap "tetap".
WargaStatus statusFromString(String? value) {
  return WargaStatus.values.firstWhere(
    (s) => s.name == value,
    orElse: () => WargaStatus.tetap,
  );
}

class Warga {
  final String nik; // juga dipakai sebagai ID dokumen
  final String nama;
  final String phone;
  final String alamat;
  final WargaStatus status;

  const Warga({
    required this.nik,
    required this.nama,
    required this.phone,
    required this.alamat,
    required this.status,
  });

  String get id => nik;

  // NIK disamarkan untuk tampilan daftar: 327301******0001
  String get nikMasked {
    if (nik.length != 16) return nik;
    return '${nik.substring(0, 6)}******${nik.substring(12)}';
  }

  factory Warga.fromMap(String id, Map<String, dynamic> map) {
    return Warga(
      nik: map['nik'] ?? id,
      nama: map['nama'] ?? '',
      phone: map['phone'] ?? '',
      alamat: map['alamat'] ?? '',
      status: statusFromString(map['status']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nik': nik,
      'nama': nama,
      'phone': phone,
      'alamat': alamat,
      'status': status.name,
    };
  }
}