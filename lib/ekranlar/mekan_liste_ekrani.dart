import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../data/kategoriler.dart';
import '../data/sehirler.dart';
import '../data/turkce.dart';
import '../models/mekan.dart';
import '../servisler/favori_servisi.dart';
import '../servisler/konum_servisi.dart';
import '../servisler/not_servisi.dart';
import '../servisler/sehir_servisi.dart';
import 'harita_ekrani.dart';
import 'not_penceresi.dart';
import 'ortak.dart';
import 'otopark_ekrani.dart';
import 'sehir_secici.dart';

/// Bir hizmet kategorisinin, seçili şehirdeki yerlerini listeler:
/// arama, tür filtresi, "yalnızca erişilebilir" seçeneği ve detay sayfası.
class MekanListeEkrani extends StatefulWidget {
  final Kategori kategori;

  const MekanListeEkrani({super.key, required this.kategori});

  @override
  State<MekanListeEkrani> createState() => _MekanListeEkraniState();
}

class _MekanListeEkraniState extends State<MekanListeEkrani> {
  final _aramaController = TextEditingController();
  String _arama = '';
  String? _tur; // null = Tümü
  bool _yalnizErisilebilir = false;
  LatLng? _konum; // null = yakınlığa göre sıralama kapalı
  bool _konumAliniyor = false;

  Kategori get _k => widget.kategori;

  @override
  void dispose() {
    _aramaController.dispose();
    super.dispose();
  }

  Future<void> _yakinimdakiler() async {
    if (_konumAliniyor) return;
    if (_konum != null) {
      setState(() => _konum = null);
      return;
    }
    setState(() => _konumAliniyor = true);
    try {
      final k = await konumAl();
      if (mounted) setState(() => _konum = k);
    } on KonumHatasi catch (h) {
      if (mounted) bildir(context, h.mesaj);
    } finally {
      if (mounted) setState(() => _konumAliniyor = false);
    }
  }

  List<Mekan> _filtrele(List<Mekan> tumu) {
    final q = aramaMetni(_arama);
    final liste = tumu.where((m) {
      if (_tur != null && m.tur != _tur) return false;
      if (_yalnizErisilebilir && !m.erisilebilir) return false;
      return q.isEmpty || m.arama.contains(q);
    }).toList();
    final konum = _konum;
    if (konum != null) {
      final uzaklik = {
        for (final m in liste) m: uzaklikMetre(konum, m.lat, m.lon),
      };
      return liste..sort((a, b) => uzaklik[a]!.compareTo(uzaklik[b]!));
    }
    // Engelli otoparkları ve erişilebilir yerler üstte; her grupta dosyadaki
    // sıra korunur.
    return [
      ...liste.where((m) => m.engelliOtoparki),
      for (var s = 0; s < 4; s++)
        ...liste.where((m) => !m.engelliOtoparki && _sira(m.erisim) == s),
    ];
  }

  static int _sira(Erisim e) => switch (e) {
        Erisim.uygun => 0,
        Erisim.kismen => 1,
        Erisim.bilinmiyor => 2,
        Erisim.uygunDegil => 3,
      };

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: SehirServisi.secili,
      builder: (context, il, _) => Scaffold(
        backgroundColor: const Color(0xFFF4F8F7),
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_k.baslik),
              Text(sehirAdi(il),
                  style: const TextStyle(fontSize: 13, color: Colors.white70)),
            ],
          ),
          backgroundColor: _k.renk,
          foregroundColor: Colors.white,
          actions: [
            TextButton.icon(
              onPressed: () async {
                await sehirSec(context);
                setState(() => _tur = null);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              icon: const Icon(Icons.location_city),
              label: const Text('Şehir'),
            ),
          ],
        ),
        body: FutureBuilder<Map<String, List<Mekan>>>(
          future: SehirServisi.veri(il),
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text('${sehirAdi(il)} bilgileri yükleniyor...'),
                  ],
                ),
              );
            }
            if (snap.hasError) return _indirilemedi(il);
            final tumu = snap.data?[_k.kod] ?? const <Mekan>[];
            if (tumu.isEmpty) return _bos(il);
            final turler = tumu.map((m) => m.tur).toSet().toList()..sort();
            final liste = _filtrele(tumu);
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: Column(
                  children: [
                    _aramaKutusu(),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          _cip(
                            'Erişilebilir',
                            _yalnizErisilebilir,
                            () => setState(() =>
                                _yalnizErisilebilir = !_yalnizErisilebilir),
                            ikon: Icons.accessible,
                          ),
                          _cip(
                            _konumAliniyor
                                ? 'Konum alınıyor...'
                                : 'Yakınımdakiler',
                            _konum != null,
                            _yakinimdakiler,
                            ikon: Icons.near_me,
                          ),
                          _cip('Tümü', _tur == null,
                              () => setState(() => _tur = null)),
                          if (turler.length > 1)
                            for (final t in turler)
                              _cip(t, _tur == t,
                                  () => setState(() => _tur = t)),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 12, 0),
                      // Büyük yazıda düğme alt satıra geçer
                      child: SizedBox(
                        width: double.infinity,
                        child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            _konum == null
                                ? '${sayiMetni(liste.length)} yer listelendi'
                                : '${sayiMetni(liste.length)} yer, en yakından uzağa',
                            style: TextStyle(
                                color: Colors.grey.shade800, fontSize: 12.5),
                          ),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                                foregroundColor: _k.renk),
                            onPressed: liste.isEmpty
                                ? null
                                : () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => HaritaEkrani(
                                          kategori: _k,
                                          il: il,
                                          mekanlar: liste,
                                          konum: _konum,
                                        ),
                                      ),
                                    ),
                            icon: const Icon(Icons.map_outlined),
                            label: const Text('Haritada gör'),
                          ),
                        ],
                      ),
                      ),
                    ),
                    Expanded(
                      child: liste.isEmpty
                          ? _sonucYok()
                          : ListView.builder(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 8, 16, 100),
                              itemCount: liste.length + 1,
                              itemBuilder: (context, i) => i == liste.length
                                  ? Column(children: [
                                      if (_k.kod == 'otopark')
                                        _rezervasyonKarti(),
                                      const _Kaynak(),
                                    ])
                                  : MekanKarti(
                                      mekan: liste[i],
                                      kategori: _k,
                                      ekBilgi: _konum == null
                                          ? null
                                          : uzaklikMetni(uzaklikMetre(_konum!,
                                              liste[i].lat, liste[i].lon)),
                                      onTap: () => Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => MekanDetayEkrani(
                                            mekan: liste[i],
                                            kategori: _k,
                                            il: il,
                                          ),
                                        ),
                                      ),
                                    ),
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _rezervasyonKarti() => Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          leading: Icon(Icons.event_available, color: _k.renk),
          title: const Text('Rezervasyonu deneyin'),
          subtitle: const Text('Örnek otoparklarla, gerçek yer ayırmaz'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const OtoparkEkrani()),
          ),
        ),
      );

  Widget _aramaKutusu() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: TextField(
          controller: _aramaController,
          decoration: InputDecoration(
            hintText: 'Ad, adres veya ilçe ara...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _arama.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Aramayı temizle',
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _aramaController.clear();
                      setState(() => _arama = '');
                    },
                  ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: (d) => setState(() => _arama = d.trim()),
        ),
      );

  Widget _cip(String etiket, bool secili, VoidCallback onTap,
      {IconData? ikon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: FilterChip(
        avatar: ikon == null
            ? null
            : Icon(ikon, size: 17, color: secili ? Colors.white : _k.renk),
        label: Text(etiket),
        selected: secili,
        showCheckmark: false,
        selectedColor: _k.renk,
        labelStyle: TextStyle(
          color: secili ? Colors.white : _k.renk,
          fontWeight: FontWeight.w600,
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }

  Widget _sonucYok() => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search_off, size: 64, color: Colors.grey.shade800),
              const SizedBox(height: 12),
              const Text('Sonuç bulunamadı',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text('Arama veya filtreleri değiştirmeyi deneyin.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade800)),
            ],
          ),
        ),
      );

  Widget _indirilemedi(String il) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off, size: 64, color: _k.renk),
              const SizedBox(height: 12),
              Text(
                '${sehirAdi(il)} bilgileri indirilemedi',
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text('İnternet bağlantınızı kontrol edip yeniden deneyin.',
                  textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => setState(() {}),
                style: FilledButton.styleFrom(backgroundColor: _k.renk),
                icon: const Icon(Icons.refresh),
                label: const Text('Yeniden dene'),
              ),
            ],
          ),
        ),
      );

  Widget _bos(String il) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_k.ikon, size: 64, color: _k.renk),
              const SizedBox(height: 12),
              Text(
                '${sehirAdi(il)} için bu bölümde henüz kayıt yok',
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => sehirSec(context),
                style: FilledButton.styleFrom(backgroundColor: _k.renk),
                icon: const Icon(Icons.location_city),
                label: const Text('Başka şehir seç'),
              ),
            ],
          ),
        ),
      );
}

/// Erişim durumunun renk, simge ve metni.
({Color renk, IconData ikon, String metin}) erisimBilgisi(Erisim e) =>
    switch (e) {
      Erisim.uygun => (
          renk: const Color(0xFF2E7D32),
          ikon: Icons.accessible,
          metin: 'Erişilebilir'
        ),
      Erisim.kismen => (
          renk: const Color(0xFFB34700),
          ikon: Icons.accessible_forward,
          metin: 'Kısmen erişilebilir'
        ),
      Erisim.uygunDegil => (
          renk: const Color(0xFFC62828),
          ikon: Icons.not_accessible,
          metin: 'Erişilebilir değil'
        ),
      Erisim.bilinmiyor => (
          renk: const Color(0xFF616161),
          ikon: Icons.help_outline,
          metin: 'Erişim bilgisi yok'
        ),
    };

/// Listelerde bir yeri gösteren kart.
class MekanKarti extends StatelessWidget {
  final Mekan mekan;
  final Kategori kategori;

  /// Uzaklık veya şehir gibi ek bilgi.
  final String? ekBilgi;
  final VoidCallback onTap;

  const MekanKarti({
    super.key,
    required this.mekan,
    required this.kategori,
    this.ekBilgi,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final e = erisimBilgisi(mekan.erisim);
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: kategori.renk,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(kategori.ikon, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mekan.ad,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (mekan.adres.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        mekan.adres,
                        style: TextStyle(
                            fontSize: 11.5, color: Colors.grey.shade800),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (ekBilgi != null)
                          etiket(Icons.place, ekBilgi!,
                              const Color(0xFF1565C0)),
                        etiket(Icons.category_outlined, mekan.tur,
                            kategori.renk),
                        if (kategori.kod == 'otopark')
                          for (final o in mekan.ozellikler.where((o) =>
                              o.startsWith('Ücret') ||
                              o.toLowerCase().contains('engelli')))
                            etiket(Icons.check_circle_outline, o,
                                const Color(0xFF2E7D32)),
                        etiket(e.ikon, e.metin, e.renk),
                        if (mekan.engelliTuvaleti == true)
                          etiket(Icons.wc, 'Engelli tuvaleti',
                              Colors.teal.shade800),
                        if (NotServisi.bul(mekan.id) != null)
                          etiket(Icons.edit_note, 'Notunuz var',
                              const Color(0xFF4527A0)),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartlardaki küçük renkli bilgi etiketi.
Widget etiket(IconData ikon, String metin, Color renk) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: renk.withValues(alpha: 0.09),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(ikon, size: 12, color: renk),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            metin,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontSize: 10.5, fontWeight: FontWeight.w600, color: renk),
          ),
        ),
      ],
    ),
  );
}

class _Kaynak extends StatelessWidget {
  const _Kaynak();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          'Veriler: © OpenStreetMap katkıda bulunanlar (ODbL), '
          'Overture Maps Foundation, İBB ve İzmir Büyükşehir Belediyesi açık verileri. '
          'Bilgiler hatalı veya eski olabilir; gitmeden önce doğrulamanız önerilir.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade800),
        ),
      );
}

/// Seçilen yerin ayrıntıları.
class MekanDetayEkrani extends StatelessWidget {
  final Mekan mekan;
  final Kategori kategori;
  final String il; // plaka kodu

  const MekanDetayEkrani({
    super.key,
    required this.mekan,
    required this.kategori,
    required this.il,
  });

  /// Sesli okuma ve paylaşma için yerin bilgileri.
  String get _metin => [
        mekan.ad,
        mekan.tur,
        erisimBilgisi(mekan.erisim).metin,
        if (mekan.ozellikler.isNotEmpty) mekan.ozellikler.join(', '),
        if (mekan.adres.isNotEmpty) 'Adres: ${mekan.adres}',
        if (mekan.saatTr != null) 'Çalışma saatleri: ${mekan.saatTr}',
        if (mekan.telefon != null) 'Telefon: ${mekan.telefon}',
      ].join('.\n');

  @override
  Widget build(BuildContext context) {
    final renk = kategori.renk;
    final e = erisimBilgisi(mekan.erisim);
    final harita = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=${mekan.lat},${mekan.lon}');

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F7),
      appBar: AppBar(
        title: Text(mekan.tur),
        backgroundColor: renk,
        foregroundColor: Colors.white,
        actions: [
          SesDugmesi(_metin, renk: Colors.white),
          Builder(
            builder: (c) => IconButton(
              tooltip: 'Paylaş',
              icon: const Icon(Icons.share),
              onPressed: () => paylas(c, '$_metin\n$harita'),
            ),
          ),
          ValueListenableBuilder<List<Favori>>(
            valueListenable: FavoriServisi.liste,
            builder: (context, _, _) {
              final favori = FavoriServisi.varMi(mekan.id);
              return IconButton(
                tooltip: favori ? 'Favorilerden çıkar' : 'Favorilere ekle',
                icon: Icon(favori ? Icons.favorite : Icons.favorite_border),
                onPressed: () async {
                  final eklendi = await FavoriServisi.degistir(
                      (il: il, kategori: kategori.kod, mekan: mekan));
                  if (!context.mounted) return;
                  bildir(
                      context,
                      eklendi
                          ? 'Favorilerinize eklendi. Profil sekmesinden ulaşabilirsiniz.'
                          : 'Favorilerinizden çıkarıldı.');
                },
              );
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: renk.withValues(alpha: 0.12),
                    child: Icon(kategori.ikon, color: renk, size: 32),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(mekan.ad,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: e.renk.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(e.ikon, color: e.renk, size: 30),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.metin,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: e.renk)),
                          if (mekan.erisim == Erisim.bilinmiyor)
                            const Text(
                                'Bu yerin tekerlekli sandalye erişim bilgisi '
                                'henüz girilmemiş. Gitmeden önce aramanızı öneririz.'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    if (mekan.adres.isNotEmpty)
                      _satir(Icons.place_outlined, 'Adres', mekan.adres, renk),
                    if (mekan.saatTr != null)
                      _satir(Icons.schedule, 'Çalışma saatleri', mekan.saatTr!,
                          renk),
                    if (mekan.telefon != null)
                      ListTile(
                        leading: Icon(Icons.phone_outlined, color: renk),
                        title: const Text('Telefon'),
                        subtitle: Text(mekan.telefon!),
                        onTap: () => baglantiAc(context, telefonUri(mekan.telefon!)),
                        trailing: IconButton(
                          tooltip: 'Numarayı kopyala',
                          icon: const Icon(Icons.copy),
                          onPressed: () => kopyala(
                              context, mekan.telefon!, 'Numara kopyalandı.'),
                        ),
                      ),
                    if (mekan.web != null)
                      ListTile(
                        leading: Icon(Icons.language, color: renk),
                        title: const Text('Web sitesi'),
                        subtitle: Text(mekan.web!,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        onTap: () {
                          final w = mekan.web!;
                          baglantiAc(context,
                              Uri.parse(w.startsWith('http') ? w : 'https://$w'));
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              NotKarti(
                yer: (il: il, kategori: kategori.kod, mekan: mekan),
                renk: renk,
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  onPressed: () => baglantiAc(context, harita),
                  style: FilledButton.styleFrom(backgroundColor: renk),
                  icon: const Icon(Icons.map_outlined),
                  label: const Text('Haritada aç ve yol tarifi al'),
                ),
              ),
              if (mekan.ozellikler.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(
                    kategori.kod == 'otopark'
                        ? 'Otopark bilgileri'
                        : 'Erişilebilirlik bilgileri',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final o in mekan.ozellikler)
                      Chip(
                        avatar: Icon(Icons.check_circle, size: 18, color: renk),
                        label: Text(o),
                        backgroundColor: renk.withValues(alpha: 0.08),
                        side: BorderSide.none,
                      ),
                  ],
                ),
              ],
              const _Kaynak(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _satir(IconData i, String baslik, String deger, Color renk) =>
      ListTile(
        leading: Icon(i, color: renk),
        title: Text(baslik),
        subtitle: Text(deger),
      );
}
