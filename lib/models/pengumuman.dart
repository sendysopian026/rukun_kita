import 'package:cloud_firestore/cloud_firestore.dart';

class Pengumuman {
  final String id;
  final String judul;
  final String isi;
  final String penulis;
  final DateTime? createdAt; // tanggal terbit
  final DateTime? updatedAt; // diisi kalau pernah diubah

  const Pengumuman({
    required this.id,
    required this.judul,
    required this.isi,
    required this.penulis,
    this.createdAt,
    this.updatedAt,
  });

  factory Pengumuman.fromMap(String id, Map<String, dynamic> map) {
    final c = map['createdAt'];
    final u = map['updatedAt'];
    return Pengumuman(
      id: id,
      judul: map['judul'] ?? '',
      isi: map['isi'] ?? '',
      penulis: map['penulis'] ?? '',
      // Bernilai null sesaat setelah dikirim, sebelum server mengisi waktunya.
      createdAt: c is Timestamp ? c.toDate() : null,
      updatedAt: u is Timestamp ? u.toDate() : null,
    );
  }
}