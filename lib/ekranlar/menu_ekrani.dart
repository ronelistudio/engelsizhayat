import 'package:material_ui/material_ui.dart';

import '../data/kategoriler.dart';
import 'acil_ekrani.dart';
import 'arama_ekrani.dart';
import 'haklar_ekrani.dart';
import 'iletisim_kartlari_ekrani.dart';
import 'mekan_liste_ekrani.dart';
import 'sehir_secici.dart';
import 'otopark_ekrani.dart';
import 'rezervasyonlarim_ekrani.dart';

/// Uygulamanın ana menüsü.
/// Otopark ve şehir bazlı hizmet bölümlerine geçiş sağlar.
class MenuEkrani extends StatelessWidget {
  final String ad;
  final String email;

  const MenuEkrani({super.key, required this.ad, required this.email});

  String _selamlama() {
    final s = DateTime.now().hour;
    if (s < 6) return 'İyi geceler';
    if (s < 12) return 'Günaydın';
    if (s < 18) return 'İyi günler';
    return 'İyi akşamlar';
  }

  String _bugun() {
    const aylar = [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
    ];
    const gunler = [
      'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'
    ];
    final simdi = DateTime.now();
    return '${simdi.day} ${aylar[simdi.month - 1]} ${simdi.year}, '
        '${gunler[simdi.weekday - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final bolumler = [
      _BolumKarti(
        ikon: Icons.local_parking,
        baslik: 'Otopark',
        aciklama: 'Engelli park yerlerini bulun, rezervasyon yapın',
        renk: const Color(0xFF00695C),
        sayfa: () => const OtoparkEkrani(),
      ),
      for (final k in kategoriler.where((k) => k.kod != 'otopark'))
        _BolumKarti(
          ikon: k.ikon,
          baslik: k.baslik,
          aciklama: k.aciklama,
          renk: k.renk,
          sayfa: () => MekanListeEkrani(kategori: k),
        ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F7),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
          children: [
          // Sayfa başlığı (hap gezinmenin üstünde kendi başlığı var)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFF00695C),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.accessible,
                      color: Colors.white, size: 24),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Engelsiz Yaşam',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF004D40),
                        ),
                      ),
                      Text(
                        'Herkes için erişilebilir bir yaşam',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Karşılama bandı
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00695C), Color(0xFF26A69A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00695C).withValues(alpha: 0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Text(
                    ad.isNotEmpty ? ad[0].toUpperCase() : 'E',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00695C),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_selamlama()},',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.95),
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        ad,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _bugun(),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const SehirKarti(),
          const SizedBox(height: 10),
          const _AramaDugmesi(),
          const SizedBox(height: 10),
          const _HizliErisim(),
          const SizedBox(height: 16),
          const Text(
            'Bölümler',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          // Bölüm kartları
          LayoutBuilder(
            builder: (context, constraints) => GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: constraints.maxWidth >= 760 ? 4 : 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: _kartYuksekligi(context),
              ),
              children: [
              for (final bolum in bolumler)
                _BolumKartWidget(
                  kart: bolum,
                  onTik: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => bolum.sayfa()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Rezervasyonlarım kısayolu
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Colors.teal.shade100),
            ),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFE0F2F1),
                child: Icon(Icons.event_available, color: Color(0xFF00695C)),
              ),
              title: const Text(
                'Rezervasyonlarım',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('Otopark rezervasyonlarınızı görüntüleyin'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const RezervasyonlarimEkrani(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Engelsiz Yaşam — Herkes için erişilebilir bir yaşam',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade800),
          ),
          ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Arama sayfasını açan, arama kutusu görünümlü düğme.
class _AramaDugmesi extends StatelessWidget {
  const _AramaDugmesi();

  @override
  Widget build(BuildContext context) => Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.teal.shade100),
        ),
        child: ListTile(
          leading: const Icon(Icons.search, color: Color(0xFF00695C)),
          title: const Text('Tüm hizmetlerde ara'),
          subtitle: const Text('Eczane, müze, kafe, ilçe...'),
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const AramaEkrani())),
        ),
      );
}

/// Acil yardım, haklar ve iletişim kartları düğmeleri.
class _HizliErisim extends StatelessWidget {
  const _HizliErisim();

  @override
  Widget build(BuildContext context) {
    final dugmeler = [
      _dugme(context, Icons.emergency, 'Acil Yardım', const Color(0xFFB71C1C),
          () => const AcilEkrani()),
      _dugme(context, Icons.gavel, 'Haklarım', const Color(0xFF1565C0),
          () => const HaklarEkrani()),
      _dugme(context, Icons.record_voice_over, 'İletişim Kartları',
          const Color(0xFF4527A0), () => const IletisimKartlariEkrani()),
    ];
    // Büyük yazıda yan yana sığmaz, alt alta dizilir.
    if (MediaQuery.textScalerOf(context).scale(10) > 12.5) {
      return Column(
        children: [
          for (final d in dugmeler)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SizedBox(width: double.infinity, child: d),
            ),
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, d) in dugmeler.indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(child: d),
          ],
        ],
      ),
    );
  }

  Widget _dugme(BuildContext context, IconData ikon, String yazi, Color renk,
          Widget Function() sayfa) =>
      Material(
        color: renk,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          button: true,
          child: InkWell(
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => sayfa())),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(ikon, color: Colors.white, size: 30),
                  const SizedBox(height: 6),
                  Text(
                    yazi,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _BolumKarti {
  final IconData ikon;
  final String baslik;
  final String aciklama;
  final Color renk;
  final Widget Function() sayfa;

  const _BolumKarti({
    required this.ikon,
    required this.baslik,
    required this.aciklama,
    required this.renk,
    required this.sayfa,
  });
}

/// Büyütülmüş yazı da sığsın diye kart yüksekliği yazı ölçeğine göre hesaplanır.
double _kartYuksekligi(BuildContext context) {
  final olcek = MediaQuery.textScalerOf(context).scale(100) / 100;
  final baslikSatiri = olcek > 1.2 ? 3 : 2;
  return 112 + olcek * (25 * baslikSatiri + 54);
}

class _BolumKartWidget extends StatelessWidget {
  final _BolumKarti kart;
  final VoidCallback onTik;

  const _BolumKartWidget({required this.kart, required this.onTik});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTik,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: kart.renk.withValues(alpha: 0.12),
                    child: Icon(kart.ikon, size: 28, color: kart.renk),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    kart.baslik,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Flexible(
                    child: Text(
                      kart.aciklama,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 11.5, color: Colors.grey.shade800),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
