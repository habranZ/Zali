import 'package:material_ui/material_ui.dart';

import '../domain/materi.dart';
import '../domain/progres.dart';
import '../keadaan.dart';
import 'gerbang_orang_tua.dart';
import 'koleksi_stiker.dart';
import 'level/main_level.dart';
import 'ruang_orang_tua.dart';
import 'gerak.dart';
import 'tema.dart';

/// Layar utama: Jalur Belajar berisi semua Level, dikelompokkan per Tahap.
class LayarPetaJalur extends StatefulWidget {
  const LayarPetaJalur({super.key});

  @override
  State<LayarPetaJalur> createState() => _LayarPetaJalurState();
}

class _LayarPetaJalurState extends State<LayarPetaJalur> {
  final _kunciBerikutnya = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _gulirKeBerikutnya());
  }

  void _gulirKeBerikutnya() {
    final ctx = _kunciBerikutnya.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.4,
        duration: const Duration(milliseconds: 400),
      );
    }
  }

  Future<void> _bukaLevel(Level level) async {
    final keadaan = PenyediaKeadaan.baca(context);
    switch (keadaan.status(level)) {
      case StatusLevel.terbuka:
        await Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => LayarLevel(level: level)));
        if (mounted) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _gulirKeBerikutnya(),
          );
        }
      case StatusLevel.belumTerbuka:
        keadaan.suara.indonesia('Selesaikan level sebelumnya dulu, ya!');
      case StatusLevel.premium:
        keadaan.suara.indonesia(
          'Level ini masih terkunci. Minta Ayah atau Ibu untuk membukanya, ya!',
        );
        await showDialog<void>(
          context: context,
          builder: (_) => const _DialogPremium(),
        );
    }
  }

  Future<void> _bukaRuangOrangTua() async {
    if (await bukaGerbangOrangTua(context) && mounted) {
      await Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const LayarRuangOrangTua()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final keadaan = PenyediaKeadaan.of(context);
    final berikutnya = keadaan.progres.levelBerikutnya(keadaan.kurikulum);
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  const Kiko(ukuran: 48),
                  const SizedBox(width: 8),
                  Text('SpeakUp Kids', style: t.headlineSmall),
                  const Spacer(),
                  _Lencana(
                    ikon: Icons.star_rounded,
                    warna: Warna.kuning,
                    teks: '${keadaan.progres.totalBintang}',
                  ),
                  const SizedBox(width: 12),
                  TombolBulat(
                    key: const Key('tombol-stiker'),
                    ikon: Icons.collections_rounded,
                    warna: Warna.oranye,
                    ukuran: 52,
                    label: 'Koleksi Stiker',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const LayarKoleksiStiker(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  TombolBulat(
                    key: const Key('tombol-orang-tua'),
                    ikon: Icons.settings_rounded,
                    warna: Warna.ungu,
                    ukuran: 52,
                    label: 'Ruang Orang Tua',
                    onTap: _bukaRuangOrangTua,
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final tahap in keadaan.kurikulum.tahap)
                      _BagianTahap(
                        tahap: tahap,
                        berikutnya: berikutnya,
                        kunciBerikutnya: _kunciBerikutnya,
                        onTap: _bukaLevel,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Lencana extends StatelessWidget {
  const _Lencana({required this.ikon, required this.warna, required this.teks});
  final IconData ikon;
  final Color warna;
  final String teks;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      children: [
        Icon(ikon, color: warna, size: 28),
        const SizedBox(width: 4),
        Text(teks, style: Theme.of(context).textTheme.titleLarge),
      ],
    ),
  );
}

class _BagianTahap extends StatelessWidget {
  const _BagianTahap({
    required this.tahap,
    required this.berikutnya,
    required this.kunciBerikutnya,
    required this.onTap,
  });

  final Tahap tahap;
  final Level? berikutnya;
  final GlobalKey kunciBerikutnya;
  final void Function(Level) onTap;

  static const _warna = {1: Warna.kuning, 2: Warna.biru, 3: Warna.ungu};

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final warna = _warna[tahap.nomor] ?? Warna.hijauKiko;
    return Padding(
      padding: const EdgeInsets.only(right: 24, top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: warna,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${tahap.nama} · ${tahap.usia}',
              style: t.titleLarge!.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, level) in tahap.levels.indexed)
                Padding(
                  // Pola naik-turun agar terlihat seperti jalan setapak.
                  padding: EdgeInsets.only(top: i.isEven ? 0 : 40, right: 8),
                  child: _SimpulLevel(
                    key: level.id == berikutnya?.id ? kunciBerikutnya : null,
                    level: level,
                    warna: warna,
                    berikutnya: level.id == berikutnya?.id,
                    onTap: () => onTap(level),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SimpulLevel extends StatelessWidget {
  const _SimpulLevel({
    super.key,
    required this.level,
    required this.warna,
    required this.berikutnya,
    required this.onTap,
  });

  final Level level;
  final Color warna;
  final bool berikutnya;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final keadaan = PenyediaKeadaan.of(context);
    final status = keadaan.status(level);
    final bintang = keadaan.progres.bintang[level.id] ?? 0;
    final terbuka = status == StatusLevel.terbuka;
    final t = Theme.of(context).textTheme;

    return SizedBox(
      width: 120,
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Semantics(
                button: true,
                label: level.judul,
                child: Membal(
                  child: GestureDetector(
                    key: Key('level-${level.id}'),
                    onTap: onTap,
                    child: Berdenyut(
                      aktif: berikutnya,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: berikutnya ? 96 : 84,
                        height: berikutnya ? 96 : 84,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: terbuka
                              ? Colors.white
                              : const Color(0xFFEDEDED),
                          border: Border.all(
                            color: terbuka ? warna : Warna.abu,
                            width: berikutnya ? 7 : 4,
                          ),
                          boxShadow: berikutnya
                              ? [
                                  BoxShadow(
                                    color: warna.withValues(alpha: 0.5),
                                    blurRadius: 16,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Opacity(
                          opacity: terbuka ? 1 : 0.45,
                          child: Gambar(level.ikon, ukuran: 46),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (status != StatusLevel.terbuka)
                Positioned(
                  right: -4,
                  top: -4,
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: status == StatusLevel.premium
                        ? Warna.oranye
                        : Warna.abu,
                    child: Icon(
                      status == StatusLevel.premium
                          ? Icons.workspace_premium_rounded
                          : Icons.lock_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            level.judul,
            style: t.bodyMedium!.copyWith(fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
          if (keadaan.progres.selesai(level)) DeretBintang(bintang),
        ],
      ),
    );
  }
}

class _DialogPremium extends StatelessWidget {
  const _DialogPremium();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      content: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Kiko(ukuran: 80),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              'Level ini masih terkunci.\n'
              'Minta Ayah atau Ibu membukanya di Ruang Orang Tua, ya!',
              style: t.titleLarge,
            ),
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Oke!'),
        ),
      ],
    );
  }
}
