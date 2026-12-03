import 'package:material_ui/material_ui.dart';

import '../domain/progres.dart';
import '../keadaan.dart';
import 'gerak.dart';
import 'tema.dart';

class LayarKoleksiStiker extends StatelessWidget {
  const LayarKoleksiStiker({super.key});

  @override
  Widget build(BuildContext context) {
    final keadaan = PenyediaKeadaan.of(context);
    final terbuka = keadaan.progres.jumlahStikerTerbuka;
    final sisa =
        bintangPerStiker - keadaan.progres.totalBintang % bintangPerStiker;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Koleksi Stiker')),
      body: SafeArea(
        child: Column(
          children: [
            Text(
              terbuka < keadaan.kurikulum.stiker.length
                  ? 'Kumpulkan $sisa Bintang lagi untuk Stiker berikutnya!'
                  : 'Hebat! Semua Stiker sudah terkumpul!',
              style: t.titleLarge,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.count(
                crossAxisCount: 10,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: [
                  for (final (i, s) in keadaan.kurikulum.stiker.indexed)
                    Kartu(
                      padding: const EdgeInsets.all(4),
                      child: Center(
                        child: i < terbuka
                            ? Muncul(
                                tunda: Duration(milliseconds: 40 * i),
                                child: Melayang(
                                  tinggi: 3,
                                  tunda: Duration(milliseconds: 300 * i),
                                  child: Gambar(s, ukuran: 48),
                                ),
                              )
                            : const Icon(
                                Icons.help_outline_rounded,
                                color: Warna.abu,
                                size: 36,
                              ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
