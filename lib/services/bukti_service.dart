import 'dart:convert';
import 'package:image_picker/image_picker.dart';

class BuktiService {
  final ImagePicker _picker = ImagePicker();

  // Batas panjang teks bukti. Firestore membatasi satu dokumen 1 MB,
  // dan aturan keamanan kita membatasi di bawah 800.000 karakter.
  static const int maxChars = 700000;

  // Memilih foto dari galeri atau kamera, lalu mengembalikannya sebagai teks.
  // Mengembalikan null kalau pengguna membatalkan.
  Future<String?> pilih(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 1000,
      maxHeight: 1000,
      imageQuality: 60,
    );
    if (file == null) return null;

    final bytes = await file.readAsBytes();
    final teks = base64Encode(bytes);
    if (teks.length > maxChars) {
      throw Exception('Foto terlalu besar. Pilih foto lain atau foto ulang.');
    }
    return teks;
  }
}