import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:speakup_kids/domain/latihan.dart';
import 'package:speakup_kids/domain/materi.dart';

Level _levelKata(int tahap) => Level(
  id: 'x',
  tahap: tahap,
  urutanDalamTahap: 1,
  judul: 'x',
  jenis: JenisLevel.kata,
  ikon: '⭐',
  kata: const [
    Kata(
      id: 'cat',
      inggris: 'cat',
      arti: 'kucing',
      gambar: '🐱',
      kalimat: 'The cat is sleeping.',
    ),
    Kata(
      id: 'dog',
      inggris: 'dog',
      arti: 'anjing',
      gambar: '🐶',
      kalimat: 'My dog likes to run.',
    ),
    Kata(
      id: 'bird',
      inggris: 'bird',
      arti: 'burung',
      gambar: '🐦',
      kalimat: 'A bird can fly.',
    ),
    Kata(
      id: 'fish',
      inggris: 'fish',
      arti: 'ikan',
      gambar: '🐟',
      kalimat: 'The fish swims fast.',
    ),
  ],
);

void main() {
  test('Tahap 1: satu Latihan dengar-pilih-gambar per Kata', () {
    final l = buatLatihan(_levelKata(1), random: Random(1));
    expect(l, hasLength(4));
    expect(l.every((x) => x.jenis == JenisLatihan.dengarPilihGambar), isTrue);
    for (final x in l) {
      expect(x.pilihan, hasLength(3));
      expect(x.pilihan[x.jawaban].gambar, x.kata!.gambar);
    }
  });

  test('Tahap 2: dua Latihan per Kata, termasuk susun huruf', () {
    final l = buatLatihan(_levelKata(2), random: Random(2));
    expect(l, hasLength(8));
    final susun = l.where((x) => x.jenis == JenisLatihan.susunHuruf).toList();
    expect(susun, isNotEmpty);
    for (final x in susun) {
      expect(x.target.join(), x.kata!.inggris);
      expect(x.potongan, isNot(equals(x.target)));
    }
  });

  test('Tahap 3: lengkapi kalimat mengosongkan Kata yang dilatih', () {
    final l = buatLatihan(_levelKata(3), random: Random(3));
    final lengkapi = l
        .where((x) => x.jenis == JenisLatihan.lengkapiKalimat)
        .toList();
    expect(lengkapi, isNotEmpty);
    for (final x in lengkapi) {
      expect(x.kalimatRumpang, contains('___'));
      expect(x.kalimatRumpang, isNot(contains(x.kata!.inggris)));
      expect(x.pilihan[x.jawaban].teks, x.kata!.inggris);
    }
  });
}
