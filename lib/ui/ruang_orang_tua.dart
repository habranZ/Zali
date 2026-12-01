import 'package:material_ui/material_ui.dart';

import '../data/toko.dart';
import '../domain/materi.dart';
import '../keadaan.dart';
import 'tema.dart';

/// Ruang Orang Tua: laporan progres Anak, Pembelian, dan pengaturan.
class LayarRuangOrangTua extends StatelessWidget {
  const LayarRuangOrangTua({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Warna.latar,
        title: const Text('Ruang Orang Tua'),
      ),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [_Laporan(), SizedBox(height: 16), _Pembelian()],
                ),
              ),
              SizedBox(width: 16),
              Expanded(child: _Pengaturan()),
            ],
          ),
        ),
      ),
    );
  }
}

class _Judul extends StatelessWidget {
  const _Judul(this.teks);
  final String teks;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(teks, style: Theme.of(context).textTheme.titleLarge),
  );
}

class _Laporan extends StatelessWidget {
  const _Laporan();

  @override
  Widget build(BuildContext context) {
    final keadaan = PenyediaKeadaan.of(context);
    final kurikulum = keadaan.kurikulum;
    final progres = keadaan.progres;
    final selesai = kurikulum.jalur.where(progres.selesai).toList();
    final jumlahKata = selesai
        .where((l) => l.jenis == JenisLevel.kata)
        .fold<int>(0, (n, l) => n + l.kata.length);
    final t = Theme.of(context).textTheme;

    Widget angka(String nilai, String label, IconData ikon, Color warna) =>
        Expanded(
          child: Column(
            children: [
              Icon(ikon, color: warna, size: 32),
              Text(nilai, style: t.headlineSmall),
              Text(label, style: t.bodyMedium, textAlign: TextAlign.center),
            ],
          ),
        );

    return Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Judul('Laporan Belajar'),
          Row(
            children: [
              angka(
                '${selesai.length}/${kurikulum.jalur.length}',
                'Level selesai',
                Icons.flag_rounded,
                Warna.hijauKiko,
              ),
              angka(
                '$jumlahKata',
                'Kata dipelajari',
                Icons.abc_rounded,
                Warna.biru,
              ),
              angka(
                '${progres.totalBintang}',
                'Bintang',
                Icons.star_rounded,
                Warna.kuning,
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final tahap in kurikulum.tahap)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  SizedBox(width: 90, child: Text(tahap.nama)),
                  Expanded(
                    child: LinearProgressIndicator(
                      value:
                          tahap.levels.where(progres.selesai).length /
                          tahap.levels.length,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Pembelian extends StatefulWidget {
  const _Pembelian();

  @override
  State<_Pembelian> createState() => _PembelianState();
}

class _PembelianState extends State<_Pembelian> {
  String? _harga;
  bool _sibuk = false;

  @override
  void initState() {
    super.initState();
    PenyediaKeadaan.baca(context).toko.harga().then((h) {
      if (mounted) setState(() => _harga = h);
    });
  }

  void _kabari(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _beli() async {
    setState(() => _sibuk = true);
    final hasil = await PenyediaKeadaan.baca(context).toko.beli();
    if (!mounted) return;
    setState(() => _sibuk = false);
    switch (hasil) {
      case HasilPembelian.berhasil:
        _kabari('Terima kasih! Semua materi sudah terbuka.');
      case HasilPembelian.dibatalkan:
        break;
      case HasilPembelian.gagal:
        _kabari('Pembelian gagal. Silakan coba lagi.');
      case HasilPembelian.tidakTersedia:
        _kabari('Google Play belum tersedia. Periksa koneksi internet.');
    }
  }

  Future<void> _pulihkan() async {
    setState(() => _sibuk = true);
    await PenyediaKeadaan.baca(context).toko.pulihkan();
    if (!mounted) return;
    setState(() => _sibuk = false);
    _kabari('Memeriksa pembelian di akun Google Anda…');
  }

  @override
  Widget build(BuildContext context) {
    final keadaan = PenyediaKeadaan.of(context);
    final t = Theme.of(context).textTheme;
    if (keadaan.progres.sudahBeli) {
      return Kartu(
        child: Row(
          children: [
            const Icon(
              Icons.verified_rounded,
              color: Warna.hijauKiko,
              size: 40,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Semua materi sudah terbuka. Terima kasih!',
                style: t.titleLarge,
              ),
            ),
          ],
        ),
      );
    }
    return Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Judul('Buka Semua Materi'),
          Text(
            'Sekali bayar, semua Level di semua Tahap terbuka selamanya. '
            'Tanpa langganan, tanpa iklan.',
            style: t.bodyMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 4,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton(
                key: const Key('tombol-beli'),
                onPressed: _sibuk ? null : _beli,
                child: Text(_harga == null ? 'Beli' : 'Beli $_harga'),
              ),
              TextButton(
                key: const Key('tombol-pulihkan'),
                onPressed: _sibuk ? null : _pulihkan,
                child: const Text('Pulihkan Pembelian'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pengaturan extends StatelessWidget {
  const _Pengaturan();

  Future<void> _ubahLatihanBicara(BuildContext context, bool nyala) async {
    final keadaan = PenyediaKeadaan.baca(context);
    if (nyala && !await keadaan.perekam.mintaIzin()) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Izin mikrofon ditolak. Izinkan mikrofon di pengaturan HP '
              'untuk memakai Latihan Bicara.',
            ),
          ),
        );
      }
      return;
    }
    await keadaan.ubahPengaturan(
      keadaan.pengaturan.salin(latihanBicara: nyala),
    );
  }

  @override
  Widget build(BuildContext context) {
    final keadaan = PenyediaKeadaan.of(context);
    final p = keadaan.pengaturan;
    final t = Theme.of(context).textTheme;
    return Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Judul('Pengaturan'),
          SwitchListTile(
            key: const Key('saklar-latihan-bicara'),
            contentPadding: EdgeInsets.zero,
            title: const Text('Latihan Bicara'),
            subtitle: const Text(
              'Anak menirukan Kata dan mendengar rekaman suaranya sendiri. '
              'Rekaman tidak disimpan dan tidak dikirim ke mana pun.',
            ),
            value: p.latihanBicara,
            onChanged: (v) => _ubahLatihanBicara(context, v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Efek suara'),
            value: p.efekSuara,
            onChanged: (v) => keadaan.ubahPengaturan(p.salin(efekSuara: v)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Musik latar'),
            value: p.musik,
            onChanged: (v) => keadaan.ubahPengaturan(p.salin(musik: v)),
          ),
          const Divider(),
          Text('Tahap awal anak', style: t.bodyLarge),
          const SizedBox(height: 8),
          SegmentedButton<int>(
            segments: [
              for (final tahap in keadaan.kurikulum.tahap)
                ButtonSegment(value: tahap.nomor, label: Text(tahap.usia)),
            ],
            selected: {keadaan.progres.tahapAwal ?? 1},
            onSelectionChanged: (s) => keadaan.pilihTahapAwal(s.first),
          ),
        ],
      ),
    );
  }
}
