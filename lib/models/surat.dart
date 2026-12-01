import 'package:cloud_firestore/cloud_firestore.dart';

enum JenisSurat { pengantar, domisili, usaha }

extension JenisSuratLabel on JenisSurat {
  String get label {
    switch (this) {
      case JenisSurat.pengantar:
        return 'Surat Pengantar';
      case JenisSurat.domisili:
        return 'Surat Keterangan Domisili';
      case JenisSurat.usaha:
        return 'Surat Keterangan Usaha';
    }
  }
}

enum SuratStatus { menunggu, disetujui, ditolak }

extension SuratStatusLabel on SuratStatus {
  String get label {
    switch (this) {
      case SuratStatus.menunggu:
        return 'Menunggu';
      case SuratStatus.disetujui:
        return 'Disetujui';
      case SuratStatus.ditolak:
        return 'Ditolak';
    }
  }
}

JenisSurat jenisFromString(String? v) {
  return JenisSurat.values.firstWhere(
    (j) => j.name == v,
    orElse: () => JenisSurat.pengantar,
  );
}

SuratStatus suratStatusFromString(String? v) {
  return SuratStatus.values.firstWhere(
    (s) => s.name == v,
    orElse: () => SuratStatus.menunggu,
  );
}

class Surat {
  final String id;
  final String uid; // akun pemohon
  final String nama;
  final String nik; // boleh kosong
  final JenisSurat jenis;
  final String keperluan;
  final String? namaUsaha; // hanya untuk surat usaha
  final SuratStatus status;
  final String? catatan; // alasan penolakan
  final String? diprosesOleh;
  final DateTime? createdAt;

  const Surat({
    required this.id,
    required this.uid,
    required this.nama,
    required this.nik,
    required this.jenis,
    required this.keperluan,
    required this.status,
    this.namaUsaha,
    this.catatan,
    this.diprosesOleh,
    this.createdAt,
  });

  factory Surat.fromMap(String id, Map<String, dynamic> map) {
    final ts = map['createdAt'];
    return Surat(
      id: id,
      uid: map['uid'] ?? '',
      nama: map['nama'] ?? '',
      nik: map['nik'] ?? '',
      jenis: jenisFromString(map['jenis']),
      keperluan: map['keperluan'] ?? '',
      namaUsaha: map['namaUsaha'],
      status: suratStatusFromString(map['status']),
      catatan: map['catatan'],
      diprosesOleh: map['diprosesOleh'],
      // Bernilai null sesaat setelah dikirim, sebelum server mengisi waktunya.
      createdAt: ts is Timestamp ? ts.toDate() : null,
    );
  }
}