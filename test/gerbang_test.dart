import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:speakup_kids/domain/gerbang.dart';

void main() {
  test('angkaKeKata mengeja bilangan dalam bahasa Indonesia', () {
    expect(angkaKeKata(7), 'tujuh');
    expect(angkaKeKata(10), 'sepuluh');
    expect(angkaKeKata(11), 'sebelas');
    expect(angkaKeKata(12), 'dua belas');
    expect(angkaKeKata(40), 'empat puluh');
    expect(angkaKeKata(84), 'delapan puluh empat');
    expect(angkaKeKata(100), 'seratus');
    expect(angkaKeKata(171), 'seratus tujuh puluh satu');
  });

  test('soal ditulis dengan huruf dan jawabannya hasil perkalian', () {
    const s = SoalGerbang(12, 7);
    expect(s.teks, 'Berapa dua belas kali tujuh?');
    expect(s.cek('84'), isTrue);
    expect(s.cek(' 84 '), isTrue);
    expect(s.cek('19'), isFalse);
    expect(s.cek(''), isFalse);
  });

  test('soal acak selalu dua digit kali satu digit', () {
    final r = Random(1);
    for (var i = 0; i < 200; i++) {
      final s = SoalGerbang.acak(r);
      expect(s.a, inInclusiveRange(11, 19));
      expect(s.b, inInclusiveRange(3, 9));
      expect(s.teks, isNot(contains(RegExp(r'\d'))));
    }
  });
}
