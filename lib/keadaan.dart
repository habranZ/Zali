import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'data/penyimpanan.dart';
import 'data/perekam.dart';
import 'data/suara.dart';
import 'data/toko.dart';
import 'domain/materi.dart';
import 'domain/progres.dart';

/// Keadaan aplikasi: materi, Progres Anak, Pengaturan, dan layanan perangkat.
class Keadaan extends ChangeNotifier {
  Keadaan({
    required this.kurikulum,
    required this.penyimpanan,
    required this.toko,
    required this.suara,
    required this.perekam,
  }) : _progres = penyimpanan.bacaProgres(),
       _pengaturan = penyimpanan.bacaPengaturan() {
    toko.onPembelianTerkonfirmasi = _tandaiSudahBeli;
    suara.efekSuara = _pengaturan.efekSuara;
  }

  final Kurikulum kurikulum;
  final Penyimpanan penyimpanan;
  final Toko toko;
  final Suara suara;
  final Perekam perekam;

  Progres _progres;
  Pengaturan _pengaturan;

  Progres get progres => _progres;
  Pengaturan get pengaturan => _pengaturan;

  Future<void> mulai() async {
    await toko.mulai();
    // Jangan menunggu musik: pemutaran bisa tertahan (mis. kebijakan autoplay)
    // dan tidak boleh menghalangi aplikasi terbuka.
    unawaited(suara.aturMusik(_pengaturan.musik));
  }

  Future<void> _ubahProgres(Progres p) async {
    _progres = p;
    notifyListeners();
    await penyimpanan.simpanProgres(p);
  }

  Future<void> pilihTahapAwal(int tahap) =>
      _ubahProgres(_progres.salin(tahapAwal: tahap));

  /// Simpan Bintang hasil Level. Mengembalikan Stiker yang baru terbuka.
  Future<List<String>> simpanHasil(String levelId, int bintang) async {
    final stikerLama = _progres.jumlahStikerTerbuka;
    await _ubahProgres(_progres.denganHasil(levelId, bintang));
    final stikerBaru = _progres.jumlahStikerTerbuka;
    return [
      for (
        var i = stikerLama;
        i < stikerBaru && i < kurikulum.stiker.length;
        i++
      )
        kurikulum.stiker[i],
    ];
  }

  void _tandaiSudahBeli() {
    if (_progres.sudahBeli) return;
    _ubahProgres(_progres.salin(sudahBeli: true));
  }

  Future<void> ubahPengaturan(Pengaturan p) async {
    _pengaturan = p;
    suara.efekSuara = p.efekSuara;
    unawaited(suara.aturMusik(p.musik));
    notifyListeners();
    await penyimpanan.simpanPengaturan(p);
  }

  StatusLevel status(Level level) => _progres.status(level, kurikulum);
}

/// Menyediakan [Keadaan] ke seluruh widget.
class PenyediaKeadaan extends InheritedNotifier<Keadaan> {
  const PenyediaKeadaan({
    super.key,
    required Keadaan keadaan,
    required super.child,
  }) : super(notifier: keadaan);

  static Keadaan of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PenyediaKeadaan>()!.notifier!;

  static Keadaan baca(BuildContext context) =>
      context.getInheritedWidgetOfExactType<PenyediaKeadaan>()!.notifier!;
}
