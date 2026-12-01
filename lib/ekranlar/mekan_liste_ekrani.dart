import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/ornek_mekanlar.dart';
import '../models/mekan.dart';

/// Sağlık, Ulaşım ve Kültür & Etkinlik bölümlerinin ortak liste ekranı:
/// arama kutusu, tür filtreleri, kartlar ve detay sayfası.
class MekanListeEkrani extends StatefulWidget {
  final String baslik;
  final String aramaIpucu;
  final IconData ikon;
  final Color renk;
  final List<Mekan> mekanlar;
  final String bilgiEtiketi; // Detayda "bilgi" alanının başlığı

  const MekanListeEkrani({
    super.key,
    required this.baslik,
    required this.aramaIpucu,
    required this.ikon,
    required this.renk,
    required this.mekanlar,
    required this.bilgiEtiketi,
  });

  factory MekanListeEkrani.saglik() => const MekanListeEkrani(
        baslik: 'Erişilebilir Sağlık',
        aramaIpucu: 'Hastane, klinik veya eczane ara...',
        ikon: Icons.local_hospital_outlined,
        renk: Color(0xFF1565C0),
        mekanlar: ornekSaglikYerleri,
        bilgiEtiketi: 'Çalışma saatleri',
      );

  factory MekanListeEkrani.ulasim() => const MekanListeEkrani(
        baslik: 'Engelsiz Ulaşım',
        aramaIpucu: 'Hat, durak veya istasyon ara...',
        ikon: Icons.directions_bus_outlined,
        renk: Color(0xFFE65100),
        mekanlar: ornekUlasimHatlari,
        bilgiEtiketi: 'Sefer sıklığı',
      );

  factory MekanListeEkrani.kultur() => const MekanListeEkrani(
        baslik: 'Kültür & Etkinlik',
        aramaIpucu: 'Etkinlik veya mekân ara...',
        ikon: Icons.theater_comedy_outlined,
        renk: Color(0xFF6A1B9A),
        mekanlar: ornekEtkinlikler,
        bilgiEtiketi: 'Tarih ve saat',
      );

  @override
  State<MekanListeEkrani> createState() => _MekanListeEkraniState();
}

class _MekanListeEkraniState extends State<MekanListeEkrani> {
  final _aramaController = TextEditingController();
  String _arama = '';
  String? _tur; // null = Tümü

  @override
  void dispose() {
    _aramaController.dispose();
    super.dispose();
  }

  List<String> get _turler =>
      widget.mekanlar.map((m) => m.tur).toSet().toList();

  List<Mekan> get _filtreliListe {
    final q = _arama.toLowerCase();
    return widget.mekanlar.where((m) {
      if (_tur != null && m.tur != _tur) return false;
      if (q.isEmpty) return true;
      return m.ad.toLowerCase().contains(q) ||
          m.adres.toLowerCase().contains(q) ||
          m.ozellikler.any((o) => o.toLowerCase().contains(q));
    }).toList()
      ..sort((a, b) => a.mesafeKm.compareTo(b.mesafeKm));
  }

  @override
  Widget build(BuildContext context) {
    final liste = _filtreliListe;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F7),
      appBar: AppBar(
        title: Text(widget.baslik),
        backgroundColor: widget.renk,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  controller: _aramaController,
                  decoration: InputDecoration(
                    hintText: widget.aramaIpucu,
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
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    _cip('Tümü', null),
                    for (final t in _turler) _cip(t, t),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    '${liste.length} sonuç listelendi',
                    style:
                        TextStyle(color: Colors.grey.shade800, fontSize: 12.5),
                  ),
                ),
              ),
              Expanded(
                child: liste.isEmpty
                    ? _bosListe()
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: liste.length,
                        itemBuilder: (context, i) => _MekanKarti(
                          mekan: liste[i],
                          renk: widget.renk,
                          ikon: widget.ikon,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => MekanDetayEkrani(
                                mekan: liste[i],
                                renk: widget.renk,
                                ikon: widget.ikon,
                                bilgiEtiketi: widget.bilgiEtiketi,
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cip(String etiket, String? tur) {
    final secili = _tur == tur;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: FilterChip(
        label: Text(etiket),
        selected: secili,
        showCheckmark: false,
        selectedColor: widget.renk,
        labelStyle: TextStyle(
          color: secili ? Colors.white : widget.renk,
          fontWeight: FontWeight.w600,
        ),
        onSelected: (_) => setState(() => _tur = tur),
      ),
    );
  }

  Widget _bosListe() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey.shade800),
            const SizedBox(height: 12),
            const Text(
              'Sonuç bulunamadı',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Arama veya filtreleri değiştirmeyi deneyin.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade800),
            ),
          ],
        ),
      ),
    );
  }
}

class _MekanKarti extends StatelessWidget {
  final Mekan mekan;
  final Color renk;
  final IconData ikon;
  final VoidCallback onTap;

  const _MekanKarti({
    required this.mekan,
    required this.renk,
    required this.ikon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: renk,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(ikon, color: Colors.white, size: 30),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mekan.ad,
                      style: const TextStyle(
                          fontSize: 15.5, fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      mekan.adres,
                      style:
                          TextStyle(fontSize: 11.5, color: Colors.grey.shade800),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        etiket(Icons.category_outlined, mekan.tur, renk),
                        if (mekan.mesafeKm > 0)
                          etiket(Icons.near_me,
                              '${mekan.mesafeKm.toStringAsFixed(1)} km',
                              Colors.blueGrey),
                        etiket(Icons.schedule, mekan.bilgi,
                            Colors.teal.shade800),
                        etiket(Icons.star, mekan.puan.toStringAsFixed(1),
                            Colors.amber.shade900),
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

/// Seçilen yerin ayrıntıları ve erişilebilirlik özellikleri.
class MekanDetayEkrani extends StatelessWidget {
  final Mekan mekan;
  final Color renk;
  final IconData ikon;
  final String bilgiEtiketi;

  const MekanDetayEkrani({
    super.key,
    required this.mekan,
    required this.renk,
    required this.ikon,
    required this.bilgiEtiketi,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F7),
      appBar: AppBar(
        title: Text(mekan.tur),
        backgroundColor: renk,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: renk.withValues(alpha: 0.12),
                    child: Icon(ikon, color: renk, size: 32),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      mekan.ad,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    _satir(Icons.place_outlined, 'Adres', mekan.adres),
                    _satir(Icons.schedule, bilgiEtiketi, mekan.bilgi),
                    if (mekan.mesafeKm > 0)
                      _satir(Icons.near_me, 'Mesafe',
                          '${mekan.mesafeKm.toStringAsFixed(1)} km'),
                    _satir(Icons.star_outline, 'Erişilebilirlik puanı',
                        '${mekan.puan.toStringAsFixed(1)} / 10'),
                    if (mekan.telefon != null)
                      ListTile(
                        leading: Icon(Icons.phone_outlined, color: renk),
                        title: const Text('Telefon'),
                        subtitle: Text(mekan.telefon!),
                        trailing: IconButton(
                          tooltip: 'Numarayı kopyala',
                          icon: const Icon(Icons.copy),
                          onPressed: () {
                            Clipboard.setData(
                                ClipboardData(text: mekan.telefon!));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                behavior: SnackBarBehavior.floating,
                                content: Text('Numara kopyalandı.'),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text('Hakkında',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(mekan.aciklama,
                  style: const TextStyle(fontSize: 14.5, height: 1.4)),
              const SizedBox(height: 18),
              const Text('Erişilebilirlik özellikleri',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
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
          ),
        ),
      ),
    );
  }

  Widget _satir(IconData i, String baslik, String deger) => ListTile(
        leading: Icon(i, color: renk),
        title: Text(baslik),
        subtitle: Text(deger),
      );
}
