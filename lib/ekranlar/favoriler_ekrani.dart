import 'package:material_ui/material_ui.dart';

import '../data/kategoriler.dart';
import '../data/sehirler.dart';
import '../servisler/favori_servisi.dart';
import '../servisler/not_servisi.dart';
import 'mekan_liste_ekrani.dart';

/// Kullanıcının kaydettiği ve not yazdığı yerler (tüm şehirlerden).
class FavorilerEkrani extends StatelessWidget {
  const FavorilerEkrani({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: const Color(0xFFF4F8F7),
          appBar: AppBar(
            title: const Text('Favorilerim ve notlarım'),
            backgroundColor: const Color(0xFF00695C),
            foregroundColor: Colors.white,
            bottom: const TabBar(
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              indicatorColor: Colors.white,
              tabs: [
                Tab(icon: Icon(Icons.favorite), text: 'Favoriler'),
                Tab(icon: Icon(Icons.edit_note), text: 'Notlar'),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              ValueListenableBuilder<List<Favori>>(
                valueListenable: FavoriServisi.liste,
                builder: (context, l, _) => _Yerler(
                  l,
                  bosIkon: Icons.favorite_border,
                  bosBaslik: 'Henüz favoriniz yok',
                  bosMetin: 'Bir yerin sayfasındaki kalp düğmesine dokunarak '
                      'onu buraya ekleyebilirsiniz.',
                ),
              ),
              ValueListenableBuilder<List<YerNotu>>(
                valueListenable: NotServisi.liste,
                builder: (context, l, _) => _Yerler(
                  [for (final n in l) n.yer],
                  bosIkon: Icons.edit_note,
                  bosBaslik: 'Henüz notunuz yok',
                  bosMetin: 'Gittiğiniz bir yerin sayfasında "Buraya gittiniz '
                      'mi?" kartına dokunup erişim notunuzu yazabilirsiniz.',
                ),
              ),
            ],
          ),
        ),
      );
}

class _Yerler extends StatelessWidget {
  final List<Favori> liste;
  final IconData bosIkon;
  final String bosBaslik;
  final String bosMetin;

  const _Yerler(
    this.liste, {
    required this.bosIkon,
    required this.bosBaslik,
    required this.bosMetin,
  });

  @override
  Widget build(BuildContext context) {
    if (liste.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(bosIkon, size: 64, color: const Color(0xFF00695C)),
              const SizedBox(height: 12),
              Text(bosBaslik,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(bosMetin,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade800)),
            ],
          ),
        ),
      );
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          itemCount: liste.length,
          itemBuilder: (context, i) {
            final f = liste[i];
            final k = kategori(f.kategori);
            return MekanKarti(
              mekan: f.mekan,
              kategori: k,
              ekBilgi: sehirAdi(f.il),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => MekanDetayEkrani(
                      mekan: f.mekan, kategori: k, il: f.il))),
            );
          },
        ),
      ),
    );
  }
}
