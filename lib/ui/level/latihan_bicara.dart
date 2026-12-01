import 'package:material_ui/material_ui.dart';

import '../../domain/materi.dart';
import '../../keadaan.dart';
import '../tema.dart';

/// Latihan Bicara: Anak menirukan setiap Kata lalu mendengar rekamannya di
/// samping audio asli. Tidak dinilai dan boleh dilewati.
class LatihanBicara extends StatefulWidget {
  const LatihanBicara({super.key, required this.kata, required this.onSelesai});
  final List<Kata> kata;
  final VoidCallback onSelesai;

  @override
  State<LatihanBicara> createState() => _LatihanBicaraState();
}

class _LatihanBicaraState extends State<LatihanBicara> {
  int _indeks = 0;
  bool _merekam = false;
  String? _rekaman;

  Kata get _kata => widget.kata[_indeks];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await PenyediaKeadaan.baca(context).suara
          .indonesia('Sekarang giliranmu! Tirukan Kiko, ya.');
      _dengarKiko();
    });
  }

  Future<void> _dengarKiko() =>
      PenyediaKeadaan.baca(context).suara
          .inggris(_kata.inggris, aset: _kata.audio);

  Future<void> _tombolRekam() async {
    final keadaan = PenyediaKeadaan.baca(context);
    if (!_merekam) {
      await keadaan.suara.berhenti();
      await _hapusRekaman();
      await keadaan.perekam.mulai();
      setState(() => _merekam = true);
      return;
    }
    final path = await keadaan.perekam.berhenti();
    setState(() {
      _merekam = false;
      _rekaman = path;
    });
    await _bandingkan();
  }

  /// Putar rekaman Anak, lalu suara Kiko.
  Future<void> _bandingkan() async {
    final suara = PenyediaKeadaan.baca(context).suara;
    if (_rekaman != null) {
      await suara.putarFile(_rekaman!);
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    }
    if (mounted) await _dengarKiko();
  }

  Future<void> _hapusRekaman() async {
    final r = _rekaman;
    _rekaman = null;
    if (r != null) await PenyediaKeadaan.baca(context).perekam.hapus(r);
  }

  Future<void> _lanjut() async {
    if (_merekam) await PenyediaKeadaan.baca(context).perekam.berhenti();
    _merekam = false;
    await _hapusRekaman();
    if (_indeks + 1 >= widget.kata.length) {
      widget.onSelesai();
      return;
    }
    setState(() => _indeks++);
    _dengarKiko();
  }

  Future<void> _lewati() async {
    if (_merekam) await PenyediaKeadaan.baca(context).perekam.berhenti();
    await _hapusRekaman();
    widget.onSelesai();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Stack(
      children: [
        Muat(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Gambar('🦜', ukuran: 88),
                  Text('Tirukan Kiko!', style: t.headlineSmall),
                  const SizedBox(height: 12),
                  Kartu(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 12,
                    ),
                    child: Column(
                      children: [
                        Gambar(_kata.gambar, ukuran: 96),
                        Text(_kata.inggris, style: t.displaySmall),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 48),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TombolBulat(
                    ikon: Icons.volume_up_rounded,
                    warna: Warna.oranye,
                    label: 'Dengar Kiko',
                    onTap: _merekam ? null : _dengarKiko,
                  ),
                  const SizedBox(height: 16),
                  TombolBulat(
                    key: const Key('tombol-rekam'),
                    ikon: _merekam ? Icons.stop_rounded : Icons.mic_rounded,
                    warna: Warna.merah,
                    ukuran: 96,
                    label: _merekam ? 'Berhenti merekam' : 'Rekam suaraku',
                    onTap: _tombolRekam,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _merekam
                        ? 'Merekam… sentuh lagi untuk berhenti'
                        : 'Sentuh mikrofon, lalu ucapkan!',
                    style: t.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                  if (_rekaman != null)
                    TombolBulat(
                      ikon: Icons.replay_rounded,
                      warna: Warna.biru,
                      label: 'Bandingkan lagi',
                      onTap: _bandingkan,
                    ),
                ],
              ),
              const SizedBox(width: 48),
              TombolBulat(
                key: const Key('lanjut-bicara'),
                ikon: Icons.arrow_forward_rounded,
                ukuran: 80,
                label: 'Lanjut',
                onTap: _lanjut,
              ),
            ],
          ),
        ),
        Positioned(
          right: 16,
          bottom: 8,
          child: TextButton(
            key: const Key('lewati-bicara'),
            onPressed: _lewati,
            child: const Text('Lewati'),
          ),
        ),
      ],
    );
  }
}
