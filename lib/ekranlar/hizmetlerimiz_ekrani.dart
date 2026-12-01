import 'package:material_ui/material_ui.dart';

import 'arac_karti_ekrani.dart';
import 'mekan_liste_ekrani.dart';
import 'otopark_ekrani.dart';

/// "Hizmetlerimiz" sekmesi — erişilebilir hizmetler listesi.
class HizmetlerimizEkrani extends StatelessWidget {
  const HizmetlerimizEkrani({super.key});

  static final _hizmetler = [
    _Hizmet(
      ikon: Icons.local_parking,
      baslik: 'Otopark',
      aciklama: 'Engelli park yerlerini bulun, rezervasyon yapın',
      renk: Color(0xFF00695C),
      sayfa: () => const OtoparkEkrani(),
    ),
    _Hizmet(
      ikon: Icons.local_hospital_outlined,
      baslik: 'Sağlık',
      aciklama: 'Erişilebilir hastane ve klinikleri bulun',
      renk: Color(0xFF1565C0),
      sayfa: () => MekanListeEkrani.saglik(),
    ),
    _Hizmet(
      ikon: Icons.directions_bus_outlined,
      baslik: 'Ulaşım',
      aciklama: 'Engelsiz toplu ulaşım rotalarını keşfedin',
      renk: Color(0xFFE65100),
      sayfa: () => MekanListeEkrani.ulasim(),
    ),
    _Hizmet(
      ikon: Icons.theater_comedy_outlined,
      baslik: 'Kültür & Etkinlik',
      aciklama: 'Erişilebilir etkinlik ve mekânları görün',
      renk: Color(0xFF6A1B9A),
      sayfa: () => MekanListeEkrani.kultur(),
    ),
    _Hizmet(
      ikon: Icons.credit_card,
      baslik: 'Engelli Araç Kartı',
      aciklama: 'Aracınızı kaydedin, park hakkınızı yönetin',
      renk: Color(0xFF00695C),
      sayfa: () => const AracKartiEkrani(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F7),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              children: [
                const Text(
                  'Hizmetlerimiz',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF004D40),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Size en uygun erişilebilir hizmetler',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 16),
                for (final hizmet in _hizmetler)
                  _HizmetKarti(hizmet: hizmet),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Hizmet {
  final IconData ikon;
  final String baslik;
  final String aciklama;
  final Color renk;
  final Widget Function() sayfa;

  const _Hizmet({
    required this.ikon,
    required this.baslik,
    required this.aciklama,
    required this.renk,
    required this.sayfa,
  });
}

class _HizmetKarti extends StatelessWidget {
  final _Hizmet hizmet;
  const _HizmetKarti({required this.hizmet});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: hizmet.renk.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(hizmet.ikon, color: hizmet.renk, size: 28),
        ),
        title: Text(
          hizmet.baslik,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            hizmet.aciklama,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => hizmet.sayfa()),
        ),
      ),
    );
  }
}
