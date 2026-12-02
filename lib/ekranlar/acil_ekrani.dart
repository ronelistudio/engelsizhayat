import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../data/kategoriler.dart';
import '../data/sehirler.dart';
import '../data/turkce.dart';
import '../models/mekan.dart';
import '../servisler/acil_servisi.dart';
import '../servisler/konum_servisi.dart';
import '../servisler/sehir_servisi.dart';
import 'iletisim_kartlari_ekrani.dart';
import 'mekan_liste_ekrani.dart';
import 'ortak.dart';
import 'sehir_secici.dart';

const _kirmizi = Color(0xFFB71C1C);

/// Acil durumda tek dokunuşla arama, konum gönderme ve sağlık bilgisi.
class AcilEkrani extends StatefulWidget {
  const AcilEkrani({super.key});

  @override
  State<AcilEkrani> createState() => _AcilEkraniState();
}

class _AcilEkraniState extends State<AcilEkrani> {
  LatLng? _konum;
  bool _bekliyor = false;

  /// Konumu bir kez alır; alınamazsa nedenini gösterip null döner.
  Future<LatLng?> _konumuAl() async {
    if (_bekliyor) return null;
    setState(() => _bekliyor = true);
    try {
      final k = await konumAl();
      if (mounted) setState(() => _konum = k);
      return k;
    } on KonumHatasi catch (h) {
      if (mounted) bildir(context, h.mesaj);
      return null;
    } finally {
      if (mounted) setState(() => _bekliyor = false);
    }
  }

  Future<void> _konumGonder(BuildContext dugme, {String? numara}) async {
    final k = await _konumuAl();
    if (k == null || !dugme.mounted) return;
    final metin = konumMesaji(k.latitude, k.longitude);
    await (numara == null
        ? paylas(dugme, metin)
        : baglantiAc(dugme, smsUri(numara, metin)));
  }

  void _duzenle() => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => const AcilBilgiFormu()));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F7),
      appBar: AppBar(
        title: const Text('Acil Yardım'),
        backgroundColor: _kirmizi,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ValueListenableBuilder<AcilBilgi>(
            valueListenable: AcilServisi.bilgi,
            builder: (context, b, _) => ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 160),
              children: [
                FilledButton.icon(
                  onPressed: () => baglantiAc(context, telefonUri('112')),
                  style: FilledButton.styleFrom(
                    backgroundColor: _kirmizi,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(84),
                  ),
                  icon: const Icon(Icons.call, size: 34),
                  label: const Text('112\'yi ara',
                      style:
                          TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Ambulans, polis, jandarma ve itfaiye için tek numara.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                if (b.yakinTelefon.isNotEmpty) ...[
                  _buyuk(
                    Icons.person,
                    b.yakinAd.isEmpty ? 'Yakınımı ara' : 'Ara: ${b.yakinAd}',
                    (c) => baglantiAc(c, telefonUri(b.yakinTelefon)),
                  ),
                  const SizedBox(height: 8),
                  _buyuk(
                    Icons.sms,
                    _bekliyor
                        ? 'Konum alınıyor...'
                        : 'Yakınıma konumumu mesajla gönder',
                    (c) => _konumGonder(c, numara: b.yakinTelefon),
                  ),
                  const SizedBox(height: 8),
                ],
                _buyuk(
                  Icons.share_location,
                  _bekliyor ? 'Konum alınıyor...' : 'Konumumu paylaş',
                  _konumGonder,
                ),
                const SizedBox(height: 8),
                _buyuk(
                  Icons.record_voice_over,
                  'Konuşamıyorum, kart göster',
                  (c) => Navigator.of(c).push(MaterialPageRoute(
                      builder: (_) => const IletisimKartlariEkrani())),
                ),
                _baslik('Acil bilgi kartım'),
                _bilgiKarti(b),
                _baslik('Yakındaki hastaneler'),
                _hastaneler(),
                _baslik('Destek hatları'),
                _hatlar(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buyuk(IconData ikon, String yazi,
          Future<void> Function(BuildContext) bas) =>
      Builder(
        builder: (c) => OutlinedButton.icon(
          onPressed: () => bas(c),
          style: OutlinedButton.styleFrom(
            foregroundColor: _kirmizi,
            backgroundColor: Colors.white,
            side: const BorderSide(color: _kirmizi, width: 1.5),
            minimumSize: const Size.fromHeight(58),
          ),
          icon: Icon(ikon),
          label: Text(yazi,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      );

  Widget _baslik(String s) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 8),
        child: Semantics(
          header: true,
          child: Text(s,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      );

  Widget _kart(Widget cocuk) => Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: cocuk,
      );

  Widget _bilgiKarti(AcilBilgi b) {
    if (b.bos) {
      return _kart(ListTile(
        leading: const Icon(Icons.badge_outlined, color: _kirmizi),
        title: const Text('Bilgilerinizi ekleyin'),
        subtitle: const Text('Kan grubu, hastalık, ilaç ve aranacak kişi. '
            'Yalnızca bu cihazda saklanır.'),
        trailing: const Icon(Icons.chevron_right),
        onTap: _duzenle,
      ));
    }
    return _kart(Column(
      children: [
        for (final (baslik, deger) in b.satirlar)
          ListTile(
            dense: true,
            title: Text(baslik),
            subtitle: Text(deger,
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            SesDugmesi(
              b.satirlar.map((s) => '${s.$1}: ${s.$2}.').join(' '),
              renk: _kirmizi,
            ),
            TextButton.icon(
              onPressed: _duzenle,
              style: TextButton.styleFrom(foregroundColor: _kirmizi),
              icon: const Icon(Icons.edit),
              label: const Text('Düzenle'),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ],
    ));
  }

  Widget _hastaneler() {
    final konum = _konum;
    if (konum == null) {
      return _kart(ListTile(
        leading: const Icon(Icons.local_hospital, color: _kirmizi),
        title: Text(
            _bekliyor ? 'Konum alınıyor...' : 'En yakın hastaneleri göster'),
        subtitle: const Text('Konumunuz kaydedilmez.'),
        onTap: _konumuAl,
      ));
    }
    return ValueListenableBuilder<String>(
      valueListenable: SehirServisi.secili,
      builder: (context, il, _) => FutureBuilder<Map<String, List<Mekan>>>(
        future: SehirServisi.veri(il),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return _kart(ListTile(
              leading: const Icon(Icons.cloud_off),
              title: Text('${sehirAdi(il)} bilgileri indirilemedi'),
              subtitle: const Text('Yeniden denemek için dokunun.'),
              onTap: () => setState(() {}),
            ));
          }
          final yakin = enYakinHastaneler(snap.data!, konum);
          return _kart(Column(
            children: [
              if (yakin.isEmpty || yakin.first.metre > 60000)
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title:
                      Text('Konumunuz ${sehirAdi(il)} ilinden uzak görünüyor'),
                  subtitle: const Text('Bulunduğunuz ili seçmek için dokunun.'),
                  onTap: () => sehirSec(context),
                )
              else
                for (final h in yakin) _hastane(context, h.mekan, h.metre, il),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Text(
                  'Uzaklıklar kuş uçuşudur. Her hastanenin acil servisi '
                  'olmayabilir; hayati durumda 112\'yi arayın.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ));
        },
      ),
    );
  }

  Widget _hastane(BuildContext context, Mekan m, double metre, String il) =>
      ListTile(
        leading: const Icon(Icons.local_hospital, color: _kirmizi),
        title: Text(m.ad),
        subtitle: Text([
          uzaklikMetni(metre),
          if (m.ozellikler.contains('Acil servis')) 'Acil servisi var',
          ?m.ilce,
        ].join(' · ')),
        trailing: m.telefon == null
            ? const Icon(Icons.chevron_right)
            : IconButton(
                tooltip: 'Ara: ${m.ad}',
                icon: const Icon(Icons.call, color: _kirmizi),
                onPressed: () => baglantiAc(context, telefonUri(m.telefon!)),
              ),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => MekanDetayEkrani(
                mekan: m, kategori: kategori('saglik'), il: il))),
      );

  Widget _hat(IconData ikon, String ad, String aciklama, String adres) =>
      ListTile(
        leading: Icon(ikon, color: _kirmizi),
        title: Text(ad),
        subtitle: Text(aciklama),
        onTap: () => baglantiAc(context, Uri.parse(adres)),
      );

  Widget _hatlar() => _kart(Column(
        children: [
          _hat(
              Icons.support_agent,
              'Alo 183 Sosyal Destek',
              'Engelli, aile, kadın ve çocuk hizmetleri. 7 gün 24 saat, ücretsiz.',
              'tel:183'),
          _hat(
              Icons.chat,
              'Alo 183 WhatsApp',
              '0501 183 0 183 · Yazarak, 7 gün 24 saat',
              'https://wa.me/905011830183'),
          _hat(
              Icons.sign_language,
              'Alo 183 işaret diliyle görüntülü görüşme',
              '0549 381 0 183 · Hafta içi 08.00–24.00, cumartesi 08.00–17.00. '
                  'Telefonunuzdan görüntülü arayın.',
              'tel:05493810183'),
          _hat(
              Icons.hearing_disabled,
              'İşitme engelliler için 112',
              'Sağlık Bakanlığının ücretsiz ESİM uygulamasıyla 112\'ye '
                  'görüntülü veya yazılı ulaşılabilir. Acil durum olmadan önce '
                  'kurmanızı öneririz. Ayrıntı için dokunun.',
              'https://aile.gov.tr/sss/engelli-ve-yasli-hizmetleri-'
                  'genel-mudurlugu/saglik-hizmetleri/q-0006/'),
          _hat(
              Icons.volunteer_activism,
              'Alo 144 Sosyal Yardım',
              'Engelli aylığı ve sosyal yardım başvuruları',
              'tel:144'),
        ],
      ));
}

// Açık verilerde "Hastane" olarak işaretlenmiş poliklinik, laboratuvar ve dal
// merkezleri acil durumda yanlış yere yönlendirmesin diye ada da bakılır.
final _hastaneAdi = RegExp(r'hastane|hospital|tip fakultesi|medical ?park|'
    r'egitim ve arastirma|acil servis|acil giris');
final _acileUymaz = RegExp(r'laborat|goruntuleme|\bgoz\b|dunyagoz|\beye\b|\bdis\b|'
    r'\bagiz|\bdent|estetik|plastik|\bsac\b|psikiyatri|\bruh |fizik|rehabilitasyon|'
    r'veteriner|hayvan|onkoloji|diyaliz|tup bebek|\bkbb\b|termal|kaplica|'
    r'poli ?k|bagimlilik|amatem|aile sag|ocagi|toplum sag|istasyon');

bool acileUygun(Mekan m) {
  final ad = aramaMetni(m.ad);
  return m.tur == 'Hastane' &&
      _hastaneAdi.hasMatch(ad) &&
      !_acileUymaz.hasMatch(ad);
}

/// En yakın [adet] hastane, yakından uzağa.
List<({Mekan mekan, double metre})> enYakinHastaneler(
    Map<String, List<Mekan>> veri, LatLng konum,
    {int adet = 5}) {
  final l = [
    for (final m in veri['saglik'] ?? const <Mekan>[])
      if (acileUygun(m))
        (mekan: m, metre: uzaklikMetre(konum, m.lat, m.lon)),
  ]..sort((a, b) => a.metre.compareTo(b.metre));
  return l.take(adet).toList();
}

/// Acil bilgi kartını doldurma sayfası.
class AcilBilgiFormu extends StatefulWidget {
  const AcilBilgiFormu({super.key});

  @override
  State<AcilBilgiFormu> createState() => _AcilBilgiFormuState();
}

class _AcilBilgiFormuState extends State<AcilBilgiFormu> {
  static const _gruplar = [
    'A Rh+', 'A Rh-', 'B Rh+', 'B Rh-', 'AB Rh+', 'AB Rh-', '0 Rh+', '0 Rh-',
  ];

  final _ad = TextEditingController(text: AcilServisi.bilgi.value.yakinAd);
  final _tel =
      TextEditingController(text: AcilServisi.bilgi.value.yakinTelefon);
  final _saglik = TextEditingController(text: AcilServisi.bilgi.value.saglik);
  final _ilac = TextEditingController(text: AcilServisi.bilgi.value.ilac);
  String _kan = AcilServisi.bilgi.value.kanGrubu;

  @override
  void dispose() {
    for (final c in [_ad, _tel, _saglik, _ilac]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _kaydet() async {
    await AcilServisi.kaydet(AcilBilgi(
      yakinAd: _ad.text.trim(),
      yakinTelefon: _tel.text.trim(),
      kanGrubu: _kan,
      saglik: _saglik.text.trim(),
      ilac: _ilac.text.trim(),
    ));
    if (!mounted) return;
    bildir(context, 'Acil bilgileriniz kaydedildi.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF4F8F7),
        appBar: AppBar(
          title: const Text('Acil bilgi kartım'),
          backgroundColor: _kirmizi,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 160),
              children: [
                const Text(
                  'Bu bilgiler yalnızca bu cihazda saklanır, hiçbir yere '
                  'gönderilmez. Doldurmak istemediğiniz alanı boş bırakın.',
                ),
                const SizedBox(height: 16),
                _alan(_ad, 'Aranacak yakınınızın adı', Icons.person_outline),
                _alan(_tel, 'Yakınınızın telefonu', Icons.phone_outlined,
                    tur: TextInputType.phone),
                const Text('Kan grubu',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final g in _gruplar)
                      ChoiceChip(
                        label: Text(g),
                        selected: _kan == g,
                        onSelected: (s) => setState(() => _kan = s ? g : ''),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                _alan(_saglik, 'Hastalık ve engel durumu',
                    Icons.medical_information_outlined,
                    satir: 3),
                _alan(_ilac, 'İlaçlar ve alerjiler', Icons.medication_outlined,
                    satir: 3),
                FilledButton.icon(
                  onPressed: _kaydet,
                  style: FilledButton.styleFrom(
                    backgroundColor: _kirmizi,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(52),
                  ),
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Kaydet'),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _alan(TextEditingController c, String etiket, IconData ikon,
          {int satir = 1, TextInputType? tur}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextField(
          controller: c,
          minLines: 1,
          maxLines: satir,
          keyboardType: tur,
          decoration: InputDecoration(
            labelText: etiket,
            prefixIcon: Icon(ikon),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      );
}
