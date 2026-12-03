import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'data/penyimpanan.dart';
import 'data/perekam.dart';
import 'data/suara.dart';
import 'data/toko.dart';
import 'domain/materi.dart';
import 'keadaan.dart';
import 'ui/peta_jalur.dart';
import 'ui/sambutan.dart';
import 'ui/gerak.dart';
import 'ui/tema.dart';

Future<Kurikulum> muatKurikulum(AssetBundle bundle) async {
  final teks = await bundle.loadString('assets/materi/kurikulum.json');
  return Kurikulum.fromJson(jsonDecode(teks) as Map<String, dynamic>);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  await Ilustrasi.muat(rootBundle);
  final keadaan = Keadaan(
    kurikulum: await muatKurikulum(rootBundle),
    penyimpanan: await Penyimpanan.buka(),
    toko: kIsWeb ? TokoPalsu() : TokoGooglePlay(),
    suara: SuaraPerangkat(),
    perekam: kIsWeb ? PerekamPalsu() : PerekamPerangkat(),
  );
  await keadaan.mulai();
  runApp(SpeakUpKids(keadaan: keadaan));
}

class SpeakUpKids extends StatelessWidget {
  const SpeakUpKids({super.key, required this.keadaan});
  final Keadaan keadaan;

  @override
  Widget build(BuildContext context) {
    return PenyediaKeadaan(
      keadaan: keadaan,
      child: MaterialApp(
        title: 'SpeakUp Kids',
        debugShowCheckedModeBanner: false,
        theme: temaAplikasi(),
        builder: (_, child) => LatarCeria(child: child!),
        home: const _Beranda(),
      ),
    );
  }
}

/// Sambutan saat Tahap awal belum dipilih; selebihnya peta Jalur Belajar.
class _Beranda extends StatelessWidget {
  const _Beranda();

  @override
  Widget build(BuildContext context) {
    final sudahPilih = PenyediaKeadaan.of(context).progres.tahapAwal != null;
    return sudahPilih ? const LayarPetaJalur() : const LayarSambutan();
  }
}
