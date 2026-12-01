import 'package:flutter_test/flutter_test.dart';
import 'package:speakup_kids/domain/materi.dart';
import 'package:speakup_kids/domain/progres.dart';

Level _level(String id, int tahap, int urutan) => Level(
  id: id,
  tahap: tahap,
  urutanDalamTahap: urutan,
  judul: id,
  jenis: JenisLevel.kata,
  ikon: '⭐',
);

/// Tiga Tahap, masing-masing 7 Level (5 gratis + 2 premium).
Kurikulum _kurikulum() => Kurikulum(
  tahap: [
    for (var t = 1; t <= 3; t++)
      Tahap(
        nomor: t,
        nama: 'Tahap $t',
        usia: '',
        levels: [for (var u = 1; u <= 7; u++) _level('t$t-$u', t, u)],
      ),
  ],
  tokoh: const {},
  stiker: const ['a', 'b', 'c'],
);

void main() {
  final k = _kurikulum();
  Level lv(String id) => k.levelById(id)!;

  group('hitungBintang', () {
    test('semua benar pada percobaan pertama memberi 3 Bintang', () {
      expect(hitungBintang(benarPertama: 8, totalLatihan: 8), 3);
    });
    test('sebagian benar memberi 2 Bintang', () {
      expect(hitungBintang(benarPertama: 5, totalLatihan: 8), 2);
    });
    test('selalu minimal 1 Bintang walau semua salah dulu', () {
      expect(hitungBintang(benarPertama: 0, totalLatihan: 8), 1);
    });
  });

  group('Level terbuka berurutan', () {
    test('Level pertama Tahap awal terbuka, berikutnya belum', () {
      const p = Progres(tahapAwal: 1);
      expect(p.status(lv('t1-1'), k), StatusLevel.terbuka);
      expect(p.status(lv('t1-2'), k), StatusLevel.belumTerbuka);
    });

    test('menyelesaikan Level membuka Level berikutnya', () {
      final p = const Progres(tahapAwal: 1).denganHasil('t1-1', 2);
      expect(p.status(lv('t1-2'), k), StatusLevel.terbuka);
    });

    test('Anak 10 tahun mulai di Tahap 3; Tahap sebelumnya bisa diulang', () {
      const p = Progres(tahapAwal: 3);
      expect(p.status(lv('t3-1'), k), StatusLevel.terbuka);
      expect(p.status(lv('t3-2'), k), StatusLevel.belumTerbuka);
      expect(p.status(lv('t1-3'), k), StatusLevel.terbuka);
      expect(p.status(lv('t2-5'), k), StatusLevel.terbuka);
    });

    test(
      'Level terakhir Tahap selesai membuka Level pertama Tahap berikutnya',
      () {
        var p = const Progres(tahapAwal: 1, sudahBeli: true);
        for (var u = 1; u <= 7; u++) {
          p = p.denganHasil('t1-$u', 1);
        }
        expect(p.status(lv('t2-1'), k), StatusLevel.terbuka);
      },
    );
  });

  group('Materi Gratis dan Premium', () {
    test('lima Level pertama setiap Tahap gratis', () {
      const p = Progres(tahapAwal: 2);
      expect(p.termasukGratis(lv('t2-5')), isTrue);
      expect(p.termasukGratis(lv('t2-6')), isFalse);
      expect(p.termasukGratis(lv('t3-1')), isTrue);
    });

    test(
      'Level premium terkunci tanpa Pembelian, walau sebelumnya selesai',
      () {
        var p = const Progres(tahapAwal: 1);
        for (var u = 1; u <= 5; u++) {
          p = p.denganHasil('t1-$u', 3);
        }
        expect(p.status(lv('t1-6'), k), StatusLevel.premium);
        expect(
          p.salin(sudahBeli: true).status(lv('t1-6'), k),
          StatusLevel.terbuka,
        );
      },
    );

    test('Level premium yang belum terbuka urutannya tetap tampil premium', () {
      const p = Progres(tahapAwal: 1);
      expect(p.status(lv('t1-7'), k), StatusLevel.premium);
    });
  });

  group('Bintang dan Stiker', () {
    test('Bintang terbaik yang disimpan', () {
      final p = const Progres().denganHasil('t1-1', 3).denganHasil('t1-1', 1);
      expect(p.bintang['t1-1'], 3);
    });

    test('satu Stiker setiap 10 Bintang', () {
      var p = const Progres();
      for (var u = 1; u <= 4; u++) {
        p = p.denganHasil('t1-$u', 3);
      }
      expect(p.totalBintang, 12);
      expect(p.jumlahStikerTerbuka, 1);
    });
  });

  group('levelBerikutnya', () {
    test('menunjuk Level terbuka pertama yang belum selesai di Tahap awal', () {
      final p = const Progres(tahapAwal: 2).denganHasil('t2-1', 2);
      expect(p.levelBerikutnya(k)?.id, 't2-2');
    });

    test('null bila sisa Level hanya premium', () {
      var p = const Progres(tahapAwal: 3);
      for (var u = 1; u <= 5; u++) {
        p = p.denganHasil('t3-$u', 3);
      }
      expect(p.levelBerikutnya(k), isNull);
    });
  });
}
