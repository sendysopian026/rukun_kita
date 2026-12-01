import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/surat.dart';

class SuratService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('surat');

  List<Surat> _toList(QuerySnapshot<Map<String, dynamic>> s) =>
      s.docs.map((d) => Surat.fromMap(d.id, d.data())).toList();

  // Untuk Ketua RT dan Admin: semua pengajuan.
  Stream<List<Surat>> watchSemua() => _col.snapshots().map(_toList);

  // Untuk warga: hanya pengajuan miliknya.
  Stream<List<Surat>> watchMilik(String uid) =>
      _col.where('uid', isEqualTo: uid).snapshots().map(_toList);

  Future<void> ajukan({
    required String uid,
    required String nama,
    required String nik,
    required JenisSurat jenis,
    required String keperluan,
    String? namaUsaha,
  }) {
    return _col.add({
      'uid': uid,
      'nama': nama,
      'nik': nik,
      'jenis': jenis.name,
      'keperluan': keperluan.trim(),
      if (jenis == JenisSurat.usaha && namaUsaha != null)
        'namaUsaha': namaUsaha.trim(),
      'status': SuratStatus.menunggu.name,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> setujui(String id, String oleh) {
    return _col.doc(id).update({
      'status': SuratStatus.disetujui.name,
      'diprosesOleh': oleh,
      'diprosesAt': FieldValue.serverTimestamp(),
      'catatan': null,
    });
  }

  Future<void> tolak(String id, String oleh, String catatan) {
    return _col.doc(id).update({
      'status': SuratStatus.ditolak.name,
      'diprosesOleh': oleh,
      'diprosesAt': FieldValue.serverTimestamp(),
      'catatan': catatan,
    });
  }
}