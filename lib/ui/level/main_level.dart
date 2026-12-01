import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/latihan.dart';
import '../../domain/materi.dart';
import '../../domain/progres.dart';
import '../../keadaan.dart';
import '../tema.dart';
import 'hasil.dart';
import 'latihan_bicara.dart';
import 'layar_latihan.dart';
import 'pengenalan.dart';

enum _Fase { pengenalan, latihan, bicara, hasil }

/// Memainkan satu Level: pengenalan materi → Latihan → (Latihan Bicara) → hasil.
class LayarLevel extends StatefulWidget {
  const LayarLevel({super.key, required this.level});
  final Level level;

  @override
  State<LayarLevel> createState() => _LayarLevelState();
}

class _LayarLevelState extends State<LayarLevel> {
  _Fase _fase = _Fase.pengenalan;
  late List<Latihan> _latihan;
  int _bintang = 0;
  List<String> _stikerBaru = const [];

  @override
  void initState() {
    super.initState();
    _latihan = buatLatihan(widget.level);
  }

  bool get _adaLatihanBicara {
    final keadaan = PenyediaKeadaan.baca(context);
    return widget.level.jenis == JenisLevel.kata &&
        keadaan.pengaturan.latihanBicara &&
        !kIsWeb;
  }

  void _keLatihan() => setState(() => _fase = _Fase.latihan);

  Future<void> _latihanSelesai(int benarPertama) async {
    _bintang = hitungBintang(
      benarPertama: benarPertama,
      totalLatihan: _latihan.length,
    );
    if (_adaLatihanBicara) {
      setState(() => _fase = _Fase.bicara);
    } else {
      await _keHasil();
    }
  }

  Future<void> _keHasil() async {
    final keadaan = PenyediaKeadaan.baca(context);
    final stiker = await keadaan.simpanHasil(widget.level.id, _bintang);
    if (!mounted) return;
    setState(() {
      _stikerBaru = stiker;
      _fase = _Fase.hasil;
    });
  }

  void _ulangi() => setState(() {
    _latihan = buatLatihan(widget.level);
    _fase = _Fase.pengenalan;
  });

  late Keadaan _keadaan;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _keadaan = PenyediaKeadaan.baca(context);
  }

  @override
  void dispose() {
    _keadaan.suara.berhenti();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isi = switch (_fase) {
      _Fase.pengenalan => Pengenalan(
        level: widget.level,
        onSelesai: _keLatihan,
      ),
      _Fase.latihan => LayarLatihan(
        key: ValueKey(_latihan),
        level: widget.level,
        latihan: _latihan,
        onSelesai: _latihanSelesai,
      ),
      _Fase.bicara => LatihanBicara(
        kata: widget.level.kata,
        onSelesai: _keHasil,
      ),
      _Fase.hasil => LayarHasil(
        bintang: _bintang,
        stikerBaru: _stikerBaru,
        onUlangi: _ulangi,
        onLanjut: () => Navigator.of(context).pop(),
      ),
    };
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    key: const Key('tutup-level'),
                    iconSize: 36,
                    tooltip: 'Kembali ke peta',
                    icon: const Icon(Icons.close_rounded, color: Warna.teks),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 8),
                  Gambar(widget.level.ikon, ukuran: 32),
                  const SizedBox(width: 8),
                  Text(
                    widget.level.judul,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
            Expanded(child: isi),
          ],
        ),
      ),
    );
  }
}
