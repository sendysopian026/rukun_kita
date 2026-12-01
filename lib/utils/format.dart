// Mengubah angka menjadi format rupiah: 20000 -> Rp20.000
String rupiah(int angka) {
  final s = angka.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return '${angka < 0 ? '-' : ''}Rp$buf';
}

const _namaBulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

// Mengubah tanggal menjadi teks: 22 November 2026
String tanggal(DateTime d) => '${d.day} ${_namaBulan[d.month - 1]} ${d.year}';