import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:speakup_kids/domain/latihan.dart';
import 'package:speakup_kids/domain/materi.dart';

/// Memeriksa isi assets/materi/kurikulum.json agar materi yang ditulis
/// tangan tidak rusak.
void main() {
  final kurikulum = Kurikulum.fromJson(
    jsonDecode(File('assets/materi/kurikulum.json').readAsStringSync())
        as Map<String, dynamic>,
  );

  test('ada tiga Tahap berurutan untuk usia 3–12 tahun', () {
    expect(kurikulum.tahap.map((t) => t.nomor), [1, 2, 3]);
  });

  test('setiap Tahap punya lebih dari 5 Level (ada Materi Premium)', () {
    for (final t in kurikulum.tahap) {
      expect(t.levels.length, greaterThan(5), reason: t.nama);
    }
  });

  test('id Level unik', () {
    final ids = kurikulum.jalur.map((l) => l.id).toList();
    expect(ids.toSet().length, ids.length);
  });

  test('isi setiap Level sesuai jenisnya', () {
    for (final l in kurikulum.jalur) {
      switch (l.jenis) {
        case JenisLevel.kata:
          expect(l.kata.length, greaterThanOrEqualTo(3), reason: l.id);
        case JenisLevel.percakapan:
          expect(l.ucapan, isNotEmpty, reason: l.id);
          expect(l.pertanyaan, isNotEmpty, reason: l.id);
          for (final u in l.ucapan) {
            expect(kurikulum.tokoh, contains(u.tokoh), reason: l.id);
          }
        case JenisLevel.cerita:
          expect(l.halaman, isNotEmpty, reason: l.id);
          expect(l.pertanyaan, isNotEmpty, reason: l.id);
      }
      for (final p in l.pertanyaan) {
        expect(
          p.jawaban,
          inInclusiveRange(0, p.pilihan.length - 1),
          reason: '${l.id}: ${p.perintah}',
        );
      }
    }
  });

  test('Kata Tahap 3 punya contoh kalimat yang memuat Kata itu', () {
    for (final l in kurikulum.tahap[2].levels) {
      for (final k in l.kata) {
        expect(k.kalimat, isNotNull, reason: k.id);
        expect(
          k.kalimat!.toLowerCase(),
          contains(k.inggris.toLowerCase()),
          reason: k.id,
        );
      }
    }
  });

  test('Latihan bisa dibuat untuk setiap Level dan jawabannya valid', () {
    final r = Random(7);
    for (final l in kurikulum.jalur) {
      final daftar = buatLatihan(l, random: r);
      expect(daftar, isNotEmpty, reason: l.id);
      for (final x in daftar) {
        if (x.berupaSusunan) {
          expect([...x.potongan]..sort(), [...x.target]..sort());
        } else {
          expect(x.jawaban, inInclusiveRange(0, x.pilihan.length - 1));
        }
      }
    }
  });

  test('Tahap 1 hanya memakai Latihan tanpa membaca', () {
    for (final l in kurikulum.tahap[0].levels) {
      for (final x in buatLatihan(l)) {
        expect(
          x.jenis,
          anyOf(JenisLatihan.dengarPilihGambar, JenisLatihan.pertanyaan),
        );
      }
    }
  });
}
