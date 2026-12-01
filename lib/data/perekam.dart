import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

/// Perekam untuk Latihan Bicara. Rekaman hanya disimpan sementara di
/// perangkat, diputar ulang, lalu dihapus; tidak pernah dikirim ke mana pun.
abstract class Perekam {
  /// Minta izin mikrofon (dipanggil dari Ruang Orang Tua).
  Future<bool> mintaIzin();

  Future<bool> punyaIzin();

  Future<void> mulai();

  /// Berhenti merekam; mengembalikan path file sementara.
  Future<String?> berhenti();

  Future<void> hapus(String path);
}

class PerekamPerangkat implements Perekam {
  final _rec = AudioRecorder();

  @override
  Future<bool> mintaIzin() => _rec.hasPermission(request: true);

  @override
  Future<bool> punyaIzin() => _rec.hasPermission(request: false);

  @override
  Future<void> mulai() async {
    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/tirukan_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _rec.start(const RecordConfig(), path: path);
  }

  @override
  Future<String?> berhenti() => _rec.stop();

  @override
  Future<void> hapus(String path) async {
    final f = File(path);
    if (await f.exists()) await f.delete();
  }
}

/// Perekam tanpa mikrofon (web dan test).
class PerekamPalsu implements Perekam {
  PerekamPalsu({this.izin = false});
  bool izin;

  @override
  Future<bool> mintaIzin() async => izin;

  @override
  Future<bool> punyaIzin() async => izin;

  @override
  Future<void> mulai() async {}

  @override
  Future<String?> berhenti() async => null;

  @override
  Future<void> hapus(String path) async {}
}
