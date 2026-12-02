import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engelsiz_yasam/data/turkce.dart';
import 'package:engelsiz_yasam/models/mekan.dart';
import 'package:engelsiz_yasam/servisler/favori_servisi.dart';
import 'package:engelsiz_yasam/servisler/konum_servisi.dart';
import 'package:engelsiz_yasam/servisler/sehir_servisi.dart';

const _json = {
  'i': 'n1',
  'a': 'Çiğli Hastanesi',
  't': 'Hastane',
  'r': 'Atatürk Cd.',
  'c': 'Çiğli',
  'p': '+90 232 000 00 00',
  'e': 'l',
  'tw': 'y',
  'la': 38.5,
  'lo': 27.1,
  'o': ['Rampa'],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Arama Türkçe harf ve büyük/küçük farkını yok sayar', () {
    for (final s in ['İZMİR', 'izmir', 'IZMIR', 'İzmir']) {
      expect(aramaMetni(s), 'izmir');
    }
    expect(aramaMetni('Şanlıurfa'), 'sanliurfa');
    expect(Mekan.fromJson(_json).arama, contains('cigli hastanesi'));
  });

  test('Mekan JSON dönüşümü bilgi kaybetmez', () {
    expect(Mekan.fromJson(_json).toJson(), _json);
  });

  test('Favori eklenir, saklanır ve çıkarılır', () async {
    await FavoriServisi.yukle();
    final f = (il: '35', kategori: 'saglik', mekan: Mekan.fromJson(_json));
    expect(await FavoriServisi.degistir(f), isTrue);
    await FavoriServisi.yukle(); // Uygulama yeniden açılmış gibi
    expect(FavoriServisi.liste.value.single.mekan.ad, 'Çiğli Hastanesi');
    expect(FavoriServisi.liste.value.single.il, '35');
    expect(await FavoriServisi.degistir(f), isFalse);
    expect(FavoriServisi.varMi('n1'), isFalse);
  });

  test('İl verisi iner; hata olursa sonraki deneme çalışır', () async {
    var cevrimdisi = true;
    var istek = 0;
    SehirServisi.istemci = MockClient((r) async {
      istek++;
      expect(r.url.path, endsWith('/veri/35.json'));
      if (cevrimdisi) throw http.ClientException('bağlantı yok');
      return http.Response.bytes(
          utf8.encode(jsonEncode({'saglik': [_json]})), 200);
    });
    await expectLater(SehirServisi.veri('35'), throwsA(anything));
    cevrimdisi = false;
    final veri = await SehirServisi.veri('35');
    expect(veri['saglik']!.single.erisim, Erisim.kismen);
    await SehirServisi.veri('35');
    expect(istek, 2); // Üçüncü çağrı bellekten gelir
  });

  test('Uzaklık okunur biçimde yazılır', () {
    expect(uzaklikMetni(853), '850 m');
    expect(uzaklikMetni(999), '1,0 km');
    expect(uzaklikMetni(2340), '2,3 km');
    expect(uzaklikMetni(41200), '41 km');
  });
}
