import 'package:material_ui/material_ui.dart';

import '../keadaan.dart';
import 'gerbang_orang_tua.dart';
import 'gerak.dart';
import 'tema.dart';

/// Layar pertama kali: Kiko menyapa, lalu Orang Tua memilih Tahap awal.
class LayarSambutan extends StatefulWidget {
  const LayarSambutan({super.key});

  @override
  State<LayarSambutan> createState() => _LayarSambutanState();
}

class _LayarSambutanState extends State<LayarSambutan> {
  bool _pilihTahap = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      PenyediaKeadaan.baca(context).suara.indonesia(
        'Halo! Aku Kiko. Ayo belajar bahasa Inggris bersama! '
        'Panggil Ayah atau Ibu dulu, ya.',
      );
    });
  }

  Future<void> _panggilOrangTua() async {
    if (await bukaGerbangOrangTua(context)) {
      setState(() => _pilihTahap = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Muat(
          child: _pilihTahap ? const _PilihTahap() : _sapaan(context),
        ),
      ),
    );
  }

  Widget _sapaan(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Muncul(child: Kiko(ukuran: 160)),
        const SizedBox(width: 32),
        SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('SpeakUp Kids', style: t.displaySmall),
              const SizedBox(height: 8),
              Text(
                'Halo! Aku Kiko.\nAyo belajar bahasa Inggris bersama!',
                style: t.titleLarge,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('panggil-orang-tua'),
                onPressed: _panggilOrangTua,
                icon: const Icon(Icons.family_restroom_rounded),
                label: const Text('Panggil Orang Tua'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PilihTahap extends StatelessWidget {
  const _PilihTahap();

  @override
  Widget build(BuildContext context) {
    final keadaan = PenyediaKeadaan.of(context);
    final t = Theme.of(context).textTheme;
    const warna = [Warna.kuning, Warna.biru, Warna.ungu];
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Berapa usia anak Anda?', style: t.headlineSmall),
          const SizedBox(height: 4),
          Text(
            'Anak akan mulai dari Tahap yang sesuai.\nTahap sebelumnya tetap '
            'bisa dibuka untuk mengulang.',
            style: t.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, tahap) in keadaan.kurikulum.tahap.indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Muncul(
                    tunda: Duration(milliseconds: 150 * i),
                    child: SizedBox(
                      width: 180,
                      child: Kartu(
                        key: Key('pilih-tahap-${tahap.nomor}'),
                        warnaTepi: warna[i % warna.length],
                        onTap: () => keadaan.pilihTahapAwal(tahap.nomor),
                        child: Column(
                          children: [
                            Gambar(tahap.levels.first.ikon, ukuran: 56),
                            const SizedBox(height: 8),
                            Text(tahap.usia, style: t.titleLarge),
                            Text(tahap.nama, style: t.bodyMedium),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
