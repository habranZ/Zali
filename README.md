# SpeakUp Kids

Aplikasi Android (Flutter) untuk anak Indonesia usia 3–12 tahun belajar bahasa Inggris. Offline sepenuhnya, tanpa akun, tanpa iklan. Model bisnisnya freemium: 5 Level pertama di setiap Tahap gratis, dan satu kali Pembelian lewat Google Play membuka semua materi.

- Istilah domain: [`CONTEXT.md`](CONTEXT.md)
- Keputusan arsitektur: [`docs/adr/`](docs/adr/)
- Kebijakan privasi: [`docs/kebijakan-privasi.md`](docs/kebijakan-privasi.md)

## Struktur kode

```
lib/
  domain/       aturan murni tanpa Flutter (mudah dites)
    materi.dart     Kurikulum, Tahap, Level, Kata, Percakapan, Cerita
    progres.dart    Level terbuka, Materi Gratis/Premium, Bintang, Stiker
    latihan.dart    pembuatan Latihan per Tahap
    gerbang.dart    soal Gerbang Orang Tua
  data/         layanan perangkat (bisa diganti versi palsu di test)
    penyimpanan.dart  progres & pengaturan di perangkat
    toko.dart         Google Play Billing
    suara.dart        audio, TTS, efek suara, musik
    perekam.dart      mikrofon untuk Latihan Bicara
  keadaan.dart  state aplikasi
  ui/           layar-layar
assets/
  materi/kurikulum.json   seluruh isi materi
  audio/                  efek suara & musik
```

## Menjalankan

```bash
flutter pub get
```

```bash
flutter test
```

```bash
flutter run
```

Versi web (`flutter run -d chrome`) bisa dipakai untuk mencoba tampilan. Pembelian dan mikrofon tidak aktif di web.

## Menambah materi

Semua materi ada di `assets/materi/kurikulum.json`. Setiap Level memiliki `jenis` `kata`, `percakapan`, atau `cerita`. Latihan untuk Level Kata dibuat otomatis sesuai Tahap; Level Percakapan dan Cerita memakai `pertanyaan` yang ditulis manual. Kata di Tahap 3 wajib memiliki `kalimat` yang memuat kata itu. Jalankan `flutter test` setelah mengubah materi; `test/kurikulum_test.dart` memeriksa kesalahan umum.

- **Gambar**: field `gambar` boleh berupa emoji (placeholder) atau path aset, misalnya `assets/gambar/cat.png` (daftarkan foldernya di `pubspec.yaml`).
- **Audio**: field `audio` (opsional) berisi path file audio hasil TTS. Selama belum diisi, aplikasi memakai text-to-speech perangkat.

## Rilis ke Google Play

1. **Buat kunci rilis** (sekali saja, simpan baik-baik; kalau hilang, aplikasi tidak bisa diperbarui):

   ```bash
   keytool -genkey -v -keystore ~/speakupkids-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

   Lalu buat `android/key.properties` (file ini **tidak** di-commit):

   ```
   storePassword=...
   keyPassword=...
   keyAlias=upload
   storeFile=/home/anda/speakupkids-upload.jks
   ```

2. **Build App Bundle**:

   ```bash
   flutter build appbundle --release
   ```

   Hasilnya ada di `build/app/outputs/bundle/release/app-release.aab`.

3. **Play Console**:
   - Buat aplikasi "SpeakUp Kids" dengan ID `com.speakupkids.app`.
   - **Target audiens**: pilih usia 5 tahun ke bawah, 6–8, dan 9–12. Aplikasi otomatis masuk program Families.
   - **Keamanan data**: aplikasi tidak mengumpulkan maupun membagikan data. Mikrofon hanya dipakai di perangkat.
   - **Kebijakan privasi**: aktifkan GitHub Pages (folder `/docs`) lalu isi URL halaman `kebijakan-privasi`. Ganti dulu `[EMAIL KONTAK]` dan `[TANGGAL RILIS]` di file tersebut.
   - **Produk dalam aplikasi**: buat produk sekali beli (*one-time*) dengan ID **`buka_semua`**, lalu tentukan harganya.
   - **Akun developer pribadi baru**: jalankan *closed testing* dengan minimal **12 penguji selama 14 hari** sebelum bisa mengajukan rilis produksi.

## Yang belum dikerjakan

- Materi baru 18 dari 45 Level (6 per Tahap; target 15 per Tahap).
- Gambar AI khusus untuk Kata, Cerita, Kiko dan Tokoh (sekarang memakai ilustrasi Fluent Emoji 3D).
- Audio TTS hasil-jadi untuk Kata dan instruksi berbahasa Indonesia (sekarang masih TTS perangkat; HP tanpa suara bahasa Indonesia tidak akan mengucapkan instruksi).
- Ikon aplikasi dan splash screen.
- Uji coba di HP Android sungguhan, terutama Pembelian (perlu aplikasi di jalur *testing* Play Console) dan Latihan Bicara.

## Aset pihak ketiga

- Ilustrasi `assets/gambar/emoji/`: [Fluent Emoji](https://github.com/microsoft/fluentui-emoji) © Microsoft, lisensi MIT (lihat `assets/gambar/emoji/LICENSE.txt`). Gambar 🦜 diwarnai ulang menjadi hijau untuk Kiko.
- Huruf `assets/font/`: [Baloo 2](https://fonts.google.com/specimen/Baloo+2), SIL Open Font License 1.1 (lihat `assets/font/OFL.txt`).
- Efek suara dan musik latar dibuat sendiri oleh `tool/buat_audio.py` (butuh numpy).
