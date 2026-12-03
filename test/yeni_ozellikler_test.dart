import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engelsiz_yasam/data/haklar.dart';
import 'package:engelsiz_yasam/data/kategoriler.dart';
import 'package:engelsiz_yasam/ekranlar/acil_ekrani.dart';
import 'package:engelsiz_yasam/ekranlar/arama_ekrani.dart';
import 'package:engelsiz_yasam/ekranlar/favoriler_ekrani.dart';
import 'package:engelsiz_yasam/ekranlar/haklar_ekrani.dart';
import 'package:engelsiz_yasam/ekranlar/iletisim_kartlari_ekrani.dart';
import 'package:engelsiz_yasam/ekranlar/mekan_liste_ekrani.dart';
import 'package:engelsiz_yasam/ekranlar/menu_ekrani.dart';
import 'package:engelsiz_yasam/ekranlar/arac_karti_ekrani.dart';
import 'package:engelsiz_yasam/ekranlar/giris_ekrani.dart';
import 'package:engelsiz_yasam/ekranlar/hizmetlerimiz_ekrani.dart';
import 'package:engelsiz_yasam/ekranlar/otopark_ekrani.dart';
import 'package:engelsiz_yasam/ekranlar/profil_ekrani.dart';
import 'package:engelsiz_yasam/ekranlar/rezervasyonlarim_ekrani.dart';
import 'package:engelsiz_yasam/ekranlar/yardim_ekrani.dart';
import 'package:engelsiz_yasam/erisilebilirlik/erisilebilirlik.dart';
import 'package:engelsiz_yasam/tema.dart';
import 'package:engelsiz_yasam/models/mekan.dart';
import 'package:engelsiz_yasam/servisler/acil_servisi.dart';
import 'package:engelsiz_yasam/servisler/arama.dart';
import 'package:engelsiz_yasam/servisler/kart_servisi.dart';
import 'package:engelsiz_yasam/servisler/not_servisi.dart';
import 'package:engelsiz_yasam/servisler/sehir_servisi.dart';

Mekan _m(String id, String ad, String tur,
        {Erisim e = Erisim.bilinmiyor, double lat = 41, String? ilce}) =>
    Mekan(
        id: id, ad: ad, tur: tur, adres: '', ilce: ilce, erisim: e,
        lat: lat, lon: 29);

final _veri = {
  'saglik': [
    _m('1', 'Deniz Eczanesi', 'Eczane', ilce: 'Kadıköy'),
    _m('2', 'Uzak Hastanesi', 'Hastane', lat: 42),
    _m('3', 'Yakın Hastanesi', 'Hastane', lat: 41.01),
  ],
  'yeme': [
    _m('4', 'Kadıköy Kafe', 'Kafe'),
    _m('5', 'Kadıköy Sofrası', 'Restoran', e: Erisim.uygun),
  ],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Tek arama bütün hizmetlerde, kelime kelime arar', () {
    List<String> ara(String q) =>
        [for (final s in tumundeAra(_veri, q)) s.mekan.id];
    // Adı eşleşenler önce, erişilebilir olan en üstte, ilçesi eşleşen sonda
    expect(ara('KADIKÖY'), ['5', '4', '1']);
    expect(ara('kadikoy eczane'), ['1']);
    expect(ara('yok böyle yer'), isEmpty);
    expect(ara('  '), isEmpty);
  });

  test('En yakın hastaneler uzaklığa göre gelir, eczane karışmaz', () {
    final l = enYakinHastaneler(_veri, const LatLng(41, 29));
    expect([for (final h in l) h.mekan.id], ['3', '2']);
    expect(l.first.metre, closeTo(1112, 10));
  });

  test('Acil listesine göz, diş ve laboratuvar girmez', () {
    for (final ad in [
      'Kaşkaloğlu Göz Hastanesi', 'Özel İzmir Ege Laboratuarı',
      'Ağız ve Diş Sağlığı Hastanesi', 'Girne Aile Sağlığı Merkezi',
      'Vatan Semt Polikliniği', 'Beyhekim Fizik Tedavi Hastanesi',
    ]) {
      expect(acileUygun(_m('x', ad, 'Hastane')), isFalse, reason: ad);
    }
    for (final ad in [
      'Memorial Göztepe Hastanesi', 'Gözde Hastanesi', 'Medical Park',
      'Çiğli Eğitim ve Araştırma Hastanesi', 'İZMİR ŞEHİR HASTANESİ',
    ]) {
      expect(acileUygun(_m('x', ad, 'Hastane')), isTrue, reason: ad);
    }
  });

  test('Acil bilgiler ve kartlar saklanır', () async {
    await AcilServisi.kaydet(const AcilBilgi(
        yakinAd: 'Ayşe', yakinTelefon: '0555 000 00 00', kanGrubu: '0 Rh+'));
    AcilServisi.bilgi.value = const AcilBilgi();
    await AcilServisi.yukle();
    expect(AcilServisi.bilgi.value.satirlar, [
      ('Kan grubu', '0 Rh+'),
      ('Aranacak yakınım', 'Ayşe 0555 000 00 00'),
    ]);

    await KartServisi.ekle('Su alabilir miyim?');
    await KartServisi.ekle('Su alabilir miyim?');
    await KartServisi.yukle();
    expect(KartServisi.liste.value, ['Su alabilir miyim?']);
  });

  test('Konum mesajı doğru numaraya, bozulmadan yazılır', () {
    final metin = konumMesaji(41.5, 29);
    final u = smsUri('0555 000 00 00', metin);
    expect(u.toString(), startsWith('sms:05550000000?body='));
    expect(u.queryParameters['body'], metin);
    expect(metin, contains('query=41.500000,29.000000'));
  });

  test('Yer notu saklanır, güncellenir ve silinir', () async {
    final yer = (il: '34', kategori: 'yeme', mekan: _veri['yeme']!.first);
    await NotServisi.kaydet((yer: yer, erisim: Erisim.kismen, metin: 'Rampa dik'));
    await NotServisi.kaydet((yer: yer, erisim: Erisim.uygun, metin: 'Yenilendi'));
    await NotServisi.yukle();
    expect(NotServisi.liste.value.length, 1);
    expect(NotServisi.bul('4')!.metin, 'Yenilendi');
    expect(NotServisi.bul('4')!.erisim, Erisim.uygun);
    await NotServisi.sil('4');
    await NotServisi.yukle();
    expect(NotServisi.liste.value, isEmpty);
  });

  test('Haklar rehberinde her kaydın grubu ve resmî kaynağı var', () {
    for (final h in haklar) {
      expect(hakGruplari, contains(h.grup), reason: h.baslik);
      expect(h.kosullar, isNotEmpty, reason: h.baslik);
      final u = Uri.parse(h.kaynak);
      expect(u.scheme, 'https');
      expect(u.host, endsWith('aile.gov.tr'), reason: h.baslik);
    }
    for (final g in hakGruplari) {
      expect(haklar.any((h) => h.grup == g), isTrue, reason: g);
    }
  });

  test('Erişilebilirlik ayarları uygulama kapanınca kaybolmaz', () async {
    final a = ErisilebilirlikAyarlari()
      ..fontBuyut()
      ..yuksekKontrastDegistir();
    await Future<void>.delayed(Duration.zero);
    final b = ErisilebilirlikAyarlari();
    await b.yukle();
    expect(b.fontOlcegi, a.fontOlcegi);
    expect(b.yuksekKontrast, isTrue);
    expect(b.griTon, isFalse);
  });

  test('Yüksek kontrastta yazılar zemininden net ayrılır (en az 7:1)', () {
    Color cevir(Color c) {
      final g = [c.r, c.g, c.b], m = yuksekKontrastMatrisi;
      double k(int s) => (m[s * 5] * g[0] +
              m[s * 5 + 1] * g[1] +
              m[s * 5 + 2] * g[2] +
              m[s * 5 + 4] / 255)
          .clamp(0.0, 1.0);
      return Color.from(alpha: 1, red: k(0), green: k(1), blue: k(2));
    }

    double oran(Color a, Color b) {
      final x = cevir(a).computeLuminance(), y = cevir(b).computeLuminance();
      return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
    }

    final renkler = [
      const Color(0xFF1A2A27), const Color(0xFF00695C), const Color(0xFFB71C1C),
      const Color(0xFF4527A0), Colors.grey.shade800,
      for (final k in kategoriler) k.renk,
      for (final e in Erisim.values) erisimBilgisi(e).renk,
    ];
    for (final zemin in [Colors.white, const Color(0xFFF4F8F7)]) {
      for (final r in renkler) {
        expect(oran(r, zemin), greaterThan(7), reason: '$r / $zemin');
      }
    }
  });

  testWidgets('Engelli yeri olan otopark listenin başında, arama süzer', (tester) async {
    SehirServisi.istemci = MockClient((_) async => http.Response(
        '{"otopark":[{"i":"b","a":"Bir","t":"Otopark","e":"y","la":41,"lo":29},'
        '{"i":"c","a":"Iki","t":"Engelli Otoparkı","la":41,"lo":29}]}',
        200,
        headers: {'content-type': 'application/json; charset=utf-8'}));
    await SehirServisi.sec('80');
    await tester.runAsync(() => SehirServisi.veri('80'));
    addTearDown(() => SehirServisi.secili.value = '34');
    await tester.pumpWidget(MaterialApp(
        home: MekanListeEkrani(kategori: kategori('otopark'))));
    await tester.pump(const Duration(seconds: 1));
    // Yüklenmiş verinin sayfaya ulaşması gerçek zaman ister
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(tester.getTopLeft(find.text('Iki')).dy,
        lessThan(tester.getTopLeft(find.text('Bir')).dy));

    // Arama kutusuna dokunup yazmak listeyi süzer
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(tester.testTextInput.hasAnyClients, isTrue);
    tester.testTextInput.enterText('bir');
    await tester.pump();
    expect(find.text('Bir'), findsOneWidget);
    expect(find.text('Iki'), findsNothing);
  });

  // Dar telefonda ve en büyük yazıda sayfalar taşmamalı.
  for (final olcek in [1.0, 2.0]) {
    final sayfalar = <String, Widget Function()>{
      'Ana menü': () => const MenuEkrani(ad: 'Ayşe', email: 'a@b.c'),
      'Acil': () => const AcilEkrani(),
      'Acil form': () => const AcilBilgiFormu(),
      'Haklar': () => const HaklarEkrani(),
      'Hak detayı': () => HakDetayEkrani(haklar.first),
      'Kartlar': () => const IletisimKartlariEkrani(),
      'Büyük kart': () => const BuyukKart('İşitme engelliyim. Lütfen yazalım.'),
      'Favoriler': () => const FavorilerEkrani(),
      'Arama': () => const AramaEkrani(),
      'Yer listesi': () => MekanListeEkrani(kategori: kategori('saglik')),
      'Giriş': () => const GirisEkrani(),
      'Yardım': () => const YardimEkrani(),
      'Profil': () =>
          ProfilEkrani(ad: 'Ayşe', email: 'a@b.c', onGuncelle: (_) {}),
      'Hizmetlerimiz': () => const HizmetlerimizEkrani(),
      'Otopark listesi': () => MekanListeEkrani(kategori: kategori('otopark')),
      'Rezervasyon denemesi': () => const OtoparkEkrani(),
      'Rezervasyonlarım': () => const RezervasyonlarimEkrani(),
      'Araç kartı': () => const AracKartiEkrani(),
      'Yer': () => MekanDetayEkrani(
          mekan: _veri['saglik']!.first,
          kategori: kategori('saglik'),
          il: '34'),
    };
    for (final s in sayfalar.entries) {
      testWidgets('${s.key} taşmaz (yazı x$olcek)', (tester) async {
        tester.view.physicalSize = const Size(360, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        SehirServisi.istemci =
            MockClient((_) async => http.Response(
            '{"saglik":[{"i":"a","a":"Deneme Hastanesi","t":"Hastane",'
            '"r":"Uzun Bir Cadde No 15","e":"l","la":41,"lo":29}],'
            '"otopark":[{"i":"b","a":"Açık Otopark","t":"Açık Otopark",'
            '"e":"y","la":41,"lo":29},{"i":"c","a":"Katlı Otopark",'
            '"t":"Engelli Otoparkı","o":["4 engelli park yeri","Ücretli"],'
            '"la":41,"lo":29}]}',
            200,
            headers: {'content-type': 'application/json; charset=utf-8'}));
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            const MethodChannel('flutter_tts'), (_) async => 1);
        // Liste sayfaları yükleniyor ekranında kalmasın
        await tester.runAsync(() => SehirServisi.veri('34'));
        await tester.pumpWidget(MaterialApp(
          builder: (c, child) => MediaQuery(
            data: MediaQuery.of(c)
                .copyWith(textScaler: TextScaler.linear(olcek)),
            child: child!,
          ),
          home: s.value(),
        ));
        await tester.pump(const Duration(seconds: 1));
        // Yüklenmiş verinin sayfaya ulaşması gerçek zaman ister
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump();
        expect(tester.takeException(), isNull);
        if (s.key.endsWith('listesi')) {
          expect(find.byType(MekanKarti), findsWidgets);
        }
        // Sayfanın sonuna kadar kaydırarak bütün parçaları çizdir
        final kayan = find.byType(Scrollable);
        if (kayan.evaluate().isNotEmpty) {
          for (var i = 0; i < 12; i++) {
            await tester.drag(kayan.first, const Offset(0, -500),
                warnIfMissed: false);
            await tester.pump(const Duration(milliseconds: 100));
            expect(tester.takeException(), isNull);
          }
        }
      });
    }
  }
}
