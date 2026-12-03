import 'package:material_ui/material_ui.dart';

import '../../domain/materi.dart';
import '../../keadaan.dart';
import '../gerak.dart';
import '../tema.dart';

/// Bagian pertama Level: mengenalkan Kata, memutar Percakapan, atau membaca
/// Cerita, satu langkah per layar.
class Pengenalan extends StatefulWidget {
  const Pengenalan({super.key, required this.level, required this.onSelesai});
  final Level level;
  final VoidCallback onSelesai;

  @override
  State<Pengenalan> createState() => _PengenalanState();
}

class _PengenalanState extends State<Pengenalan> {
  int _langkah = 0;

  /// Bertambah setiap kali materi diucapkan, untuk memicu gambar bergoyang.
  int _ucap = 0;

  int get _jumlahLangkah => switch (widget.level.jenis) {
    JenisLevel.kata => widget.level.kata.length,
    JenisLevel.percakapan => widget.level.ucapan.length,
    JenisLevel.cerita => widget.level.halaman.length,
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _suarakan());
  }

  Future<void> _suarakan() async {
    final suara = PenyediaKeadaan.baca(context).suara;
    final l = widget.level;
    setState(() => _ucap++);
    switch (l.jenis) {
      case JenisLevel.kata:
        final k = l.kata[_langkah];
        await suara.inggris(k.inggris, aset: k.audio);
      case JenisLevel.percakapan:
        await suara.inggris(l.ucapan[_langkah].inggris);
      case JenisLevel.cerita:
        await suara.inggris(l.halaman[_langkah].inggris);
    }
  }

  void _lanjut() {
    if (_langkah + 1 >= _jumlahLangkah) {
      widget.onSelesai();
      return;
    }
    setState(() => _langkah++);
    _suarakan();
  }

  void _mundur() {
    if (_langkah == 0) return;
    setState(() => _langkah--);
    _suarakan();
  }

  @override
  Widget build(BuildContext context) {
    final keadaan = PenyediaKeadaan.of(context);
    final l = widget.level;
    final isi = switch (l.jenis) {
      JenisLevel.kata => _KartuKata(kata: l.kata[_langkah], ucap: _ucap),
      JenisLevel.percakapan => _Percakapan(
        ucapan: l.ucapan.sublist(0, _langkah + 1),
        tokoh: keadaan.kurikulum.tokoh,
      ),
      JenisLevel.cerita => _HalamanCerita(
        halaman: l.halaman[_langkah],
        ucap: _ucap,
      ),
    };
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 80),
          child: LinearProgressIndicator(
            value: (_langkah + 1) / _jumlahLangkah,
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        Expanded(
          child: Row(
            children: [
              const SizedBox(width: 16),
              TombolBulat(
                ikon: Icons.arrow_back_rounded,
                warna: Warna.biru,
                label: 'Sebelumnya',
                onTap: _langkah == 0 ? null : _mundur,
              ),
              Expanded(
                child: GestureDetector(
                  onTap: _suarakan,
                  child: Muat(
                    child: l.jenis == JenisLevel.percakapan
                        // Percakapan bertambah satu balon per langkah; balon
                        // baru dianimasikan sendiri.
                        ? isi
                        : AnimatedSwitcher(
                            duration: const Duration(milliseconds: 450),
                            switchInCurve: Curves.easeOutBack,
                            switchOutCurve: Curves.easeIn,
                            transitionBuilder: (child, anim) => FadeTransition(
                              opacity: anim,
                              child: ScaleTransition(
                                scale: Tween(
                                  begin: 0.85,
                                  end: 1.0,
                                ).animate(anim),
                                child: child,
                              ),
                            ),
                            child: KeyedSubtree(
                              key: ValueKey(_langkah),
                              child: isi,
                            ),
                          ),
                  ),
                ),
              ),
              TombolBulat(
                key: const Key('lanjut'),
                ikon: Icons.arrow_forward_rounded,
                ukuran: 80,
                label: 'Lanjut',
                onTap: _lanjut,
              ),
              const SizedBox(width: 16),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TombolBulat(
            ikon: Icons.volume_up_rounded,
            warna: Warna.oranye,
            ukuran: 52,
            label: 'Dengar lagi',
            onTap: _suarakan,
          ),
        ),
      ],
    );
  }
}

class _KartuKata extends StatelessWidget {
  const _KartuKata({required this.kata, required this.ucap});
  final Kata kata;
  final int ucap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Kartu(
      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Goyang(
            pemicu: ucap,
            child: Melayang(child: Gambar(kata.gambar, ukuran: 140)),
          ),
          Text(kata.inggris, style: t.displaySmall!.copyWith(fontSize: 48)),
          Text(kata.arti, style: t.titleLarge!.copyWith(color: Warna.abu)),
        ],
      ),
    );
  }
}

class _Percakapan extends StatelessWidget {
  const _Percakapan({required this.ucapan, required this.tokoh});
  final List<Ucapan> ucapan;
  final Map<String, String> tokoh;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final pembicara = ucapan.map((u) => u.tokoh).toSet().toList();
    // Tampilkan 3 ucapan terakhir agar muat di layar mendatar.
    final tampil = ucapan.length > 3
        ? ucapan.sublist(ucapan.length - 3)
        : ucapan;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, u) in tampil.indexed)
          Align(
            alignment: pembicara.indexOf(u.tokoh).isEven
                ? Alignment.centerLeft
                : Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 24),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: i == tampil.length - 1 ? 1 : 0.55,
                child: Muncul(
                  key: ValueKey(ucapan.length - tampil.length + i),
                  dari: 0.6,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Melayang(
                        tinggi: 3,
                        tunda: Duration(milliseconds: 700 * i),
                        child: Gambar(tokoh[u.tokoh] ?? '🙂', ukuran: 56),
                      ),
                      const SizedBox(width: 8),
                      Kartu(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              u.tokoh,
                              style: t.bodyMedium!.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(u.inggris, style: t.headlineSmall),
                            Text(
                              u.arti,
                              style: t.bodyMedium!.copyWith(color: Warna.abu),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _HalamanCerita extends StatelessWidget {
  const _HalamanCerita({required this.halaman, required this.ucap});
  final HalamanCerita halaman;
  final int ucap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Kartu(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Goyang(pemicu: ucap, child: Gambar(halaman.gambar, ukuran: 140)),
          const SizedBox(width: 24),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(halaman.inggris, style: t.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  halaman.arti,
                  style: t.bodyLarge!.copyWith(color: Warna.abu),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
