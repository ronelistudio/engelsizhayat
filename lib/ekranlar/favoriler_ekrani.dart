import 'package:material_ui/material_ui.dart';

import '../data/kategoriler.dart';
import '../data/sehirler.dart';
import '../servisler/favori_servisi.dart';
import 'mekan_liste_ekrani.dart';

/// Kullanıcının kaydettiği yerler (tüm şehirlerden).
class FavorilerEkrani extends StatelessWidget {
  const FavorilerEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F7),
      appBar: AppBar(
        title: const Text('Favorilerim'),
        backgroundColor: const Color(0xFF00695C),
        foregroundColor: Colors.white,
      ),
      body: ValueListenableBuilder<List<Favori>>(
        valueListenable: FavoriServisi.liste,
        builder: (context, liste, _) {
          if (liste.isEmpty) return const _Bos();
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
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => MekanDetayEkrani(
                            mekan: f.mekan, kategori: k, il: f.il),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Bos extends StatelessWidget {
  const _Bos();

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.favorite_border,
                  size: 64, color: Color(0xFF00695C)),
              const SizedBox(height: 12),
              const Text('Henüz favoriniz yok',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(
                'Bir yerin sayfasındaki kalp düğmesine dokunarak '
                'onu buraya ekleyebilirsiniz.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade800),
              ),
            ],
          ),
        ),
      );
}
