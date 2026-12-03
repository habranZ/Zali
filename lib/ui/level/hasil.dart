import 'package:material_ui/material_ui.dart';

import '../../keadaan.dart';
import '../gerak.dart';
import '../tema.dart';

class LayarHasil extends StatefulWidget {
  const LayarHasil({
    super.key,
    required this.bintang,
    required this.stikerBaru,
    required this.onUlangi,
    required this.onLanjut,
  });

  final int bintang;
  final List<String> stikerBaru;
  final VoidCallback onUlangi;
  final VoidCallback onLanjut;

  @override
  State<LayarHasil> createState() => _LayarHasilState();
}

class _LayarHasilState extends State<LayarHasil> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final suara = PenyediaKeadaan.baca(context).suara;
      await suara.horee();
      await suara.indonesia(_pujian);
      if (widget.stikerBaru.isNotEmpty && mounted) {
        await suara.indonesia('Kamu dapat stiker baru!');
      }
    });
  }

  String get _pujian => switch (widget.bintang) {
    3 => 'Luar biasa! Kamu hebat sekali!',
    2 => 'Bagus sekali! Terus berlatih, ya!',
    _ => 'Kerja bagus! Ayo coba lagi supaya dapat lebih banyak bintang!',
  };

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Stack(
      children: [
        Positioned.fill(child: Muat(child: _isi(t))),
        const Positioned.fill(child: Konfeti()),
      ],
    );
  }

  Widget _isi(TextTheme t) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Muncul(child: Kiko(ukuran: 140)),
        const SizedBox(width: 32),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Bintang muncul satu per satu.
            Row(
              key: const Key('bintang-hasil'),
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 3; i++)
                  Muncul(
                    tunda: Duration(milliseconds: 250 + 300 * i),
                    dari: 0,
                    child: Transform.translate(
                      offset: Offset(0, i == 1 ? -10 : 0),
                      child: Icon(
                        i < widget.bintang
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: i < widget.bintang ? Warna.kuning : Warna.abu,
                        size: i == 1 ? 88 : 72,
                        shadows: i < widget.bintang
                            ? const [
                                Shadow(
                                  color: Color(0x66FF8C42),
                                  blurRadius: 12,
                                ),
                              ]
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            Text(_pujian, style: t.headlineSmall, key: const Key('pujian')),
            if (widget.stikerBaru.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Stiker baru: ', style: t.titleLarge),
                  for (final s in widget.stikerBaru)
                    Muncul(
                      tunda: const Duration(milliseconds: 1200),
                      dari: 0,
                      child: Berdenyut(child: Gambar(s, ukuran: 48)),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton.icon(
                  onPressed: widget.onUlangi,
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Ulangi'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(64, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                FilledButton.icon(
                  key: const Key('lanjut-hasil'),
                  onPressed: widget.onLanjut,
                  icon: const Icon(Icons.map_rounded),
                  label: const Text('Lanjut'),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
