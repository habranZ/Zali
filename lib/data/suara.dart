import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Semua suara di aplikasi: audio bahasa Inggris, instruksi bahasa Indonesia,
/// efek suara, dan musik latar.
abstract class Suara {
  /// Ucapkan teks bahasa Inggris. Bila [aset] ada, putar file audionya.
  Future<void> inggris(String teks, {String? aset});

  /// Ucapkan instruksi berbahasa Indonesia.
  Future<void> indonesia(String teks);

  Future<void> benar();
  Future<void> salah();
  Future<void> horee();

  /// Putar file rekaman (Latihan Bicara).
  Future<void> putarFile(String path);

  Future<void> aturMusik(bool nyala);
  set efekSuara(bool nyala);

  Future<void> berhenti();
}

/// Implementasi nyata. Selama audio TTS hasil-jadi belum tersedia, teks yang
/// tidak punya [aset] diucapkan dengan text-to-speech perangkat.
class SuaraPerangkat implements Suara {
  final _tts = FlutterTts();
  final _ucapan = AudioPlayer();
  final _efek = AudioPlayer();
  final _musik = AudioPlayer();
  bool _efekNyala = true;
  bool _musikNyala = false;

  Future<void> _bicara(String bahasa, String teks, double laju) async {
    await _ucapan.stop();
    await _tts.stop();
    await _tts.setLanguage(bahasa);
    await _tts.setSpeechRate(laju);
    await _tts.awaitSpeakCompletion(true);
    await _tts.speak(teks);
  }

  @override
  Future<void> inggris(String teks, {String? aset}) async {
    if (aset != null) {
      await _tts.stop();
      await _ucapan.stop();
      await _ucapan.play(AssetSource(aset.replaceFirst('assets/', '')));
      return;
    }
    await _bicara('en-US', teks, 0.4);
  }

  @override
  Future<void> indonesia(String teks) => _bicara('id-ID', teks, 0.5);

  Future<void> _putarEfek(String nama) async {
    if (!_efekNyala) return;
    try {
      await _efek.stop();
      await _efek.play(AssetSource('audio/efek/$nama.wav'), volume: 0.6);
    } catch (e) {
      debugPrint('Efek suara gagal: $e');
    }
  }

  @override
  Future<void> benar() => _putarEfek('benar');

  @override
  Future<void> salah() => _putarEfek('salah');

  @override
  Future<void> horee() => _putarEfek('horee');

  @override
  Future<void> putarFile(String path) async {
    await _ucapan.stop();
    await _ucapan.play(DeviceFileSource(path));
  }

  @override
  Future<void> aturMusik(bool nyala) async {
    if (nyala == _musikNyala) return;
    _musikNyala = nyala;
    try {
      if (nyala) {
        await _musik.setReleaseMode(ReleaseMode.loop);
        await _musik.play(AssetSource('audio/musik.wav'), volume: 0.15);
      } else {
        await _musik.stop();
      }
    } catch (e) {
      debugPrint('Musik latar tidak bisa diputar: $e');
    }
  }

  @override
  set efekSuara(bool nyala) => _efekNyala = nyala;

  @override
  Future<void> berhenti() async {
    await _tts.stop();
    await _ucapan.stop();
  }
}

/// Suara yang tidak memutar apa pun (untuk test).
class SuaraSenyap implements Suara {
  final List<String> riwayat = [];

  @override
  Future<void> inggris(String teks, {String? aset}) async =>
      riwayat.add('en:$teks');

  @override
  Future<void> indonesia(String teks) async => riwayat.add('id:$teks');

  @override
  Future<void> benar() async => riwayat.add('benar');

  @override
  Future<void> salah() async => riwayat.add('salah');

  @override
  Future<void> horee() async => riwayat.add('horee');

  @override
  Future<void> putarFile(String path) async {}

  @override
  Future<void> aturMusik(bool nyala) async {}

  @override
  set efekSuara(bool nyala) {}

  @override
  Future<void> berhenti() async {}
}
