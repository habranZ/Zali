/// Pembuatan Latihan untuk sebuah Level, disesuaikan dengan Tahapnya.
library;

import 'dart:math';

import 'materi.dart';

enum JenisLatihan {
  /// Dengar Kata, lalu sentuh gambar yang benar (tanpa teks).
  dengarPilihGambar,

  /// Baca Kata, lalu sentuh gambar yang benar.
  bacaPilihGambar,

  /// Lihat gambar dan dengar Kata, lalu susun hurufnya.
  susunHuruf,

  /// Pilih Kata yang melengkapi kalimat.
  lengkapiKalimat,

  /// Susun potongan kata menjadi kalimat.
  susunKalimat,

  /// Pertanyaan yang ditulis manual (Percakapan/Cerita).
  pertanyaan,
}

/// Satu soal dalam Level.
class Latihan {
  const Latihan({
    required this.jenis,
    required this.perintah,
    this.kata,
    this.pilihan = const [],
    this.jawaban = 0,
    this.potongan = const [],
    this.kalimatRumpang,
    this.target = const [],
  });

  final JenisLatihan jenis;

  /// Perintah dalam bahasa Indonesia (disuarakan).
  final String perintah;

  /// Kata yang sedang dilatih (bila ada).
  final Kata? kata;

  /// Pilihan jawaban (gambar dan/atau teks).
  final List<Pilihan> pilihan;
  final int jawaban;

  /// Potongan acak untuk susunHuruf/susunKalimat.
  final List<String> potongan;

  /// Kalimat dengan "___" untuk lengkapiKalimat.
  final String? kalimatRumpang;

  /// Urutan potongan yang benar untuk susunHuruf/susunKalimat.
  final List<String> target;

  bool get berupaSusunan =>
      jenis == JenisLatihan.susunHuruf || jenis == JenisLatihan.susunKalimat;
}

/// Jenis Latihan untuk Kata di setiap Tahap. Jenis pertama dipakai untuk
/// semua Kata; jenis lain digilir agar Level tetap 3–7 menit.
const Map<int, List<JenisLatihan>> jenisLatihanPerTahap = {
  1: [JenisLatihan.dengarPilihGambar],
  2: [
    JenisLatihan.dengarPilihGambar,
    JenisLatihan.bacaPilihGambar,
    JenisLatihan.susunHuruf,
  ],
  3: [
    JenisLatihan.bacaPilihGambar,
    JenisLatihan.lengkapiKalimat,
    JenisLatihan.susunKalimat,
  ],
};

List<Latihan> buatLatihan(Level level, {Random? random}) {
  final r = random ?? Random();
  switch (level.jenis) {
    case JenisLevel.percakapan:
    case JenisLevel.cerita:
      return [
        for (final p in level.pertanyaan)
          Latihan(
            jenis: JenisLatihan.pertanyaan,
            perintah: p.perintah,
            pilihan: p.pilihan,
            jawaban: p.jawaban,
          ),
      ];
    case JenisLevel.kata:
      return _latihanKata(level, r);
  }
}

List<Latihan> _latihanKata(Level level, Random r) {
  final jenis = jenisLatihanPerTahap[level.tahap] ?? jenisLatihanPerTahap[1]!;
  final hasil = <Latihan>[];
  for (final k in level.kata) {
    hasil.add(_satu(jenis.first, k, level.kata, r));
  }
  if (jenis.length > 1) {
    final lain = jenis.sublist(1);
    for (final (i, k) in level.kata.indexed) {
      var j = lain[i % lain.length];
      if (!_bisa(j, k)) j = _bisa(lain.first, k) ? lain.first : jenis.first;
      hasil.add(_satu(j, k, level.kata, r));
    }
  }
  hasil.shuffle(r);
  return hasil;
}

bool _bisa(JenisLatihan j, Kata k) => switch (j) {
  JenisLatihan.susunHuruf =>
    k.inggris.length <= 7 && RegExp(r'^[a-zA-Z]+$').hasMatch(k.inggris),
  JenisLatihan.lengkapiKalimat || JenisLatihan.susunKalimat =>
    k.kalimat != null &&
        k.kalimat!.toLowerCase().contains(k.inggris.toLowerCase()),
  _ => true,
};

Latihan _satu(JenisLatihan jenis, Kata k, List<Kata> semua, Random r) {
  switch (jenis) {
    case JenisLatihan.dengarPilihGambar:
    case JenisLatihan.bacaPilihGambar:
      final opsi = _opsi(k, semua, r);
      return Latihan(
        jenis: jenis,
        perintah: jenis == JenisLatihan.dengarPilihGambar
            ? 'Dengarkan, lalu sentuh gambarnya!'
            : 'Sentuh gambar yang cocok!',
        kata: k,
        pilihan: [for (final o in opsi) Pilihan(gambar: o.gambar)],
        jawaban: opsi.indexOf(k),
      );
    case JenisLatihan.susunHuruf:
      final huruf = k.inggris.toLowerCase().split('');
      return Latihan(
        jenis: jenis,
        perintah: 'Susun hurufnya!',
        kata: k,
        target: huruf,
        potongan: _acak(huruf, r),
      );
    case JenisLatihan.lengkapiKalimat:
      final opsi = _opsi(k, semua, r);
      final pola = RegExp(RegExp.escape(k.inggris), caseSensitive: false);
      return Latihan(
        jenis: jenis,
        perintah: 'Pilih kata yang tepat!',
        kata: k,
        kalimatRumpang: k.kalimat!.replaceFirst(pola, '___'),
        pilihan: [
          for (final o in opsi) Pilihan(gambar: o.gambar, teks: o.inggris),
        ],
        jawaban: opsi.indexOf(k),
      );
    case JenisLatihan.susunKalimat:
      final kataKalimat = k.kalimat!.split(' ');
      return Latihan(
        jenis: jenis,
        perintah: 'Susun kalimatnya!',
        kata: k,
        target: kataKalimat,
        potongan: _acak(kataKalimat, r),
      );
    case JenisLatihan.pertanyaan:
      throw ArgumentError('Pertanyaan tidak dibuat dari Kata');
  }
}

/// Tiga pilihan: Kata yang benar dan dua pengecoh dari Level yang sama.
List<Kata> _opsi(Kata benar, List<Kata> semua, Random r) {
  final pengecoh = semua.where((k) => k.id != benar.id).toList()..shuffle(r);
  return [benar, ...pengecoh.take(2)]..shuffle(r);
}

/// Acak urutan, dan pastikan hasilnya tidak sama dengan urutan asli.
List<String> _acak(List<String> asli, Random r) {
  final hasil = [...asli];
  if (asli.toSet().length < 2) return hasil;
  do {
    hasil.shuffle(r);
  } while (_sama(hasil, asli));
  return hasil;
}

bool _sama(List<String> a, List<String> b) {
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
