import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Animasi kecil yang membuat tampilan terasa hidup.
///
/// Animasi yang berulang terus (melayang, berdenyut, latar bergerak) dimatikan
/// bila perangkat meminta animasi dikurangi (`MediaQuery.disableAnimations`).
/// Test juga memakai pengaturan itu supaya `pumpAndSettle` bisa selesai.
bool gerakDikurangi(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Isi yang melayang naik-turun pelan dan sedikit miring, seperti bernapas.
class Melayang extends StatefulWidget {
  const Melayang({
    super.key,
    required this.child,
    this.tinggi = 6,
    this.miring = 0.04,
    this.durasi = const Duration(milliseconds: 2200),
    this.tunda = Duration.zero,
  });

  final Widget child;

  /// Jarak naik-turun dalam logical pixel.
  final double tinggi;

  /// Sudut miring maksimal dalam radian.
  final double miring;
  final Duration durasi;

  /// Geser fase awal, supaya beberapa benda tidak bergerak serempak.
  final Duration tunda;

  @override
  State<Melayang> createState() => _MelayangState();
}

class _MelayangState extends State<Melayang>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: widget.durasi);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (gerakDikurangi(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      final fase = widget.tunda.inMilliseconds / widget.durasi.inMilliseconds;
      _c.value = fase % 1;
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (_, child) {
      final t = _c.value * 2 * math.pi;
      return Transform.translate(
        offset: Offset(0, math.sin(t) * widget.tinggi),
        child: Transform.rotate(
          angle: math.sin(t + math.pi / 3) * widget.miring,
          child: child,
        ),
      );
    },
  );
}

/// Isi yang membesar-mengecil pelan untuk menarik perhatian.
class Berdenyut extends StatefulWidget {
  const Berdenyut({
    super.key,
    required this.child,
    this.aktif = true,
    this.skala = 0.08,
  });

  final Widget child;
  final bool aktif;
  final double skala;

  @override
  State<Berdenyut> createState() => _BerdenyutState();
}

class _BerdenyutState extends State<Berdenyut>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  void _atur() {
    if (widget.aktif && !gerakDikurangi(context)) {
      if (!_c.isAnimating) _c.repeat(reverse: true);
    } else {
      _c
        ..stop()
        ..value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _atur();
  }

  @override
  void didUpdateWidget(Berdenyut oldWidget) {
    super.didUpdateWidget(oldWidget);
    _atur();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: Tween(
      begin: 1.0,
      end: 1 + widget.skala,
    ).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
    child: widget.child,
  );
}

/// Isi yang muncul dengan memantul (membesar dari kecil) saat pertama tampil.
/// Beri [key] baru untuk memutar ulang animasinya.
class Muncul extends StatelessWidget {
  const Muncul({
    super.key,
    required this.child,
    this.tunda = Duration.zero,
    this.durasi = const Duration(milliseconds: 650),
    this.dari = 0.4,
  });

  final Widget child;
  final Duration tunda;
  final Duration durasi;
  final double dari;

  @override
  Widget build(BuildContext context) {
    final total = tunda + durasi;
    final mulai = tunda.inMicroseconds / total.inMicroseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      child: child,
      builder: (_, t, child) {
        final p = t <= mulai ? 0.0 : (t - mulai) / (1 - mulai);
        final skala = dari + (1 - dari) * Curves.elasticOut.transform(p);
        return Opacity(
          opacity: Curves.easeOut.transform(p.clamp(0, 1)),
          child: Transform.scale(scale: skala, child: child),
        );
      },
    );
  }
}

/// Isi yang bergoyang sekali setiap kali [pemicu] berubah, misalnya saat
/// gambar diucapkan atau jawaban salah dipilih.
class Goyang extends StatefulWidget {
  const Goyang({
    super.key,
    required this.child,
    required this.pemicu,
    this.mendatar = false,
  });

  final Widget child;
  final Object? pemicu;

  /// `true`: bergeser ke kiri-kanan (tanda salah).
  /// `false`: memantul dan sedikit berputar (tanda senang).
  final bool mendatar;

  @override
  State<Goyang> createState() => _GoyangState();
}

class _GoyangState extends State<Goyang> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  );

  @override
  void didUpdateWidget(Goyang oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pemicu != widget.pemicu) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (_, child) {
      final t = _c.value;
      final redam = 1 - t;
      final gelombang = math.sin(t * math.pi * 6) * redam;
      if (widget.mendatar) {
        return Transform.translate(
          offset: Offset(gelombang * 10, 0),
          child: child,
        );
      }
      return Transform.scale(
        scale: 1 + math.sin(t * math.pi) * 0.12,
        child: Transform.rotate(angle: gelombang * 0.08, child: child),
      );
    },
  );
}

/// Membuat isi yang bisa ditekan mengecil sedikit lalu memantul kembali,
/// seperti tombol karet.
class Membal extends StatefulWidget {
  const Membal({super.key, required this.child, this.aktif = true});
  final Widget child;
  final bool aktif;

  @override
  State<Membal> createState() => _MembalState();
}

class _MembalState extends State<Membal> {
  bool _ditekan = false;

  void _atur(bool v) {
    if (widget.aktif && v != _ditekan) setState(() => _ditekan = v);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _atur(true),
    onPointerUp: (_) => _atur(false),
    onPointerCancel: (_) => _atur(false),
    child: AnimatedScale(
      scale: _ditekan ? 0.9 : 1,
      duration: Duration(milliseconds: _ditekan ? 80 : 350),
      curve: _ditekan ? Curves.easeOut : Curves.elasticOut,
      child: widget.child,
    ),
  );
}

/// Hujan konfeti sekali jalan, dipasang di atas layar hasil.
class Konfeti extends StatefulWidget {
  const Konfeti({super.key, this.jumlah = 70});
  final int jumlah;

  @override
  State<Konfeti> createState() => _KonfetiState();
}

class _KonfetiState extends State<Konfeti> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..forward();

  late final List<_Kepingan> _kepingan = () {
    final acak = math.Random(7);
    const warna = [
      Color(0xFFFFC93C),
      Color(0xFFFF8C42),
      Color(0xFF2EB872),
      Color(0xFF3FA7D6),
      Color(0xFF8E6CEF),
      Color(0xFFEF476F),
    ];
    return [
      for (var i = 0; i < widget.jumlah; i++)
        _Kepingan(
          x: acak.nextDouble(),
          tunda: acak.nextDouble() * 0.35,
          kecepatan: 0.8 + acak.nextDouble() * 0.6,
          ayun: 20 + acak.nextDouble() * 40,
          putar: (acak.nextDouble() - 0.5) * 16,
          ukuran: 7 + acak.nextDouble() * 7,
          warna: warna[i % warna.length],
          bulat: acak.nextBool(),
        ),
    ];
  }();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(
      size: Size.infinite,
      painter: _PelukisKonfeti(_c, _kepingan),
    ),
  );
}

class _Kepingan {
  const _Kepingan({
    required this.x,
    required this.tunda,
    required this.kecepatan,
    required this.ayun,
    required this.putar,
    required this.ukuran,
    required this.warna,
    required this.bulat,
  });
  final double x, tunda, kecepatan, ayun, putar, ukuran;
  final Color warna;
  final bool bulat;
}

class _PelukisKonfeti extends CustomPainter {
  _PelukisKonfeti(this.anim, this.kepingan) : super(repaint: anim);
  final Animation<double> anim;
  final List<_Kepingan> kepingan;

  @override
  void paint(Canvas canvas, Size size) {
    final cat = Paint();
    for (final k in kepingan) {
      final t = ((anim.value - k.tunda) / (1 - k.tunda)).clamp(0.0, 1.0);
      if (t <= 0 || t >= 1) continue;
      final y = -20 + t * k.kecepatan * (size.height + 40);
      final x = k.x * size.width + math.sin(t * 9 + k.x * 10) * k.ayun;
      cat.color = k.warna.withValues(alpha: t > 0.8 ? (1 - t) * 5 : 1);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(t * k.putar);
      if (k.bulat) {
        canvas.drawCircle(Offset.zero, k.ukuran / 2, cat);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: k.ukuran,
              height: k.ukuran * 0.5,
            ),
            const Radius.circular(2),
          ),
          cat,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PelukisKonfeti old) => false;
}

/// Latar seluruh aplikasi: gradasi langit lembut dengan awan dan gelembung
/// warna yang bergeser pelan.
class LatarCeria extends StatefulWidget {
  const LatarCeria({super.key, required this.child});
  final Widget child;

  @override
  State<LatarCeria> createState() => _LatarCeriaState();
}

class _LatarCeriaState extends State<LatarCeria>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 40),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (gerakDikurangi(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: RepaintBoundary(child: CustomPaint(painter: _PelukisLatar(_c))),
      ),
      widget.child,
    ],
  );
}

class _PelukisLatar extends CustomPainter {
  _PelukisLatar(this.anim) : super(repaint: anim);
  final Animation<double> anim;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas.drawRect(
      r,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE3F6FF), Color(0xFFFFF8E7), Color(0xFFFFF1D6)],
          stops: [0, 0.6, 1],
        ).createShader(r),
    );

    final t = anim.value * 2 * math.pi;
    // Gelembung warna besar yang samar.
    const gelembung = [
      (0.12, 0.85, 0.22, Color(0x22FFC93C)),
      (0.88, 0.80, 0.26, Color(0x1A2EB872)),
      (0.55, 1.05, 0.30, Color(0x16FF8C42)),
      (0.97, 0.05, 0.14, Color(0x0E8E6CEF)),
    ];
    for (final (i, (x, y, rad, warna)) in gelembung.indexed) {
      final geser = math.sin(t + i * 1.7) * size.width * 0.02;
      canvas.drawCircle(
        Offset(x * size.width + geser, y * size.height),
        rad * size.height * 1.6,
        Paint()..color = warna,
      );
    }

    // Awan yang hanyut pelan.
    final awan = Paint()..color = Colors.white.withValues(alpha: 0.75);
    const daftar = [(0.0, 0.10, 1.0), (0.45, 0.22, 0.7), (0.75, 0.06, 0.85)];
    for (final (x0, y, s) in daftar) {
      final lebar = size.width + 200;
      final x = ((x0 + anim.value) % 1) * lebar - 100;
      _awan(canvas, Offset(x, y * size.height), 34 * s, awan);
    }
  }

  void _awan(Canvas c, Offset o, double r, Paint p) {
    c
      ..drawCircle(o, r, p)
      ..drawCircle(o + Offset(r * 0.9, r * 0.2), r * 0.8, p)
      ..drawCircle(o + Offset(-r * 0.9, r * 0.25), r * 0.7, p)
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(o.dx - r * 1.5, o.dy, r * 3.1, r * 0.75),
          Radius.circular(r * 0.4),
        ),
        p,
      );
  }

  @override
  bool shouldRepaint(_PelukisLatar old) => false;
}

/// Transisi halaman: halaman baru muncul memudar sambil membesar sedikit,
/// halaman lama memudar keluar. Cocok untuk Scaffold transparan di atas
/// [LatarCeria].
class TransisiLembut extends PageTransitionsBuilder {
  const TransisiLembut();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final masuk = CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
    return FadeTransition(
      opacity: ReverseAnimation(secondaryAnimation),
      child: FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: ScaleTransition(
          scale: Tween(begin: 0.92, end: 1.0).animate(masuk),
          child: child,
        ),
      ),
    );
  }
}
