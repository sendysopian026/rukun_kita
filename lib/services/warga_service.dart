import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/warga.dart';

class WargaService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('warga');

  // Aliran data: otomatis memberi data baru setiap ada perubahan di database.
  Stream<List<Warga>> watchAll() {
    return _col.snapshots().map(
          (snap) =>
              snap.docs.map((d) => Warga.fromMap(d.id, d.data())).toList(),
        );
  }

  // Tambah warga. Memakai transaksi supaya NIK yang sama tidak bisa
  // tersimpan dua kali, meskipun ditekan bersamaan.
  Future<void> create(Warga w) {
    final ref = _col.doc(w.nik);
    return _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (snap.exists) {
        throw Exception('NIK ${w.nik} sudah terdaftar.');
      }
      tx.set(ref, {
        ...w.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> update(Warga w) {
    return _col.doc(w.nik).update({
      ...w.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> delete(String nik) => _col.doc(nik).delete();
}