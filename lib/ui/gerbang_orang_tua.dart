import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../domain/gerbang.dart';
import 'tema.dart';

/// Tampilkan Gerbang Orang Tua. Mengembalikan true bila dijawab benar.
Future<bool> bukaGerbangOrangTua(BuildContext context, {Random? random}) async {
  final hasil = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => LayarGerbangOrangTua(soal: SoalGerbang.acak(random)),
    ),
  );
  return hasil ?? false;
}

class LayarGerbangOrangTua extends StatefulWidget {
  const LayarGerbangOrangTua({super.key, required this.soal});
  final SoalGerbang soal;

  @override
  State<LayarGerbangOrangTua> createState() => _LayarGerbangOrangTuaState();
}

class _LayarGerbangOrangTuaState extends State<LayarGerbangOrangTua> {
  String _masukan = '';
  bool _salah = false;

  void _tekan(String t) {
    setState(() {
      _salah = false;
      if (t == '⌫') {
        if (_masukan.isNotEmpty) {
          _masukan = _masukan.substring(0, _masukan.length - 1);
        }
      } else if (_masukan.length < 4) {
        _masukan += t;
      }
    });
  }

  void _kirim() {
    if (widget.soal.cek(_masukan)) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _salah = true;
        _masukan = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Warna.latar,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: 'Tutup',
          onPressed: () => Navigator.of(context).pop(false),
        ),
        title: const Text('Khusus Orang Tua'),
      ),
      body: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Muat(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.lock_rounded, size: 40, color: Warna.ungu),
                    const SizedBox(height: 12),
                    Text(
                      'Minta bantuan Orang Tua untuk menjawab:',
                      style: t.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: 360,
                      child: Text(
                        widget.soal.teks,
                        key: const Key('soal-gerbang'),
                        style: t.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: 200,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _salah ? Warna.merah : Warna.abu,
                          width: 2,
                        ),
                      ),
                      child: Text(
                        _masukan.isEmpty ? ' ' : _masukan,
                        textAlign: TextAlign.center,
                        style: t.displaySmall,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _salah ? 'Jawaban belum tepat, coba lagi.' : ' ',
                      style: t.bodyMedium!.copyWith(color: Warna.merah),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: _PapanAngka(onTekan: _tekan, onKirim: _kirim),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PapanAngka extends StatelessWidget {
  const _PapanAngka({required this.onTekan, required this.onKirim});
  final void Function(String) onTekan;
  final VoidCallback onKirim;

  @override
  Widget build(BuildContext context) {
    const baris = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['⌫', '0', 'OK'],
    ];
    return FittedBox(
      child: Column(
        children: [
          for (final b in baris)
            Row(
              children: [
                for (final k in b)
                  Padding(
                    padding: const EdgeInsets.all(5),
                    child: SizedBox(
                      width: 76,
                      height: 60,
                      child: FilledButton(
                        key: Key('tombol-$k'),
                        style: FilledButton.styleFrom(
                          padding: EdgeInsets.zero,
                          backgroundColor: k == 'OK'
                              ? Warna.hijauKiko
                              : Colors.white,
                          foregroundColor: k == 'OK'
                              ? Colors.white
                              : Warna.teks,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () => k == 'OK' ? onKirim() : onTekan(k),
                        child: Text(k, style: const TextStyle(fontSize: 24)),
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
