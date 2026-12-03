import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'gerak.dart';

/// Warna-warna ceria SpeakUp Kids.
abstract final class Warna {
  static const hijauKiko = Color(0xFF2EB872);
  static const kuning = Color(0xFFFFC93C);
  static const oranye = Color(0xFFFF8C42);
  static const biru = Color(0xFF3FA7D6);
  static const ungu = Color(0xFF8E6CEF);
  static const merah = Color(0xFFEF476F);
  static const latar = Color(0xFFFFF8E7);
  static const teks = Color(0xFF2D3142);
  static const abu = Color(0xFFB8BCC8);
}

ThemeData temaAplikasi() {
  final skema = ColorScheme.fromSeed(
    seedColor: Warna.hijauKiko,
    primary: Warna.hijauKiko,
    secondary: Warna.oranye,
    surface: Colors.white,
  );
  return ThemeData(
    colorScheme: skema,
    // Transparan: latar bergradasi digambar sekali oleh LatarCeria.
    scaffoldBackgroundColor: Colors.transparent,
    fontFamily: 'Baloo2',
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: TransisiLembut(),
        TargetPlatform.iOS: TransisiLembut(),
        TargetPlatform.linux: TransisiLembut(),
        TargetPlatform.macOS: TransisiLembut(),
        TargetPlatform.windows: TransisiLembut(),
        TargetPlatform.fuchsia: TransisiLembut(),
      },
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    textTheme: const TextTheme(
      displaySmall: TextStyle(
        fontSize: 36,
        fontWeight: FontWeight.w800,
        color: Warna.teks,
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: Warna.teks,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: Warna.teks,
      ),
      bodyLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: Warna.teks,
      ),
      bodyMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: Warna.teks,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 56),
        padding: const EdgeInsets.symmetric(horizontal: 28),
        textStyle: const TextStyle(
          fontFamily: 'Baloo2',
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
    ),
  );
}

/// Daftar ilustrasi yang tersedia di `assets/gambar/emoji/`, diisi sekali
/// saat aplikasi dibuka. Emoji yang punya ilustrasi digambar dengan file itu;
/// selebihnya tetap emoji biasa.
abstract final class Ilustrasi {
  static const folder = 'assets/gambar/emoji/';
  static Set<String> _tersedia = const {};

  static Future<void> muat(AssetBundle bundle) async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(bundle);
      _tersedia = {
        for (final a in manifest.listAssets())
          if (a.startsWith(folder) && a.endsWith('.png')) a,
      };
    } catch (_) {
      _tersedia = const {};
    }
  }

  /// Path ilustrasi untuk satu emoji, atau `null` bila belum ada.
  /// Nama file adalah kode Unicode-nya, misalnya 🍎 → `1f34e.png`.
  static String? untuk(String emoji) {
    final kode = emoji.runes
        .where((r) => r != 0xFE0F && r != 0x200D)
        .map((r) => r.toRadixString(16))
        .join('-');
    final path = '$folder$kode.png';
    return _tersedia.contains(path) ? path : null;
  }
}

/// Menampilkan gambar materi: path aset, atau satu/beberapa emoji. Setiap
/// emoji diganti ilustrasinya bila tersedia (lihat [Ilustrasi]).
class Gambar extends StatelessWidget {
  const Gambar(this.sumber, {super.key, this.ukuran = 64});

  final String sumber;
  final double ukuran;

  Widget _satu(String s, double u) {
    final path = s.startsWith('assets/') ? s : Ilustrasi.untuk(s);
    if (path != null) {
      return Image.asset(
        path,
        width: u,
        height: u,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => _emoji(s, u),
      );
    }
    return _emoji(s, u);
  }

  static Widget _emoji(String s, double u) => Text(
    s,
    textAlign: TextAlign.center,
    style: TextStyle(fontSize: u * 0.8, height: 1.15, fontFamily: null),
  );

  @override
  Widget build(BuildContext context) {
    if (sumber.startsWith('assets/')) return _satu(sumber, ukuran);
    final bagian = sumber.characters.toList();
    if (bagian.length <= 1) return _satu(sumber, ukuran);
    // Adegan dari beberapa emoji (misalnya halaman Cerita): tampil berjajar,
    // masing-masing sedikit lebih kecil dan bergantian naik-turun.
    final u = ukuran * 0.8;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, b) in bagian.indexed)
            Melayang(
              tinggi: 3,
              miring: 0.05,
              tunda: Duration(milliseconds: 500 * i),
              child: _satu(b, u),
            ),
        ],
      ),
    );
  }
}

/// Kiko si beo, Maskot yang selalu bergerak pelan seperti bernapas.
class Kiko extends StatelessWidget {
  const Kiko({super.key, this.ukuran = 120, this.pemicu});
  final double ukuran;

  /// Kiko melompat kecil setiap kali nilai ini berubah.
  final Object? pemicu;

  @override
  Widget build(BuildContext context) => Goyang(
    pemicu: pemicu,
    child: Melayang(
      tinggi: ukuran * 0.05,
      miring: 0.06,
      child: Gambar('🦜', ukuran: ukuran),
    ),
  );
}

/// Tombol bulat besar berisi ikon, mudah disentuh anak.
class TombolBulat extends StatelessWidget {
  const TombolBulat({
    super.key,
    required this.ikon,
    required this.onTap,
    this.warna = Warna.hijauKiko,
    this.ukuran = 64,
    this.label,
  });

  final IconData ikon;
  final VoidCallback? onTap;
  final Color warna;
  final double ukuran;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final aktif = onTap != null;
    final dasar = aktif ? warna : Warna.abu;
    final hsl = HSLColor.fromColor(dasar);
    final terang = hsl.withLightness((hsl.lightness + 0.12).clamp(0, 1));
    final gelap = hsl.withLightness((hsl.lightness - 0.15).clamp(0, 1));
    return Semantics(
      button: true,
      label: label,
      child: Membal(
        aktif: aktif,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: ukuran,
            height: ukuran,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [terang.toColor(), dasar],
              ),
              boxShadow: [
                // "Alas" tombol agar terlihat timbul seperti mainan.
                BoxShadow(color: gelap.toColor(), offset: const Offset(0, 4)),
                const BoxShadow(
                  color: Colors.black26,
                  blurRadius: 6,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Icon(ikon, color: Colors.white, size: ukuran * 0.55),
          ),
        ),
      ),
    );
  }
}

/// Kartu putih membulat.
class Kartu extends StatelessWidget {
  const Kartu({
    super.key,
    required this.child,
    this.onTap,
    this.warnaTepi,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color? warnaTepi;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final bentuk = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(24),
      side: warnaTepi == null
          ? BorderSide.none
          : BorderSide(color: warnaTepi!, width: 4),
    );
    final kartu = Material(
      color: Colors.white,
      shape: bentuk,
      elevation: 3,
      shadowColor: Colors.black38,
      child: InkWell(
        customBorder: bentuk,
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
    return onTap == null ? kartu : Membal(child: kartu);
  }
}

/// Deretan Bintang 0–3.
class DeretBintang extends StatelessWidget {
  const DeretBintang(this.jumlah, {super.key, this.ukuran = 20});
  final int jumlah;
  final double ukuran;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < 3; i++)
        Icon(
          i < jumlah ? Icons.star_rounded : Icons.star_outline_rounded,
          color: i < jumlah ? Warna.kuning : Warna.abu,
          size: ukuran,
        ),
    ],
  );
}

/// Mengecilkan isi bila layar terlalu kecil (HP landscape), tanpa pernah
/// memperbesarnya.
class Muat extends StatelessWidget {
  const Muat({super.key, required this.child, this.padding = 12});
  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.all(padding),
    child: Center(
      child: FittedBox(fit: BoxFit.scaleDown, child: child),
    ),
  );
}
