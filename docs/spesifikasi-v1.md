# Spesifikasi SpeakUp Kids v1

Label triase: `ready-for-agent`

Istilah mengikuti [`CONTEXT.md`](../CONTEXT.md). Keputusan arsitektur mengikuti [ADR 0001](adr/0001-offline-first-tanpa-server.md).

## Masalah

Orang Tua di Indonesia ingin Anak usia 3–12 tahun belajar bahasa Inggris dari HP, tetapi aplikasi yang ada bermasalah:

- banyak yang berbahasa Inggris penuh, sehingga Anak kecil tidak paham instruksinya;
- banyak yang penuh iklan, meminta akun, atau mengirim data Anak ke server;
- banyak yang membutuhkan internet terus-menerus, padahal kuota terbatas;
- banyak yang berlangganan, sehingga Orang Tua harus terus membayar;
- materinya tidak berjenjang sesuai usia, jadi Anak 4 tahun dan Anak 11 tahun mendapat isi yang sama.

Bagi Anak, belajar harus terasa seperti bermain: singkat, berwarna, bersuara, dan memberi hadiah. Bagi Orang Tua, aplikasi harus aman, jelas progresnya, dan Anak tidak bisa membeli sesuatu tanpa sengaja.

## Solusi

SpeakUp Kids adalah aplikasi Android offline untuk anak Indonesia belajar bahasa Inggris:

- Antarmuka dan instruksinya berbahasa Indonesia. Materinya berbahasa Inggris dan mengacu pada jenjang Cambridge Young Learners.
- Anak menempuh satu Jalur Belajar linear yang dibagi menjadi tiga Tahap sesuai usia. Setiap Level berlangsung 3–7 menit dan berisi satu jenis materi: Kata, Percakapan, atau Cerita.
- Setiap Level diakhiri Latihan. Anak mendapat 1–3 Bintang, dan setiap 10 Bintang membuka satu Stiker.
- Kiko si beo menemani Anak sepanjang jalan, bersama Dodo, Rara, dan Komo.
- Lima Level pertama di setiap Tahap gratis. Satu kali Pembelian lewat Google Play membuka semua Materi Premium selamanya.
- Pembelian dan pengaturan ada di Ruang Orang Tua, di balik Gerbang Orang Tua.
- Tidak ada akun, server, iklan, maupun analitik. Progres hanya disimpan di HP.

## Cerita Pengguna

### Pertama kali membuka aplikasi

1. Sebagai Anak, saya ingin disambut Kiko saat pertama kali membuka aplikasi, supaya saya merasa punya teman belajar.
2. Sebagai Anak, saya ingin diminta memanggil Orang Tua saat pertama kali membuka aplikasi, supaya Orang Tua yang memilih jenjang saya.
3. Sebagai Orang Tua, saya ingin menjawab soal Gerbang Orang Tua sebelum memilih Tahap, supaya Anak tidak bisa memilih sendiri.
4. Sebagai Orang Tua, saya ingin melihat tiga Tahap beserta rentang usianya, supaya saya bisa memilih yang sesuai untuk Anak.
5. Sebagai Orang Tua, saya ingin Anak 7 tahun langsung mulai di Tahap 2, supaya ia tidak bosan mengulang materi balita.
6. Sebagai Orang Tua, saya ingin aplikasi langsung bisa dipakai tanpa daftar akun, supaya data keluarga kami tidak tersebar.

### Jalur Belajar

7. Sebagai Anak, saya ingin melihat Jalur Belajar sebagai peta Level yang bisa digeser, supaya saya tahu sudah sampai mana.
8. Sebagai Anak, saya ingin Level berikutnya terlihat lebih besar dan peta otomatis bergeser ke sana, supaya saya tahu harus menekan yang mana.
9. Sebagai Anak, saya ingin Level yang belum terbuka menampilkan gembok, supaya saya paham harus menyelesaikan Level sebelumnya dulu.
10. Sebagai Anak, saya ingin setiap Level yang sudah selesai menampilkan Bintangnya, supaya saya bisa bangga dan ingin mengulang untuk dapat tiga Bintang.
11. Sebagai Anak, saya ingin bisa mengulang Level yang sudah selesai, supaya saya bisa memperbaiki Bintang saya.
12. Sebagai Anak di Tahap 2, saya ingin Level Tahap 1 tetap terbuka, supaya saya bisa mengulang materi yang lebih mudah.
13. Sebagai Anak, saya ingin setiap Level punya ikon yang menggambarkan isinya, supaya saya bisa mengenalinya tanpa membaca.
14. Sebagai Anak, saya ingin Level Premium yang belum dibeli menampilkan tanda khusus dan pesan ramah ketika ditekan, supaya saya tahu harus meminta Orang Tua.

### Level Kata

15. Sebagai Anak, saya ingin melihat setiap Kata dengan gambar besar, tulisan Inggris, dan artinya, supaya saya mengerti maknanya.
16. Sebagai Anak, saya ingin Kata diucapkan otomatis dan bisa diputar ulang, supaya saya tahu cara mengucapkannya.
17. Sebagai Anak di Tahap 3, saya ingin setiap Kata disertai kalimat contoh, supaya saya tahu cara memakainya.
18. Sebagai Anak, saya ingin bisa maju dan mundur di antara kartu Kata, supaya saya bisa belajar dengan kecepatan sendiri.

### Level Percakapan dan Cerita

19. Sebagai Anak, saya ingin Percakapan tampil sebagai balon ucapan antartokoh, supaya terasa seperti menonton tokoh mengobrol.
20. Sebagai Anak, saya ingin setiap kalimat Percakapan diucapkan beserta artinya, supaya saya paham isi obrolan.
21. Sebagai Anak, saya ingin Cerita tampil per halaman dengan gambar, teks, dan narasi, supaya terasa seperti membaca buku bergambar.
22. Sebagai Anak, saya ingin menjawab pertanyaan tentang isi Percakapan atau Cerita, supaya saya tahu apakah saya sudah paham.

### Latihan

23. Sebagai Anak Tahap 1 yang belum bisa membaca, saya ingin Latihan berupa mendengar Kata lalu memilih gambar, supaya saya bisa ikut tanpa membaca.
24. Sebagai Anak Tahap 2, saya ingin Latihan mendengar, membaca, dan menyusun huruf, supaya saya mulai belajar mengeja.
25. Sebagai Anak Tahap 3, saya ingin Latihan membaca, melengkapi kalimat, dan menyusun kalimat, supaya saya belajar memakai Kata dalam kalimat.
26. Sebagai Anak, saya ingin instruksi Latihan dibacakan dalam bahasa Indonesia, supaya saya tahu apa yang harus dilakukan.
27. Sebagai Anak, saya ingin selalu ada tiga pilihan jawaban yang urutannya berubah, supaya saya tidak sekadar menghafal posisi.
28. Sebagai Anak, saya ingin bisa mencoba lagi setelah salah sampai benar, supaya saya tidak merasa gagal.
29. Sebagai Anak, saya ingin mendengar suara berbeda untuk jawaban benar dan salah, supaya saya langsung tahu hasilnya.

### Latihan Bicara

30. Sebagai Anak, saya ingin menirukan Kata dengan suara saya di akhir Level Kata, supaya saya berlatih mengucapkannya.
31. Sebagai Anak, saya ingin mendengar rekaman saya di samping suara contoh, supaya saya bisa membandingkannya sendiri.
32. Sebagai Anak, saya ingin Latihan Bicara tidak dinilai dan boleh dilewati, supaya saya tidak takut salah ucap.
33. Sebagai Orang Tua, saya ingin Latihan Bicara mati secara bawaan dan hanya bisa saya nyalakan di Ruang Orang Tua, supaya mikrofon tidak dipakai tanpa izin saya.
34. Sebagai Orang Tua, saya ingin izin mikrofon baru diminta saat saya menyalakan Latihan Bicara, dan fitur tetap mati bila izin ditolak, supaya saya paham kenapa izin itu dibutuhkan.
35. Sebagai Orang Tua, saya ingin rekaman suara Anak langsung dihapus dan tidak pernah dikirim ke mana pun, supaya privasi Anak terjaga.

### Hadiah

36. Sebagai Anak, saya ingin mendapat 1–3 Bintang di akhir Level sesuai banyaknya jawaban benar pada percobaan pertama, supaya saya terdorong menjawab dengan teliti.
37. Sebagai Anak, saya ingin selalu mendapat minimal satu Bintang saat menyelesaikan Level, supaya usaha saya tetap dihargai.
38. Sebagai Anak, saya ingin Bintang terbaik saya yang disimpan saat mengulang Level, supaya mengulang tidak pernah merugikan.
39. Sebagai Anak, saya ingin melihat Bintang muncul dengan animasi dan pujian, supaya menyelesaikan Level terasa menyenangkan.
40. Sebagai Anak, saya ingin Stiker baru terbuka setiap kali total Bintang bertambah 10, dan ditampilkan saat terbuka, supaya saya punya tujuan jangka panjang.
41. Sebagai Anak, saya ingin melihat koleksi Stiker saya, termasuk yang belum terbuka, supaya saya tahu masih ada yang bisa dikumpulkan.
42. Sebagai Orang Tua, saya ingin tidak ada *streak* harian atau hukuman karena absen, supaya Anak tidak merasa tertekan.

### Gerbang Orang Tua dan Ruang Orang Tua

43. Sebagai Orang Tua, saya ingin Gerbang Orang Tua berupa soal perkalian yang ditulis dengan kata, misalnya "Berapa dua belas kali tujuh?", supaya Anak kecil tidak bisa melewatinya.
44. Sebagai Orang Tua, saya ingin soal Gerbang berganti setiap kali dibuka, supaya Anak tidak bisa menghafal jawabannya.
45. Sebagai Orang Tua, saya ingin melihat laporan sederhana berisi Level selesai, Kata dipelajari, total Bintang, dan progres per Tahap, supaya saya tahu perkembangan Anak.
46. Sebagai Orang Tua, saya ingin melihat harga dan membeli semua Materi Premium dengan satu kali bayar, supaya tidak ada tagihan berulang.
47. Sebagai Orang Tua, saya ingin memulihkan Pembelian di HP baru atau setelah aplikasi diinstal ulang, supaya saya tidak membayar dua kali.
48. Sebagai Orang Tua, saya ingin semua Materi Premium langsung terbuka setelah Pembelian berhasil, supaya Anak bisa langsung lanjut.
49. Sebagai Orang Tua, saya ingin pesan yang jelas bila Pembelian dibatalkan, gagal, atau Google Play tidak tersedia, supaya saya tahu harus berbuat apa.
50. Sebagai Orang Tua, saya ingin bisa mematikan efek suara dan musik latar secara terpisah, supaya aplikasi bisa dipakai di tempat yang tenang.
51. Sebagai Orang Tua, saya ingin suara Kata dan instruksi tetap terdengar walaupun efek suara dan musik dimatikan, supaya Anak tetap bisa belajar.
52. Sebagai Orang Tua, saya ingin bisa mengganti Tahap awal Anak, supaya jenjangnya bisa disesuaikan bila ternyata terlalu mudah atau sulit.

### Aman, offline, dan siap Google Play

53. Sebagai Orang Tua, saya ingin aplikasi berjalan tanpa internet, supaya Anak bisa belajar di perjalanan tanpa menghabiskan kuota.
54. Sebagai Orang Tua, saya ingin aplikasi tanpa iklan, analitik, maupun pelacak, supaya Anak tidak terpapar iklan.
55. Sebagai Orang Tua, saya ingin progres Anak tersimpan di HP dan tetap ada setelah aplikasi ditutup, supaya Anak tidak mengulang dari awal.
56. Sebagai Orang Tua, saya ingin membaca kebijakan privasi yang jelas dalam bahasa Indonesia, supaya saya yakin aplikasi ini aman.
57. Sebagai Anak, saya ingin aplikasi tampil mendatar dan layar penuh, dengan tombol besar, supaya mudah ditekan jari kecil.
58. Sebagai Anak dengan HP berlayar kecil, saya ingin semua tampilan tetap muat tanpa terpotong, supaya saya bisa memakai HP lama.
59. Sebagai pengembang, saya ingin menambah Level cukup dengan menyunting satu file materi, supaya materi bisa bertambah tanpa mengubah kode.
60. Sebagai pengembang, saya ingin kesalahan umum di file materi tertangkap oleh test, supaya materi yang rusak tidak lolos ke rilis.
61. Sebagai pengembang, saya ingin aplikasi tetap bisa memakai text-to-speech perangkat selama file audio hasil-jadi belum ada, supaya materi bisa ditulis lebih dulu daripada audionya.
62. Sebagai pengembang, saya ingin mengganti emoji dengan gambar aset tanpa mengubah kode, supaya gambar AI bisa dipasang bertahap.

## Keputusan Implementasi

### Arsitektur

- **Offline-first tanpa server** (ADR 0001). Semua materi tertanam di aplikasi. Status Pembelian disimpan di HP dan dipulihkan dari akun Google Orang Tua.
- **Flutter, khusus Android**, mendatar dan layar penuh. Versi web hanya dipakai untuk mencoba tampilan; di web, Pembelian dan mikrofon memakai versi palsu.
- Kode dibagi tiga lapisan:
  - **Domain**: aturan murni tanpa Flutter.
  - **Data**: layanan perangkat di balik antarmuka abstrak.
  - **UI**: layar-layar aplikasi.
- Satu objek **Keadaan** (ChangeNotifier) memegang Kurikulum, Progres, Pengaturan, dan keempat layanan perangkat. Keadaan disediakan ke seluruh widget lewat InheritedNotifier.

### Modul domain

- **Materi**: Kurikulum berisi Tahap, Tahap berisi Level. Setiap Level punya jenis `kata`, `percakapan`, atau `cerita` dan memuat daftar Kata, Ucapan, halaman Cerita, dan pertanyaan. Kurikulum menyediakan Jalur Belajar sebagai daftar Level yang diratakan, pencarian Level menurut id, daftar Tokoh, dan daftar Stiker.
- **Progres**: menyimpan Tahap awal, Bintang terbaik per Level, dan status sudah beli. Aturan statusnya:
  - Level di luar Materi Gratis berstatus `premium` selama belum dibeli.
  - Level di Tahap sebelum Tahap awal berstatus `terbuka`.
  - Level pertama mulai dari Tahap awal berstatus `terbuka`.
  - Level lain terbuka setelah Level sebelumnya selesai.

  Konstanta: 5 Level gratis per Tahap, 10 Bintang per Stiker.
- **Bintang**: dihitung dari rasio jawaban benar pada percobaan pertama. Rasio ≥ 0,9 memberi 3 Bintang, rasio ≥ 0,6 memberi 2 Bintang, selain itu 1 Bintang.
- **Latihan**: dibuat otomatis untuk Level Kata, sesuai Tahap:

  | Tahap | Jenis Latihan |
  |---|---|
  | 1 | dengar-pilih-gambar |
  | 2 | dengar-pilih-gambar, baca-pilih-gambar, susun-huruf |
  | 3 | baca-pilih-gambar, lengkapi-kalimat, susun-kalimat |

  Aturan pembuatannya:
  - Jenis pertama diterapkan pada setiap Kata; jenis lain bergiliran.
  - Susun-huruf hanya untuk Kata alfabetis dengan panjang maksimal 7 huruf.
  - Setiap soal punya 3 pilihan: 1 jawaban benar dan 2 pengecoh.
  - Potongan yang diacak selalu berbeda urutannya dari aslinya.
  - Level Percakapan dan Cerita memakai pertanyaan yang ditulis manual.
- **Gerbang Orang Tua**: soal perkalian bilangan 11–19 dengan bilangan 3–9, ditulis dengan kata dalam bahasa Indonesia. Pengubah angka ke kata mencakup 0–999.

### Layanan perangkat (antarmuka abstrak + implementasi nyata + implementasi palsu)

- **Penyimpanan**: Progres dan Pengaturan (efek suara, musik, Latihan Bicara) disimpan di SharedPreferences.
- **Toko**: Google Play Billing dengan satu produk sekali beli berid `buka_semua`.
  - Operasi: mulai, ambil harga, beli, pulihkan.
  - Hasil pembelian: `berhasil`, `dibatalkan`, `gagal`, atau `tidakTersedia`.
  - Toko memberi tahu Keadaan lewat callback saat Pembelian terkonfirmasi, termasuk dari pemulihan. Pembelian selalu diselesaikan (*complete*) ke Google Play.
- **Suara**:
  - Ucapan Inggris memutar file audio bila ada; bila tidak, memakai TTS perangkat en-US dengan laju lambat.
  - Instruksi Indonesia memakai TTS id-ID.
  - Efek benar (denting naik), salah ("boing" lembut), dan horee (arpeggio dan kilau) berupa file WAV.
  - Musik latar berupa loop 19 detik (ukulele, marimba, dan bas) yang diputar berulang dengan volume rendah.
  - Efek dan musik dibuat sintetis oleh `tool/buat_audio.py`, tanpa sampel berlisensi.
  - Musik tidak boleh ditunggu saat aplikasi dibuka, dan kegagalan memutar musik atau efek tidak boleh menghentikan aplikasi.
- **Perekam**: meminta dan memeriksa izin mikrofon, merekam ke file sementara, lalu menghapusnya.

### Format materi

- Seluruh materi ada di satu file JSON berisi Tokoh, Stiker, dan Tahap beserta Level-nya.
- Field `gambar` boleh berupa emoji atau path aset. Field `audio` opsional.
- Kata di Tahap 3 wajib punya `kalimat` yang memuat Kata itu.
- Target materi 15 Level per Tahap. Saat ini baru 6 Level per Tahap.

### Alur Level

- Setiap Level menjalani fase berurutan:
  1. **Pengenalan**: kartu Kata, balon Percakapan, atau halaman Cerita.
  2. **Latihan**.
  3. **Latihan Bicara**: hanya di Level Kata, hanya bila diaktifkan, dan tidak di web.
  4. **Hasil**: Bintang dan Stiker baru.
- Hasil Level disimpan lewat Keadaan, yang mengembalikan Stiker yang baru terbuka.

### Tampilan

- Sasaran tampilan adalah HP mendatar berukuran kecil (sekitar 760×360 logical pixel). Konten yang bisa meluap dibungkus agar mengecil (*scale down*), tidak terpotong.
- **Ilustrasi**: emoji di materi dan kode digambar dengan ilustrasi 3D bergaya seragam dari Fluent Emoji (Microsoft, lisensi MIT) di `assets/gambar/emoji/`, bernama kode Unicode-nya (🍎 → `1f34e.png`). Emoji tanpa file ilustrasi tetap tampil sebagai emoji. Field `gambar` berisi beberapa emoji (adegan Cerita) tampil berjajar. Gambar 🦜 diwarnai hijau sebagai Kiko.
- **Huruf**: Baloo 2 (SIL Open Font License), dipangkas ke huruf Latin.
- **Latar**: gradasi langit dengan awan yang hanyut pelan, digambar sekali di balik semua layar.
- **Gerak**: Kiko dan gambar Kata melayang pelan; gambar bergoyang saat diucapkan; tombol dan kartu membal saat ditekan; kartu dan pilihan muncul memantul; pilihan salah bergeser ke kiri-kanan; Level berikutnya di peta berdenyut; layar Hasil memunculkan Bintang satu per satu dengan konfeti. Animasi yang berulang terus dimatikan bila HP meminta animasi dikurangi.
- Rencananya ilustrasi Fluent diganti gambar AI khusus SpeakUp Kids secara bertahap, cukup dengan menimpa file di `assets/gambar/emoji/` atau mengisi path aset di file materi.

### Rilis

- ID aplikasi `com.speakupkids.app`, minSdk 24. Rilis ditandatangani dengan kunci unggah dari file properti yang tidak di-commit; bila file itu tidak ada, build memakai kunci debug.
- Audiens target di Play Console: usia ≤5, 6–8, dan 9–12, sehingga aplikasi masuk program Families. Data safety: tidak mengumpulkan data.
- Kebijakan privasi dua bahasa disajikan lewat GitHub Pages.
- Akun developer pribadi mewajibkan *closed testing* dengan 12 penguji selama 14 hari.

## Keputusan Pengujian

- **Test yang baik** menguji perilaku yang terlihat dari luar: apa yang dilihat dan ditekan Anak atau Orang Tua, dan apa yang tersimpan di Progres. Test tidak menguji struktur widget internal maupun urutan panggilan privat. Widget yang perlu ditekan diberi Key yang stabil.
- **Seam pengujian.** Sengaja hanya ada dua tingkat:
  1. **Seam tertinggi: seluruh aplikasi.** Widget aplikasi utama dijalankan dengan Keadaan yang memakai Penyimpanan berisi data awal palsu, Toko palsu dengan hasil pembelian yang bisa diatur, Suara senyap yang mencatat riwayat, dan Perekam palsu dengan izin yang bisa diubah. Ukuran layar diatur ke HP mendatar kecil. Hampir semua alur diuji di sini.
  2. **Aturan domain murni**: Progres, perhitungan Bintang, pembuatan Latihan, dan Gerbang. Aturan ini diuji langsung karena kombinasinya banyak dan murah dites tanpa UI.

  Seam baru tidak diperlukan.
- **Yang diuji di tingkat aplikasi**:
  - Gerbang menolak jawaban salah dan menerima jawaban benar.
  - Orang Tua memilih Tahap awal.
  - Anak menyelesaikan Level dan mendapat Bintang, lalu Level berikutnya terbuka.
  - Setiap Level di Kurikulum bisa dimainkan tanpa layout meluap.
  - Level Premium terkunci, lalu terbuka setelah dibeli lewat Ruang Orang Tua.
  - Latihan Bicara tetap mati bila izin mikrofon ditolak, dan menyala bila izin diberikan.
- **Validasi materi**: test membaca file materi asli dan memeriksa hal-hal berikut:
  - id unik dan pertanyaan valid;
  - kalimat Tahap 3 memuat Kata-nya;
  - setiap Tahap punya cukup Level;
  - setiap Level Kata bisa menghasilkan Latihan.
- Test aplikasi berjalan dengan animasi dikurangi (`disableAnimations`) supaya animasi yang berulang tidak menahan `pumpAndSettle`.
- **Contoh yang sudah ada**: test alur aplikasi, test Progres, test Gerbang, test Latihan, dan test Kurikulum.
- **Di luar test otomatis**:
  - Google Play Billing sungguhan (perlu jalur *testing* di Play Console);
  - perekaman mikrofon sungguhan;
  - suara TTS perangkat.

  Ketiganya diuji manual di HP Android.

## Di Luar Cakupan

- Server, akun, login, dan sinkronisasi progres antar-perangkat.
- Banyak profil Anak dalam satu HP. Versi pertama hanya mendukung satu Anak per HP.
- Langganan, iklan, analitik, dan SDK pelacak.
- Penilaian pengucapan otomatis (*speech recognition*).
- *Streak* harian, papan peringkat, dan fitur sosial.
- Dasbor Orang Tua di web.
- iOS.
- Materi yang diunduh dari internet. Materi baru dikirim lewat rilis aplikasi.

## Catatan Tambahan

- **Sudah selesai**:
  - aplikasi lengkap dengan 18 Level;
  - 32 test, semuanya lolos;
  - APK rilis yang ditandatangani kunci debug.
- **Belum selesai**:
  - 27 Level tambahan untuk mencapai 15 Level per Tahap;
  - gambar AI khusus untuk Kata, Cerita, Kiko, dan Tokoh (sementara memakai ilustrasi Fluent Emoji);
  - audio TTS hasil-jadi untuk Kata dan instruksi berbahasa Indonesia (HP tanpa suara bahasa Indonesia tidak akan mengucapkan instruksi);
  - ikon aplikasi dan splash screen;
  - uji coba di HP Android sungguhan;
  - kunci unggah dan AAB rilis;
  - mengisi email kontak dan tanggal rilis di kebijakan privasi, lalu mengaktifkan GitHub Pages.
- Tahap awal bisa diganti di Ruang Orang Tua. Ini tambahan dari pengembang di luar hasil wawancara awal, dan Orang Tua sudah diberi tahu.
