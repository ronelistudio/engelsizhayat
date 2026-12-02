import 'dart:async';

import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../data/kategoriler.dart';
import '../data/sehirler.dart';
import '../data/turkce.dart';
import '../models/mekan.dart';
import '../servisler/arama.dart';
import '../servisler/konum_servisi.dart';
import '../servisler/sehir_servisi.dart';
import 'mekan_liste_ekrani.dart';
import 'ortak.dart';
import 'sehir_secici.dart';

const _renk = Color(0xFF00695C);

/// Seçili şehrin bütün hizmetlerinde tek kutudan arama.
class AramaEkrani extends StatefulWidget {
  const AramaEkrani({super.key});

  @override
  State<AramaEkrani> createState() => _AramaEkraniState();
}

class _AramaEkraniState extends State<AramaEkrani> {
  static const _oneriler = [
    'Eczane', 'Hastane', 'Tuvalet', 'Metro', 'Müze', 'Belediye',
    'PTT', 'Market', 'Kafe', 'Otel',
  ];

  final _kutu = TextEditingController();
  Timer? _bekle;
  String _sorgu = '';
  String? _kategori; // null = Tümü
  bool _yalnizErisilebilir = false;
  LatLng? _konum;
  bool _konumAliniyor = false;

  @override
  void dispose() {
    _bekle?.cancel();
    _kutu.dispose();
    super.dispose();
  }

  void _ara(String s) {
    _bekle?.cancel();
    setState(() {
      _sorgu = s.trim();
      _kategori = null;
    });
  }

  void _yazildi(String s) {
    _bekle?.cancel();
    _bekle = Timer(const Duration(milliseconds: 300), () => _ara(s));
  }

  Future<void> _yakinimda() async {
    if (_konumAliniyor) return;
    if (_konum != null) return setState(() => _konum = null);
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

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String>(
        valueListenable: SehirServisi.secili,
        builder: (context, il, _) => Scaffold(
          backgroundColor: const Color(0xFFF4F8F7),
          appBar: AppBar(
            title: Text('${sehirAdi(il)} içinde ara'),
            backgroundColor: _renk,
            foregroundColor: Colors.white,
            actions: [
              TextButton.icon(
                onPressed: () => sehirSec(context),
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                icon: const Icon(Icons.location_city),
                label: const Text('Şehir'),
              ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: TextField(
                      controller: _kutu,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Yer adı, türü veya ilçe yazın...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: IconButton(
                          tooltip: 'Aramayı temizle',
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _kutu.clear();
                            _ara('');
                          },
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: _yazildi,
                      onSubmitted: _ara,
                    ),
                  ),
                  Expanded(
                    child: FutureBuilder<Map<String, List<Mekan>>>(
                      future: SehirServisi.veri(il),
                      builder: (context, snap) {
                        if (snap.connectionState != ConnectionState.done) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (snap.hasError) return _indirilemedi(il);
                        return _sorgu.length < 2
                            ? _baslangic()
                            : _sonuclar(il, snap.data!);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _baslangic() => ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          const Text('Sık arananlar',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final o in _oneriler)
                ActionChip(
                  avatar: const Icon(Icons.search, size: 18, color: _renk),
                  label: Text(o),
                  onPressed: () {
                    _kutu.text = o;
                    _ara(o);
                  },
                ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Birden çok kelime yazabilirsiniz. Örnek: "eczane" ve ilçenizin adı.',
            style: TextStyle(color: Colors.grey.shade800),
          ),
        ],
      );

  Widget _sonuclar(String il, Map<String, List<Mekan>> veri) {
    final hepsi = tumundeAra(veri, _sorgu)
        .where((s) => !_yalnizErisilebilir || s.mekan.erisilebilir)
        .toList();
    final sayilar = <String, int>{};
    for (final s in hepsi) {
      sayilar[s.kategori] = (sayilar[s.kategori] ?? 0) + 1;
    }
    final liste = _kategori == null
        ? hepsi
        : hepsi.where((s) => s.kategori == _kategori).toList();
    final konum = _konum;
    final uzaklik = <Mekan, double>{
      if (konum != null)
        for (final s in liste)
          s.mekan: uzaklikMetre(konum, s.mekan.lat, s.mekan.lon),
    };
    if (konum != null) {
      liste.sort((a, b) => uzaklik[a.mekan]!.compareTo(uzaklik[b.mekan]!));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              _cip(
                'Erişilebilir',
                _yalnizErisilebilir,
                () => setState(
                    () => _yalnizErisilebilir = !_yalnizErisilebilir),
                ikon: Icons.accessible,
              ),
              _cip(
                _konumAliniyor ? 'Konum alınıyor...' : 'Yakınımdakiler',
                konum != null,
                _yakinimda,
                ikon: Icons.near_me,
              ),
              _cip('Tümü', _kategori == null,
                  () => setState(() => _kategori = null)),
              for (final k in kategoriler)
                if (sayilar[k.kod] != null)
                  _cip('${k.baslik} (${sayiMetni(sayilar[k.kod]!)})',
                      _kategori == k.kod,
                      () => setState(() => _kategori = k.kod)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
          child: Semantics(
            liveRegion: true,
            child: Text(
              liste.isEmpty
                  ? 'Sonuç bulunamadı. Farklı bir kelime deneyin.'
                  : '${sayiMetni(liste.length)} sonuç'
                      '${konum == null ? '' : ', en yakından uzağa'}',
              style: TextStyle(color: Colors.grey.shade800, fontSize: 13),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            itemCount: liste.length,
            itemBuilder: (context, i) {
              final m = liste[i].mekan;
              final k = kategori(liste[i].kategori);
              return MekanKarti(
                mekan: m,
                kategori: k,
                ekBilgi: konum == null ? null : uzaklikMetni(uzaklik[m]!),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) =>
                        MekanDetayEkrani(mekan: m, kategori: k, il: il))),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _cip(String etiket, bool secili, VoidCallback onTap,
          {IconData? ikon}) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: FilterChip(
          avatar: ikon == null
              ? null
              : Icon(ikon, size: 17, color: secili ? Colors.white : _renk),
          label: Text(etiket),
          selected: secili,
          showCheckmark: false,
          selectedColor: _renk,
          labelStyle: TextStyle(
            color: secili ? Colors.white : _renk,
            fontWeight: FontWeight.w600,
          ),
          onSelected: (_) => onTap(),
        ),
      );

  Widget _indirilemedi(String il) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 64, color: _renk),
              const SizedBox(height: 12),
              Text('${sehirAdi(il)} bilgileri indirilemedi',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => setState(() {}),
                icon: const Icon(Icons.refresh),
                label: const Text('Yeniden dene'),
              ),
            ],
          ),
        ),
      );
}
