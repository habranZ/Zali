import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speakup_kids/data/penyimpanan.dart';
import 'package:speakup_kids/data/perekam.dart';
import 'package:speakup_kids/data/suara.dart';
import 'package:speakup_kids/data/toko.dart';
import 'package:speakup_kids/domain/materi.dart';
import 'package:speakup_kids/domain/progres.dart';
import 'package:speakup_kids/keadaan.dart';
import 'package:speakup_kids/main.dart';
import 'package:speakup_kids/ui/tema.dart';
import 'package:flutter/services.dart';

import 'dart:convert';

/// Ukuran HP landscape kecil (logical pixel).
const _ukuranHp = Size(760, 360);

Future<Keadaan> _buatKeadaan({
  Map<String, Object> awal = const {},
  TokoPalsu? toko,
}) async {
  SharedPreferences.setMockInitialValues(awal);
  return Keadaan(
    kurikulum: Kurikulum.fromJson(
      jsonDecode(File('assets/materi/kurikulum.json').readAsStringSync())
          as Map<String, dynamic>,
    ),
    penyimpanan: await Penyimpanan.buka(),
    toko: toko ?? TokoPalsu(),
    suara: SuaraSenyap(),
    perekam: PerekamPalsu(),
  );
}

Future<void> _jalankan(WidgetTester tester, Keadaan keadaan) async {
  tester.view.physicalSize = _ukuranHp;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // Animasi yang berulang terus dimatikan, seperti pada HP yang meminta
  // animasi dikurangi, supaya pumpAndSettle bisa selesai.
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await tester.runAsync(() => Ilustrasi.muat(rootBundle));
  await tester.pumpWidget(SpeakUpKids(keadaan: keadaan));
  await tester.pumpAndSettle();
}

/// Jawab Gerbang Orang Tua dengan benar.
Future<void> _lewatiGerbang(WidgetTester tester) async {
  final soal = tester.widget<Text>(find.byKey(const Key('soal-gerbang'))).data!;
  const angka = {
    'dua': 2,
    'tiga': 3,
    'empat': 4,
    'lima': 5,
    'enam': 6,
    'tujuh': 7,
    'delapan': 8,
    'sembilan': 9,
    'sebelas': 11,
  };
  final m = RegExp(r'Berapa (.+) kali (\w+)\?').firstMatch(soal)!;
  final kiri = m.group(1)!;
  final a = kiri == 'sebelas' ? 11 : 10 + angka[kiri.replaceAll(' belas', '')]!;
  final jawaban = '${a * angka[m.group(2)!]!}';
  for (final c in jawaban.split('')) {
    await tester.tap(find.byKey(Key('tombol-$c')));
    await tester.pump();
  }
  await tester.tap(find.byKey(const Key('tombol-OK')));
  await tester.pumpAndSettle();
}

/// Mainkan Level yang sedang terbuka sampai layar hasil, selalu menjawab benar.
Future<void> _mainkanLevel(
  WidgetTester tester,
  Keadaan keadaan,
  Level level,
) async {
  final suara = keadaan.suara as SuaraSenyap;
  while (find.byKey(const Key('lanjut')).evaluate().isNotEmpty) {
    await tester.tap(find.byKey(const Key('lanjut')));
    await tester.pumpAndSettle();
  }
  for (var putaran = 0; putaran < 30; putaran++) {
    if (find.byKey(const Key('pujian')).evaluate().isNotEmpty) return;
    final pilihan = find.byKey(const Key('pilihan-0'));
    expect(pilihan, findsOneWidget, reason: 'Latihan pilihan diharapkan');
    // Cari jawaban benar: coba setiap pilihan; jawaban salah boleh diulang.
    for (var i = 0; i < 3; i++) {
      final f = find.byKey(Key('pilihan-$i'));
      if (f.evaluate().isEmpty) break;
      final sebelum = suara.riwayat.length;
      await tester.tap(f);
      await tester.pump(const Duration(milliseconds: 50));
      if (suara.riwayat.sublist(sebelum).contains('benar')) break;
    }
    await tester.pumpAndSettle();
  }
  fail('Level ${level.id} tidak selesai');
}

void main() {
  testWidgets('pertama kali: Orang Tua melewati Gerbang dan memilih Tahap', (
    tester,
  ) async {
    final keadaan = await _buatKeadaan();
    await _jalankan(tester, keadaan);

    expect(find.text('Panggil Orang Tua'), findsOneWidget);
    await tester.tap(find.byKey(const Key('panggil-orang-tua')));
    await tester.pumpAndSettle();

    // Jawaban salah ditolak.
    await tester.tap(find.byKey(const Key('tombol-1')));
    await tester.tap(find.byKey(const Key('tombol-OK')));
    await tester.pumpAndSettle();
    expect(find.text('Jawaban belum tepat, coba lagi.'), findsOneWidget);

    await _lewatiGerbang(tester);
    await tester.tap(find.byKey(const Key('pilih-tahap-2')));
    await tester.pumpAndSettle();

    expect(keadaan.progres.tahapAwal, 2);
    expect(find.byKey(const Key('level-t2-keluarga')), findsOneWidget);
  });

  testWidgets('Anak Tahap 1 menyelesaikan Level dan mendapat Bintang', (
    tester,
  ) async {
    final keadaan = await _buatKeadaan(awal: {'tahapAwal': 1});
    await _jalankan(tester, keadaan);

    final level = keadaan.kurikulum.levelById('t1-hewan')!;
    await tester.tap(find.byKey(const Key('level-t1-hewan')));
    await tester.pumpAndSettle();
    await _mainkanLevel(tester, keadaan, level);

    expect(keadaan.progres.selesai(level), isTrue);
    expect(keadaan.progres.bintang['t1-hewan'], inInclusiveRange(1, 3));

    await tester.tap(find.byKey(const Key('lanjut-hasil')));
    await tester.pumpAndSettle();
    expect(
      keadaan.status(keadaan.kurikulum.levelById('t1-warna')!),
      StatusLevel.terbuka,
    );
  });

  testWidgets('setiap jenis Level bisa dimainkan tanpa layout meluap', (
    tester,
  ) async {
    final semua = <String, int>{};
    final keadaanAwal = await _buatKeadaan();
    for (final l in keadaanAwal.kurikulum.jalur) {
      semua[l.id] = 3;
    }
    for (final tahap in [1, 2, 3]) {
      for (final level in keadaanAwal.kurikulum.tahap[tahap - 1].levels) {
        final keadaan = await _buatKeadaan(
          awal: {
            'tahapAwal': tahap,
            'sudahBeli': true,
            'bintang': jsonEncode(semua),
          },
        );
        await _jalankan(tester, keadaan);
        await tester.ensureVisible(find.byKey(Key('level-${level.id}')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(Key('level-${level.id}')));
        await tester.pumpAndSettle();
        // Susun huruf/kalimat tidak bisa dijawab dengan pilihan; lewati
        // Level yang memakainya, tapi layoutnya tetap sudah tergambar.
        try {
          await _mainkanLevel(tester, keadaan, level);
        } on TestFailure {
          if (find.byKey(const Key('potongan-0')).evaluate().isEmpty) rethrow;
        }
        await tester.pumpWidget(const SizedBox());
      }
    }
  });

  testWidgets('Level premium terkunci sampai Orang Tua membeli', (
    tester,
  ) async {
    final toko = TokoPalsu(hasilBeli: HasilPembelian.berhasil);
    final selesai = {
      for (final l in [
        't1-hewan',
        't1-warna',
        't1-buah',
        't1-halo',
        't1-apel-merah',
      ])
        l: 2,
    };
    final keadaan = await _buatKeadaan(
      awal: {'tahapAwal': 1, 'bintang': jsonEncode(selesai)},
      toko: toko,
    );
    await _jalankan(tester, keadaan);
    final premium = keadaan.kurikulum.levelById('t1-angka')!;
    expect(keadaan.status(premium), StatusLevel.premium);

    await tester.ensureVisible(find.byKey(const Key('level-t1-angka')));
    await tester.tap(find.byKey(const Key('level-t1-angka')));
    await tester.pumpAndSettle();
    expect(find.textContaining('masih terkunci'), findsOneWidget);
    await tester.tap(find.text('Oke!'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('tombol-orang-tua')));
    await tester.pumpAndSettle();
    await _lewatiGerbang(tester);
    expect(find.text('Ruang Orang Tua'), findsOneWidget);
    expect(find.text('Kata dipelajari'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('tombol-beli')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tombol-beli')));
    await tester.pumpAndSettle();
    expect(keadaan.progres.sudahBeli, isTrue);
    expect(keadaan.status(premium), StatusLevel.terbuka);
  });

  testWidgets(
    'Latihan Bicara tidak bisa diaktifkan bila izin mikrofon ditolak',
    (tester) async {
      final keadaan = await _buatKeadaan(awal: {'tahapAwal': 1});
      await _jalankan(tester, keadaan);
      await tester.tap(find.byKey(const Key('tombol-orang-tua')));
      await tester.pumpAndSettle();
      await _lewatiGerbang(tester);

      await tester.tap(find.byKey(const Key('saklar-latihan-bicara')));
      await tester.pumpAndSettle();
      expect(keadaan.pengaturan.latihanBicara, isFalse);
      expect(find.textContaining('Izin mikrofon ditolak'), findsOneWidget);

      (keadaan.perekam as PerekamPalsu).izin = true;
      await tester.tap(find.byKey(const Key('saklar-latihan-bicara')));
      await tester.pumpAndSettle();
      expect(keadaan.pengaturan.latihanBicara, isTrue);
    },
  );
}
