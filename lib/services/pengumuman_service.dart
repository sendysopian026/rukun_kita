import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/pengumuman.dart';

class PengumumanService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('pengumuman');

  Stream<List<Pengumuman>> watchAll() {
    return _col.snapshots().map(
          (s) => s.docs.map((d) => Pengumuman.fromMap(d.id, d.data())).toList(),
        );
  }

  Future<void> buat({
    required String judul,
    required String isi,
    required String penulis,
  }) {
    return _col.add({
      'judul': judul.trim(),
      'isi': isi.trim(),
      'penulis': penulis,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> ubah(String id, {required String judul, required String isi}) {
    return _col.doc(id).update({
      'judul': judul.trim(),
      'isi': isi.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> hapus(String id) => _col.doc(id).delete();
}