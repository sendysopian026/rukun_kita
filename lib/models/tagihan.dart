// Status pembayaran iuran.
enum TagihanStatus { belum, menunggu, lunas }

extension TagihanStatusLabel on TagihanStatus {
  String get label {
    switch (this) {
      case TagihanStatus.belum:
        return 'Belum Bayar';
      case TagihanStatus.menunggu:
        return 'Menunggu Verifikasi';
      case TagihanStatus.lunas:
        return 'Lunas';
    }
  }
}

enum MetodeBayar { tunai, transfer }

extension MetodeBayarLabel on MetodeBayar {
  String get label => this == MetodeBayar.tunai ? 'Tunai' : 'Transfer';
}

TagihanStatus tagihanStatusFromString(String? v) {
  return TagihanStatus.values.firstWhere(
    (s) => s.name == v,
    orElse: () => TagihanStatus.belum,
  );
}

MetodeBayar? metodeFromString(String? v) {
  for (final m in MetodeBayar.values) {
    if (m.name == v) return m;
  }
  return null;
}

class Tagihan {
  final String id; // bentuk: 2026-11_<nik>
  final String nik;
  final String nama;
  final String periode; // bentuk: 2026-11
  final int nominal;
  final TagihanStatus status;
  final MetodeBayar? metode;
  final String? bukti; // foto bukti transfer (diisi di tahap 7C)
  final String? catatan; // alasan kalau pembayaran ditolak

  const Tagihan({
    required this.id,
    required this.nik,
    required this.nama,
    required this.periode,
    required this.nominal,
    required this.status,
    this.metode,
    this.bukti,
    this.catatan,
  });

  static const _bulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  // ID dokumen = periode + NIK, jadi satu warga hanya punya satu tagihan per bulan.
  static String idFor(String periode, String nik) => '${periode}_$nik';

  // Periode bulan ini, misal "2026-11".
  static String periodeSekarang() {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}';
  }

  // "2026-11" menjadi "November 2026".
  String get periodeLabel {
    final parts = periode.split('-');
    if (parts.length != 2) return periode;
    final m = int.tryParse(parts[1]) ?? 0;
    if (m < 1 || m > 12) return periode;
    return '${_bulan[m - 1]} ${parts[0]}';
  }

  factory Tagihan.fromMap(String id, Map<String, dynamic> map) {
    return Tagihan(
      id: id,
      nik: map['nik'] ?? '',
      nama: map['nama'] ?? '',
      periode: map['periode'] ?? '',
      nominal: (map['nominal'] as num?)?.toInt() ?? 0,
      status: tagihanStatusFromString(map['status']),
      metode: metodeFromString(map['metode']),
      bukti: map['bukti'],
      catatan: map['catatan'],
    );
  }
}