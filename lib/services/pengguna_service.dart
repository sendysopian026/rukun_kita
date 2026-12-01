import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

class PenggunaService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('users');

  Stream<List<AppUser>> watchAll() {
    return _col.snapshots().map(
          (s) => s.docs.map((d) => AppUser.fromMap(d.id, d.data())).toList(),
        );
  }

  // Mengubah role dan NIK. NIK kosong ('') berarti hubungan dilepas.
  Future<void> update(String uid, {required UserRole role, required String nik}) {
    return _col.doc(uid).update({'role': role.name, 'nik': nik});
  }
}