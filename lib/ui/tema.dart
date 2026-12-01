import 'package:material_ui/material_ui.dart';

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
    scaffoldBackgroundColor: Warna.latar,
    fontFamily: 'Roboto',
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
      bodyLarge: TextStyle(fontSize: 18, color: Warna.teks),
      bodyMedium: TextStyle(fontSize: 16, color: Warna.teks),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 56),
        padding: const EdgeInsets.symmetric(horizontal: 28),
        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
    ),
  );
}

/// Menampilkan gambar materi: emoji (placeholder) atau aset gambar.
class Gambar extends StatelessWidget {
  const Gambar(this.sumber, {super.key, this.ukuran = 64});

  final String sumber;
  final double ukuran;

  @override
  Widget build(BuildContext context) {
    if (sumber.startsWith('assets/')) {
      return Image.asset(sumber, width: ukuran, height: ukuran);
    }
    return Text(
      sumber,
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: ukuran * 0.8, height: 1.15),
    );
  }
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
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: onTap == null ? Warna.abu : warna,
        shape: const CircleBorder(),
        elevation: 3,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: ukuran,
            height: ukuran,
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
    return Material(
      color: Colors.white,
      shape: bentuk,
      elevation: 2,
      child: InkWell(
        customBorder: bentuk,
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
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
