import 'dart:math' as math;

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/kategoriler.dart';
import '../data/turkce.dart';
import '../models/mekan.dart';
import 'mekan_liste_ekrani.dart';

/// Listelenen yerleri harita üzerinde gösterir. Yakın yerler, yakınlaştırınca
/// açılan sayılı gruplar halinde toplanır.
class HaritaEkrani extends StatefulWidget {
  final Kategori kategori;
  final String il;
  final List<Mekan> mekanlar;
  final LatLng? konum;

  const HaritaEkrani({
    super.key,
    required this.kategori,
    required this.il,
    required this.mekanlar,
    this.konum,
  });

  @override
  State<HaritaEkrani> createState() => _HaritaEkraniState();
}

class _HaritaEkraniState extends State<HaritaEkrani> {
  final _kontrol = MapController();

  @override
  void dispose() {
    _kontrol.dispose();
    super.dispose();
  }

  void _yakinlas(double fark) {
    final k = _kontrol.camera;
    _kontrol.move(k.center, (k.zoom + fark).clamp(5.0, 19.0));
  }

  void _ac(Mekan m) {
    final e = erisimBilgisi(m.erisim);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(m.ad,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              if (m.adres.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(m.adres),
              ],
              const SizedBox(height: 10),
              Wrap(spacing: 6, runSpacing: 4, children: [
                etiket(
                    Icons.category_outlined, m.tur, widget.kategori.renk),
                etiket(e.ikon, e.metin, e.renk),
              ]),
              const SizedBox(height: 14),
              FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: widget.kategori.renk,
                    minimumSize: const Size(0, 48)),
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => MekanDetayEkrani(
                        mekan: m, kategori: widget.kategori, il: widget.il),
                  ));
                },
                child: const Text('Ayrıntıları gör'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final k = widget.kategori;
    final noktalar = [for (final m in widget.mekanlar) LatLng(m.lat, m.lon)];
    final konum = widget.konum;
    return Scaffold(
      appBar: AppBar(
        title: Text('${k.baslik} haritası'),
        backgroundColor: k.renk,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _kontrol,
            options: MapOptions(
              initialCenter: konum ?? noktalar.first,
              initialZoom: 14,
              initialCameraFit: konum != null || noktalar.length < 2
                  ? null
                  : CameraFit.coordinates(
                      coordinates: noktalar,
                      padding: const EdgeInsets.all(48),
                      maxZoom: 16,
                    ),
              minZoom: 5,
              maxZoom: 19,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.engelsizyasam.engelsiz_yasam',
                maxNativeZoom: 19,
              ),
              _YerKatmani(
                mekanlar: widget.mekanlar,
                kategori: k,
                onMekan: _ac,
                onGrup: (merkez) => _kontrol.move(
                    merkez, math.min(_kontrol.camera.zoom + 2, 19)),
              ),
              if (konum != null)
                MarkerLayer(markers: [
                  Marker(
                    point: konum,
                    width: 26,
                    height: 26,
                    child: Semantics(
                      label: 'Konumunuz',
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF1565C0),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: const [
                            BoxShadow(color: Colors.black38, blurRadius: 6),
                          ],
                        ),
                      ),
                    ),
                  ),
                ]),
              Align(
                alignment: Alignment.bottomLeft,
                child: Semantics(
                  link: true,
                  child: GestureDetector(
                    onTap: () => launchUrl(
                        Uri.parse('https://www.openstreetmap.org/copyright'),
                        mode: LaunchMode.externalApplication),
                    child: Container(
                      color: Colors.white.withValues(alpha: 0.85),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      child: const Text('© OpenStreetMap katkıda bulunanlar',
                          style: TextStyle(fontSize: 11)),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            right: 12,
            top: 12,
            child: Column(children: [
              _dugme(Icons.add, 'Yakınlaştır', () => _yakinlas(1)),
              const SizedBox(height: 8),
              _dugme(Icons.remove, 'Uzaklaştır', () => _yakinlas(-1)),
              if (konum != null) ...[
                const SizedBox(height: 8),
                _dugme(Icons.my_location, 'Konumuma git',
                    () => _kontrol.move(konum, 15)),
              ],
            ]),
          ),
        ],
      ),
    );
  }

  Widget _dugme(IconData ikon, String ipucu, VoidCallback onPressed) =>
      Material(
        color: Colors.white,
        elevation: 3,
        shape: const CircleBorder(),
        child: IconButton(
          tooltip: ipucu,
          icon: Icon(ikon, color: widget.kategori.renk),
          iconSize: 26,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: onPressed,
        ),
      );
}

/// Görünen alandaki yerleri ekran karelerine göre gruplayıp çizer.
class _YerKatmani extends StatelessWidget {
  static const _kare = 64.0;

  final List<Mekan> mekanlar;
  final Kategori kategori;
  final ValueChanged<Mekan> onMekan;
  final ValueChanged<LatLng> onGrup;

  const _YerKatmani({
    required this.mekanlar,
    required this.kategori,
    required this.onMekan,
    required this.onGrup,
  });

  @override
  Widget build(BuildContext context) {
    final kamera = MapCamera.of(context);
    final sinir = kamera.visibleBounds;
    final payLat = (sinir.north - sinir.south) * 0.1;
    final payLon = (sinir.east - sinir.west) * 0.1;
    // Gruplar yakınlaştırma adımına göre sabit kalsın diye tam sayı zoom.
    final zoom = kamera.zoom.floorToDouble();
    final gruplar = <(int, int), List<Mekan>>{};
    for (final m in mekanlar) {
      if (m.lat < sinir.south - payLat ||
          m.lat > sinir.north + payLat ||
          m.lon < sinir.west - payLon ||
          m.lon > sinir.east + payLon) {
        continue;
      }
      final p = kamera.projectAtZoom(LatLng(m.lat, m.lon), zoom);
      (gruplar[((p.dx / _kare).floor(), (p.dy / _kare).floor())] ??= [])
          .add(m);
    }
    // En yakın düzeyde üst üste binen yerler de tek tek gösterilir.
    if (kamera.zoom >= 18) {
      return MarkerLayer(markers: [
        for (final g in gruplar.values)
          for (final m in g) _yer(m),
      ]);
    }
    // Komşu karelerde merkezleri birbirine değen gruplar birleştirilir.
    final sirali = gruplar.values.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    final sonuc = <({List<Mekan> yerler, Offset nokta})>[];
    for (final g in sirali) {
      final p = kamera.projectAtZoom(_merkez(g), zoom);
      final komsu =
          sonuc.where((s) => (s.nokta - p).distance < 54).firstOrNull;
      if (komsu == null) {
        sonuc.add((yerler: g, nokta: p));
      } else {
        komsu.yerler.addAll(g);
      }
    }
    return MarkerLayer(markers: [
      for (final s in sonuc)
        if (s.yerler.length == 1)
          _yer(s.yerler.single)
        else
          _grup(s.yerler, kamera.unprojectAtZoom(s.nokta, zoom)),
    ]);
  }

  static LatLng _merkez(List<Mekan> g) => LatLng(
        g.fold(0.0, (t, m) => t + m.lat) / g.length,
        g.fold(0.0, (t, m) => t + m.lon) / g.length,
      );

  Marker _yer(Mekan m) {
    final e = erisimBilgisi(m.erisim);
    final erisilebilir =
        m.erisim == Erisim.uygun || m.erisim == Erisim.kismen;
    return Marker(
      point: LatLng(m.lat, m.lon),
      width: 48,
      height: 48,
      child: Semantics(
        button: true,
        label: '${m.ad}, ${m.tur}, ${e.metin}',
        excludeSemantics: true,
        onTap: () => onMekan(m),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onMekan(m),
          child: Center(
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: erisilebilir ? e.renk : kategori.renk,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 4),
                ],
              ),
              child: Icon(erisilebilir ? e.ikon : kategori.ikon,
                  color: Colors.white, size: 19),
            ),
          ),
        ),
      ),
    );
  }

  Marker _grup(List<Mekan> g, LatLng merkez) {
    return Marker(
      point: merkez,
      width: 52,
      height: 52,
      child: Semantics(
        button: true,
        label: '${g.length} yer, yakınlaştırmak için dokunun',
        excludeSemantics: true,
        onTap: () => onGrup(merkez),
        child: GestureDetector(
          onTap: () => onGrup(merkez),
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: kategori.renk.withValues(alpha: 0.92),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 4),
              ],
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                sayiMetni(g.length),
                textScaler: TextScaler.noScaling,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
