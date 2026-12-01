/// Aturan progres Anak: Level terbuka, Materi Gratis/Premium, Bintang, Stiker.
library;

import 'materi.dart';

/// Banyaknya Level pertama di setiap Tahap yang termasuk Materi Gratis.
const levelGratisPerTahap = 5;

/// Bintang yang dibutuhkan untuk membuka satu Stiker.
const bintangPerStiker = 10;

enum StatusLevel {
  /// Sudah bisa dimainkan.
  terbuka,

  /// Level sebelumnya belum selesai.
  belumTerbuka,

  /// Materi Premium dan belum ada Pembelian.
  premium,
}

/// Bintang 1–3 dari jumlah Latihan yang dijawab benar pada percobaan pertama.
/// Level yang diselesaikan selalu memberi minimal 1 Bintang.
int hitungBintang({required int benarPertama, required int totalLatihan}) {
  if (totalLatihan <= 0) return 3;
  final rasio = benarPertama / totalLatihan;
  if (rasio >= 0.9) return 3;
  if (rasio >= 0.6) return 2;
  return 1;
}

/// Keadaan progres satu Anak (tidak bergantung pada penyimpanan).
class Progres {
  const Progres({
    this.tahapAwal,
    this.bintang = const {},
    this.sudahBeli = false,
  });

  /// Tahap yang dipilih Orang Tua saat pertama kali membuka aplikasi.
  /// `null` berarti belum dipilih.
  final int? tahapAwal;

  /// Bintang terbaik per id Level yang sudah diselesaikan.
  final Map<String, int> bintang;

  /// Apakah Orang Tua sudah melakukan Pembelian.
  final bool sudahBeli;

  int get totalBintang => bintang.values.fold(0, (a, b) => a + b);

  int get jumlahStikerTerbuka => totalBintang ~/ bintangPerStiker;

  bool selesai(Level level) => bintang.containsKey(level.id);

  bool termasukGratis(Level level) =>
      level.urutanDalamTahap <= levelGratisPerTahap;

  StatusLevel status(Level level, Kurikulum kurikulum) {
    if (!sudahBeli && !termasukGratis(level)) return StatusLevel.premium;
    return _terbukaSecaraUrutan(level, kurikulum)
        ? StatusLevel.terbuka
        : StatusLevel.belumTerbuka;
  }

  bool _terbukaSecaraUrutan(Level level, Kurikulum kurikulum) {
    final awal = tahapAwal ?? 1;
    // Level di Tahap sebelum Tahap awal boleh dibuka untuk mengulang.
    if (level.tahap < awal) return true;
    final jalur = kurikulum.jalur;
    final i = jalur.indexWhere((l) => l.id == level.id);
    if (i < 0) return false;
    final titikMulai = jalur.indexWhere((l) => l.tahap >= awal);
    if (i == titikMulai) return true;
    return selesai(jalur[i - 1]);
  }

  /// Level berikutnya yang sebaiknya dimainkan Anak, atau null bila tidak ada.
  Level? levelBerikutnya(Kurikulum kurikulum) {
    for (final l in kurikulum.jalur) {
      if (l.tahap < (tahapAwal ?? 1)) continue;
      if (!selesai(l) && status(l, kurikulum) == StatusLevel.terbuka) return l;
    }
    return null;
  }

  /// Simpan hasil Level; Bintang terbaik yang dipertahankan.
  Progres denganHasil(String levelId, int bintangBaru) {
    final lama = bintang[levelId] ?? 0;
    if (bintangBaru <= lama) return this;
    return salin(bintang: {...bintang, levelId: bintangBaru});
  }

  Progres salin({int? tahapAwal, Map<String, int>? bintang, bool? sudahBeli}) =>
      Progres(
        tahapAwal: tahapAwal ?? this.tahapAwal,
        bintang: bintang ?? this.bintang,
        sudahBeli: sudahBeli ?? this.sudahBeli,
      );
}
