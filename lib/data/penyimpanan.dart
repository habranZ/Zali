import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/progres.dart';

/// Pengaturan yang diubah Orang Tua di Ruang Orang Tua.
class Pengaturan {
  const Pengaturan({
    this.efekSuara = true,
    this.musik = true,
    this.latihanBicara = false,
  });

  final bool efekSuara;
  final bool musik;

  /// Latihan Bicara hanya muncul setelah Orang Tua mengaktifkannya.
  final bool latihanBicara;

  Pengaturan salin({bool? efekSuara, bool? musik, bool? latihanBicara}) =>
      Pengaturan(
        efekSuara: efekSuara ?? this.efekSuara,
        musik: musik ?? this.musik,
        latihanBicara: latihanBicara ?? this.latihanBicara,
      );
}

/// Menyimpan Progres dan Pengaturan di perangkat (tanpa server).
class Penyimpanan {
  Penyimpanan(this._prefs);

  final SharedPreferences _prefs;

  static Future<Penyimpanan> buka() async =>
      Penyimpanan(await SharedPreferences.getInstance());

  Progres bacaProgres() {
    final bintangJson = _prefs.getString('bintang');
    return Progres(
      tahapAwal: _prefs.getInt('tahapAwal'),
      bintang: bintangJson == null
          ? const {}
          : (jsonDecode(bintangJson) as Map).cast<String, int>(),
      sudahBeli: _prefs.getBool('sudahBeli') ?? false,
    );
  }

  Future<void> simpanProgres(Progres p) async {
    if (p.tahapAwal != null) await _prefs.setInt('tahapAwal', p.tahapAwal!);
    await _prefs.setString('bintang', jsonEncode(p.bintang));
    await _prefs.setBool('sudahBeli', p.sudahBeli);
  }

  Pengaturan bacaPengaturan() => Pengaturan(
    efekSuara: _prefs.getBool('efekSuara') ?? true,
    musik: _prefs.getBool('musik') ?? true,
    latihanBicara: _prefs.getBool('latihanBicara') ?? false,
  );

  Future<void> simpanPengaturan(Pengaturan p) async {
    await _prefs.setBool('efekSuara', p.efekSuara);
    await _prefs.setBool('musik', p.musik);
    await _prefs.setBool('latihanBicara', p.latihanBicara);
  }
}
