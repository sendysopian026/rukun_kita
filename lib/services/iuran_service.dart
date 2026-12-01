import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/tagihan.dart';
import '../models/warga.dart';

class IuranService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _tagihan =>
      _db.collection('tagihan');

  // Nominal iuran disimpan di satu dokumen: pengaturan/iuran
  DocumentReference<Map<String, dynamic>> get _setting =>
      _db.collection('pengaturan').doc('iuran');

  List<Tagihan> _toList(QuerySnapshot<Map<String, dynamic>> s) =>
      s.docs.map((d) => Tagihan.fromMap(d.id, d.data())).toList();

  // Untuk Bendahara dan Admin: semua tagihan.
  Stream<List<Tagihan>> watchSemua() => _tagihan.snapshots().map(_toList);

  // Untuk warga: hanya tagihan milik NIK-nya.
  Stream<List<Tagihan>> watchMilik(String nik) => _tagihan
      .where('nik', isEqualTo: nik)
      .snapshots()
      .map(_toList);

  Stream<int> watchNominal() => _setting
      .snapshots()
      .map((d) => (d.data()?['nominal'] as num?)?.toInt() ?? 0);

  Future<void> setNominal(int nominal) {
    return _setting.set({
      'nominal': nominal,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Membuat tagihan satu bulan untuk semua warga target.
  // Tagihan yang sudah ada dilewati, jadi tidak menimpa yang sudah lunas.
  // Mengembalikan jumlah tagihan baru yang dibuat.
  Future<int> buatTagihanBulan({
    required String periode,
    required int nominal,
    required List<Warga> target,
  }) async {
    final existing =
        await _tagihan.where('periode', isEqualTo: periode).get();
    final sudahAda = existing.docs.map((d) => d.id).toSet();

    final baru = target
        .where((w) => !sudahAda.contains(Tagihan.idFor(periode, w.nik)))
        .toList();

    // Firestore membatasi 500 tulis per batch, jadi dipecah per 400.
    for (var i = 0; i < baru.length; i += 400) {
      final batch = _db.batch();
      for (final w in baru.skip(i).take(400)) {
        batch.set(_tagihan.doc(Tagihan.idFor(periode, w.nik)), {
          'nik': w.nik,
          'nama': w.nama,
          'periode': periode,
          'nominal': nominal,
          'status': TagihanStatus.belum.name,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    }
    return baru.length;
  }

  // Warga mengajukan pembayaran.
  Future<void> ajukan(String id, MetodeBayar metode, {String? bukti}) {
    return _tagihan.doc(id).update({
      'status': TagihanStatus.menunggu.name,
      'metode': metode.name,
      'bukti': bukti,
      'catatan': null,
      'submittedAt': FieldValue.serverTimestamp(),
    });
  }

  // Bendahara menyetujui pembayaran.
  Future<void> setujui(String id, String oleh) {
    return _tagihan.doc(id).update({
      'status': TagihanStatus.lunas.name,
      'verifiedBy': oleh,
      'verifiedAt': FieldValue.serverTimestamp(),
      'catatan': null,
    });
  }

  // Bendahara menolak: tagihan kembali ke Belum Bayar dengan catatan.
  Future<void> tolak(String id, String catatan) {
    return _tagihan.doc(id).update({
      'status': TagihanStatus.belum.name,
      'catatan': catatan,
      'metode': null,
      'bukti': null,
    });
  }

  // Bendahara mencatat pembayaran tunai langsung lunas.
  Future<void> catatTunai(String id, String oleh) {
    return _tagihan.doc(id).update({
      'status': TagihanStatus.lunas.name,
      'metode': MetodeBayar.tunai.name,
      'verifiedBy': oleh,
      'verifiedAt': FieldValue.serverTimestamp(),
      'catatan': null,
    });
  }
}