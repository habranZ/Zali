/// Model materi belajar. Istilah mengikuti CONTEXT.md.
library;

enum JenisLevel { kata, percakapan, cerita }

/// Satu kosakata bahasa Inggris beserta gambar, audio, dan artinya.
class Kata {
  const Kata({
    required this.id,
    required this.inggris,
    required this.arti,
    required this.gambar,
    this.kalimat,
    this.audio,
  });

  final String id;
  final String inggris;
  final String arti;

  /// Emoji (placeholder) atau path aset gambar (`assets/...`).
  final String gambar;

  /// Contoh kalimat yang memuat [inggris]; dipakai di Tahap 3.
  final String? kalimat;

  /// Path aset audio pengucapan; bila kosong, dipakai TTS.
  final String? audio;

  factory Kata.fromJson(Map<String, dynamic> j) => Kata(
    id: j['id'] as String,
    inggris: j['inggris'] as String,
    arti: j['arti'] as String,
    gambar: j['gambar'] as String,
    kalimat: j['kalimat'] as String?,
    audio: j['audio'] as String?,
  );
}

/// Pilihan jawaban bergambar untuk pertanyaan Percakapan/Cerita.
class Pilihan {
  const Pilihan({required this.gambar, this.teks});
  final String gambar;
  final String? teks;

  factory Pilihan.fromJson(Map<String, dynamic> j) =>
      Pilihan(gambar: j['gambar'] as String, teks: j['teks'] as String?);
}

/// Pertanyaan yang ditulis manual di akhir Percakapan atau Cerita.
class Pertanyaan {
  const Pertanyaan({
    required this.perintah,
    required this.pilihan,
    required this.jawaban,
  });

  /// Perintah dalam bahasa Indonesia (disuarakan).
  final String perintah;
  final List<Pilihan> pilihan;

  /// Indeks pilihan yang benar.
  final int jawaban;

  factory Pertanyaan.fromJson(Map<String, dynamic> j) => Pertanyaan(
    perintah: j['perintah'] as String,
    pilihan: (j['pilihan'] as List)
        .map((e) => Pilihan.fromJson(e as Map<String, dynamic>))
        .toList(),
    jawaban: j['jawaban'] as int,
  );
}

/// Satu baris ucapan Tokoh dalam Percakapan.
class Ucapan {
  const Ucapan({
    required this.tokoh,
    required this.inggris,
    required this.arti,
  });
  final String tokoh;
  final String inggris;
  final String arti;

  factory Ucapan.fromJson(Map<String, dynamic> j) => Ucapan(
    tokoh: j['tokoh'] as String,
    inggris: j['inggris'] as String,
    arti: j['arti'] as String,
  );
}

/// Satu halaman Cerita.
class HalamanCerita {
  const HalamanCerita({
    required this.gambar,
    required this.inggris,
    required this.arti,
  });
  final String gambar;
  final String inggris;
  final String arti;

  factory HalamanCerita.fromJson(Map<String, dynamic> j) => HalamanCerita(
    gambar: j['gambar'] as String,
    inggris: j['inggris'] as String,
    arti: j['arti'] as String,
  );
}

/// Satu langkah dalam Jalur Belajar, berisi satu jenis materi saja.
class Level {
  const Level({
    required this.id,
    required this.tahap,
    required this.urutanDalamTahap,
    required this.judul,
    required this.jenis,
    required this.ikon,
    this.kata = const [],
    this.ucapan = const [],
    this.halaman = const [],
    this.pertanyaan = const [],
  });

  final String id;

  /// Nomor Tahap (1–3).
  final int tahap;

  /// Posisi Level di dalam Tahapnya, mulai dari 1.
  final int urutanDalamTahap;
  final String judul;
  final JenisLevel jenis;
  final String ikon;

  final List<Kata> kata;
  final List<Ucapan> ucapan;
  final List<HalamanCerita> halaman;
  final List<Pertanyaan> pertanyaan;

  factory Level.fromJson(
    Map<String, dynamic> j, {
    required int tahap,
    required int urutan,
  }) {
    List<T> daftar<T>(String key, T Function(Map<String, dynamic>) f) =>
        ((j[key] as List?) ?? const [])
            .map((e) => f(e as Map<String, dynamic>))
            .toList();
    return Level(
      id: j['id'] as String,
      tahap: tahap,
      urutanDalamTahap: urutan,
      judul: j['judul'] as String,
      jenis: JenisLevel.values.byName(j['jenis'] as String),
      ikon: j['ikon'] as String,
      kata: daftar('kata', Kata.fromJson),
      ucapan: daftar('ucapan', Ucapan.fromJson),
      halaman: daftar('halaman', HalamanCerita.fromJson),
      pertanyaan: daftar('pertanyaan', Pertanyaan.fromJson),
    );
  }
}

/// Bagian Jalur Belajar untuk satu kelompok usia.
class Tahap {
  const Tahap({
    required this.nomor,
    required this.nama,
    required this.usia,
    required this.levels,
  });
  final int nomor;
  final String nama;
  final String usia;
  final List<Level> levels;
}

/// Seluruh materi aplikasi: Jalur Belajar, Tokoh, dan daftar Stiker.
class Kurikulum {
  Kurikulum({required this.tahap, required this.tokoh, required this.stiker})
    : jalur = [for (final t in tahap) ...t.levels];

  final List<Tahap> tahap;

  /// Nama Tokoh → gambar.
  final Map<String, String> tokoh;

  /// Gambar Stiker, berurutan sesuai urutan terbukanya.
  final List<String> stiker;

  /// Jalur Belajar: semua Level dari Tahap 1 sampai terakhir, berurutan.
  final List<Level> jalur;

  Level? levelById(String id) {
    for (final l in jalur) {
      if (l.id == id) return l;
    }
    return null;
  }

  factory Kurikulum.fromJson(Map<String, dynamic> j) => Kurikulum(
    tahap: [
      for (final t in j['tahap'] as List)
        Tahap(
          nomor: t['nomor'] as int,
          nama: t['nama'] as String,
          usia: t['usia'] as String,
          levels: [
            for (final (i, l) in (t['levels'] as List).indexed)
              Level.fromJson(
                l as Map<String, dynamic>,
                tahap: t['nomor'] as int,
                urutan: i + 1,
              ),
          ],
        ),
    ],
    tokoh: (j['tokoh'] as Map).cast<String, String>(),
    stiker: (j['stiker'] as List).cast<String>(),
  );
}
