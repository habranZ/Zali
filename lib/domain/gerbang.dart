/// Gerbang Orang Tua: soal perkalian dua digit yang angkanya ditulis dengan
/// huruf, cukup sulit untuk Anak usia 10–12 tahun.
library;

import 'dart:math';

const _satuan = [
  'nol',
  'satu',
  'dua',
  'tiga',
  'empat',
  'lima',
  'enam',
  'tujuh',
  'delapan',
  'sembilan',
];

/// Ejaan bilangan 0–999 dalam bahasa Indonesia.
String angkaKeKata(int n) {
  if (n < 0 || n > 999) throw RangeError.range(n, 0, 999);
  if (n < 10) return _satuan[n];
  if (n == 10) return 'sepuluh';
  if (n == 11) return 'sebelas';
  if (n < 20) return '${_satuan[n - 10]} belas';
  if (n < 100) {
    final puluh = '${_satuan[n ~/ 10]} puluh';
    return n % 10 == 0 ? puluh : '$puluh ${_satuan[n % 10]}';
  }
  final ratus = n ~/ 100 == 1 ? 'seratus' : '${_satuan[n ~/ 100]} ratus';
  return n % 100 == 0 ? ratus : '$ratus ${angkaKeKata(n % 100)}';
}

class SoalGerbang {
  const SoalGerbang(this.a, this.b);

  /// Bilangan dua digit (11–19).
  final int a;

  /// Bilangan satu digit (3–9).
  final int b;

  int get jawaban => a * b;

  String get teks => 'Berapa ${angkaKeKata(a)} kali ${angkaKeKata(b)}?';

  bool cek(String masukan) => int.tryParse(masukan.trim()) == jawaban;

  factory SoalGerbang.acak([Random? random]) {
    final r = random ?? Random();
    return SoalGerbang(11 + r.nextInt(9), 3 + r.nextInt(7));
  }
}
