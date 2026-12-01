import 'package:material_ui/material_ui.dart';

import '../../keadaan.dart';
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
    return Muat(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Gambar('🦜', ukuran: 140),
          const SizedBox(width: 32),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.3, end: 1),
                duration: const Duration(milliseconds: 600),
                curve: Curves.elasticOut,
                builder: (_, s, child) =>
                    Transform.scale(scale: s, child: child),
                child: DeretBintang(widget.bintang, ukuran: 72),
              ),
              Text(_pujian, style: t.headlineSmall, key: const Key('pujian')),
              if (widget.stikerBaru.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Stiker baru: ', style: t.titleLarge),
                    for (final s in widget.stikerBaru) Gambar(s, ukuran: 48),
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
      ),
    );
  }
}
