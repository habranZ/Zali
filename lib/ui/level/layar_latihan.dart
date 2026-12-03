import 'package:material_ui/material_ui.dart';

import '../../domain/latihan.dart';
import '../../domain/materi.dart';
import '../../keadaan.dart';
import '../gerak.dart';
import '../tema.dart';

/// Menjalankan daftar Latihan. Jawaban salah boleh dicoba lagi sampai benar;
/// yang dihitung untuk Bintang hanya jawaban benar pada percobaan pertama.
class LayarLatihan extends StatefulWidget {
  const LayarLatihan({
    super.key,
    required this.level,
    required this.latihan,
    required this.onSelesai,
  });

  final Level level;
  final List<Latihan> latihan;
  final void Function(int benarPertama) onSelesai;

  @override
  State<LayarLatihan> createState() => _LayarLatihanState();
}

class _LayarLatihanState extends State<LayarLatihan> {
  int _indeks = 0;
  int _benarPertama = 0;
  bool _pernahSalah = false;
  bool _terkunci = false;

  Latihan get _sekarang => widget.latihan[_indeks];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _suarakanPerintah());
  }

  Future<void> _suarakanPerintah() async {
    final suara = PenyediaKeadaan.baca(context).suara;
    final l = _sekarang;
    await suara.indonesia(l.perintah);
    if (!mounted || l != _sekarang) return;
    if (l.jenis == JenisLatihan.dengarPilihGambar ||
        l.jenis == JenisLatihan.susunHuruf) {
      await suara.inggris(l.kata!.inggris, aset: l.kata!.audio);
    }
  }

  Future<void> _jawab(bool benar) async {
    if (_terkunci) return;
    final suara = PenyediaKeadaan.baca(context).suara;
    if (!benar) {
      _pernahSalah = true;
      await suara.salah();
      return;
    }
    setState(() => _terkunci = true);
    if (!_pernahSalah) _benarPertama++;
    await suara.benar();
    final k = _sekarang.kata;
    if (k != null) await suara.inggris(k.inggris, aset: k.audio);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    if (_indeks + 1 >= widget.latihan.length) {
      widget.onSelesai(_benarPertama);
      return;
    }
    setState(() {
      _indeks++;
      _pernahSalah = false;
      _terkunci = false;
    });
    _suarakanPerintah();
  }

  @override
  Widget build(BuildContext context) {
    final l = _sekarang;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 80),
          child: LinearProgressIndicator(
            value: _indeks / widget.latihan.length,
            minHeight: 10,
            color: Warna.oranye,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        Expanded(
          child: l.berupaSusunan
              ? _SoalSusun(
                  key: ValueKey(_indeks),
                  latihan: l,
                  onPerintah: _suarakanPerintah,
                  onJawab: _jawab,
                )
              : _SoalPilihan(
                  key: ValueKey(_indeks),
                  latihan: l,
                  tampilkanTeks: widget.level.tahap > 1,
                  onPerintah: _suarakanPerintah,
                  onJawab: _jawab,
                ),
        ),
      ],
    );
  }
}

/// Bagian atas soal: perintah dan tombol dengar.
class _Perintah extends StatelessWidget {
  const _Perintah({required this.latihan, required this.onPerintah, this.isi});
  final Latihan latihan;
  final VoidCallback onPerintah;
  final Widget? isi;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TombolBulat(
              key: const Key('dengar-perintah'),
              ikon: Icons.volume_up_rounded,
              warna: Warna.oranye,
              ukuran: 56,
              label: 'Dengar perintah',
              onTap: onPerintah,
            ),
            const SizedBox(width: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Text(latihan.perintah, style: t.titleLarge),
            ),
          ],
        ),
        if (isi != null) ...[const SizedBox(height: 8), isi!],
      ],
    );
  }
}

class _SoalPilihan extends StatefulWidget {
  const _SoalPilihan({
    super.key,
    required this.latihan,
    required this.tampilkanTeks,
    required this.onPerintah,
    required this.onJawab,
  });

  final Latihan latihan;
  final bool tampilkanTeks;
  final VoidCallback onPerintah;
  final void Function(bool benar) onJawab;

  @override
  State<_SoalPilihan> createState() => _SoalPilihanState();
}

class _SoalPilihanState extends State<_SoalPilihan> {
  final _salah = <int>{};
  int? _benar;

  /// Banyaknya ketukan salah per pilihan, untuk memicu goyangan.
  final _ketukSalah = <int, int>{};

  void _pilih(int i) {
    if (_benar != null) return;
    final benar = i == widget.latihan.jawaban;
    setState(() {
      if (benar) {
        _benar = i;
      } else {
        _salah.add(i);
        _ketukSalah[i] = (_ketukSalah[i] ?? 0) + 1;
      }
    });
    widget.onJawab(benar);
  }

  Widget? _isiSoal(TextTheme t) {
    final l = widget.latihan;
    switch (l.jenis) {
      case JenisLatihan.bacaPilihGambar:
        return Text(
          l.kata!.inggris,
          style: t.displaySmall!.copyWith(fontSize: 44),
        );
      case JenisLatihan.lengkapiKalimat:
        return Text(l.kalimatRumpang!, style: t.headlineSmall);
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.latihan;
    final t = Theme.of(context).textTheme;
    return Muat(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Perintah(
            latihan: l,
            onPerintah: widget.onPerintah,
            isi: _isiSoal(t),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, p) in l.pilihan.indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Muncul(
                    tunda: Duration(milliseconds: 120 * i),
                    child: Goyang(
                      pemicu: _benar == i ? 'benar' : _ketukSalah[i],
                      mendatar: _benar != i,
                      child: SizedBox(
                        width: 170,
                        child: Kartu(
                          key: Key('pilihan-$i'),
                          warnaTepi: _benar == i
                              ? Warna.hijauKiko
                              : _salah.contains(i)
                              ? Warna.merah
                              : null,
                          onTap: () => _pilih(i),
                          child: Opacity(
                            opacity: _salah.contains(i) ? 0.4 : 1,
                            child: Column(
                              children: [
                                Gambar(p.gambar, ukuran: 88),
                                if (p.teks != null && widget.tampilkanTeks)
                                  Text(
                                    p.teks!,
                                    style: t.titleLarge,
                                    textAlign: TextAlign.center,
                                  ),
                              ],
                            ),
                          ),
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

/// Susun huruf atau kata: sentuh potongan untuk memindahkannya ke jawaban.
class _SoalSusun extends StatefulWidget {
  const _SoalSusun({
    super.key,
    required this.latihan,
    required this.onPerintah,
    required this.onJawab,
  });

  final Latihan latihan;
  final VoidCallback onPerintah;
  final void Function(bool benar) onJawab;

  @override
  State<_SoalSusun> createState() => _SoalSusunState();
}

class _SoalSusunState extends State<_SoalSusun> {
  /// Indeks potongan yang sudah dipindah ke jawaban, berurutan.
  final _dipilih = <int>[];
  bool? _hasil;
  int _salahKe = 0;

  void _ambil(int i) {
    if (_hasil == true) return;
    setState(() {
      _hasil = null;
      _dipilih.add(i);
    });
    if (_dipilih.length == widget.latihan.target.length) _periksa();
  }

  void _kembalikan(int posisi) {
    if (_hasil == true) return;
    setState(() {
      _hasil = null;
      _dipilih.removeAt(posisi);
    });
  }

  Future<void> _periksa() async {
    final l = widget.latihan;
    final jawaban = [for (final i in _dipilih) l.potongan[i]];
    var benar = true;
    for (var i = 0; i < jawaban.length; i++) {
      if (jawaban[i] != l.target[i]) benar = false;
    }
    setState(() {
      _hasil = benar;
      if (!benar) _salahKe++;
    });
    widget.onJawab(benar);
    if (!benar) {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (mounted) setState(() => _dipilih.clear());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.latihan;
    final t = Theme.of(context).textTheme;
    final huruf = l.jenis == JenisLatihan.susunHuruf;
    final warnaJawaban = switch (_hasil) {
      true => Warna.hijauKiko,
      false => Warna.merah,
      null => Warna.biru,
    };

    Widget keping(String s, {Color warna = Colors.white, Color? teks}) =>
        Container(
          constraints: BoxConstraints(minWidth: huruf ? 56 : 72),
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: warna,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [BoxShadow(blurRadius: 3, color: Colors.black26)],
          ),
          child: Text(
            s,
            style: t.headlineSmall!.copyWith(color: teks ?? Warna.teks),
          ),
        );

    return Muat(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Perintah(
              latihan: l,
              onPerintah: widget.onPerintah,
              isi: Melayang(
                child: Gambar(l.kata!.gambar, ukuran: huruf ? 80 : 56),
              ),
            ),
            const SizedBox(height: 20),
            // Baris jawaban.
            Goyang(
              pemicu: _hasil == true ? 'benar' : _salahKe,
              mendatar: _hasil != true,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (var p = 0; p < l.target.length; p++)
                    p < _dipilih.length
                        ? GestureDetector(
                            key: ValueKey('jawaban-$p-${_dipilih[p]}'),
                            onTap: () => _kembalikan(p),
                            child: Muncul(
                              dari: 0.6,
                              durasi: const Duration(milliseconds: 400),
                              child: keping(
                                l.potongan[_dipilih[p]],
                                warna: warnaJawaban,
                                teks: Colors.white,
                              ),
                            ),
                          )
                        : Container(
                            width: huruf ? 56 : 72,
                            height: 56,
                            decoration: BoxDecoration(
                              border: Border.all(color: Warna.abu, width: 2),
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Potongan yang tersedia.
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final (i, s) in l.potongan.indexed)
                  _dipilih.contains(i)
                      ? Opacity(opacity: 0.2, child: keping(s))
                      : Muncul(
                          tunda: Duration(milliseconds: 60 * i),
                          child: Membal(
                            child: GestureDetector(
                              key: Key('potongan-$i'),
                              onTap: () => _ambil(i),
                              child: keping(s),
                            ),
                          ),
                        ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
