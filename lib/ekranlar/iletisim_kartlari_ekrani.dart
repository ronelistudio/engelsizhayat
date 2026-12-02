import 'package:material_ui/material_ui.dart';

import '../servisler/kart_servisi.dart';
import 'ortak.dart';

const _mor = Color(0xFF4527A0);

const _kartlar = <(String, IconData, List<String>)>[
  ('Kendimi tanıtayım', Icons.waving_hand_outlined, [
    'İşitme engelliyim. Lütfen yazarak iletişim kuralım.',
    'İşitme engelliyim. Yüzüme bakarak, yavaş ve tane tane konuşur musunuz?',
    'Konuşma güçlüğüm var. Lütfen biraz zaman tanıyın.',
    'Görme engelliyim. Bana yol gösterir misiniz?',
    'Otizmliyim. Gürültü ve kalabalık beni zorluyor. Sakin bir yere ihtiyacım var.',
  ]),
  ('Acil durum', Icons.emergency_outlined, [
    'Yardıma ihtiyacım var!',
    'Lütfen 112\'yi arayın.',
    'Nefes almakta zorlanıyorum.',
    'İlacımı almam gerekiyor.',
    'Lütfen yakınımı arayın.',
  ]),
  ('Ulaşım', Icons.directions_bus_outlined, [
    'Rampayı açar mısınız?',
    'Tekerlekli sandalyem için yer açar mısınız?',
    'Asansör nerede?',
    'İneceğim durağa gelince bana haber verir misiniz?',
    'Karşıya geçmeme yardım eder misiniz?',
  ]),
  ('Günlük', Icons.storefront_outlined, [
    'Engelli tuvaleti nerede?',
    'Rampalı veya basamaksız girişiniz var mı?',
    'Bunu benim için okur musunuz?',
    'Fiyatını yazar mısınız?',
    'İşaret dili bilen biri var mı?',
    'Sıra beklerken oturabileceğim bir yer var mı?',
  ]),
  ('Sağlık', Icons.local_hospital_outlined, [
    'Randevum var. Sıram gelince bana işaret eder misiniz?',
    'Ağrım var. Yerini göstereyim.',
    'Söylediklerinizi yazar mısınız?',
    'Bu ilacı nasıl kullanacağımı yazar mısınız?',
  ]),
];

/// Konuşmadan iletişim: cümleyi büyük yazıyla gösterir, isterse seslendirir.
class IletisimKartlariEkrani extends StatefulWidget {
  const IletisimKartlariEkrani({super.key});

  @override
  State<IletisimKartlariEkrani> createState() => _IletisimKartlariEkraniState();
}

class _IletisimKartlariEkraniState extends State<IletisimKartlariEkrani> {
  final _kutu = TextEditingController();

  @override
  void dispose() {
    _kutu.dispose();
    super.dispose();
  }

  void _goster(String metin) => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => BuyukKart(metin)));

  /// Kutudaki metinle işlem yapar; kutu boşsa uyarır.
  void _yazilanla(void Function(String) islem) {
    final s = _kutu.text.trim();
    s.isEmpty ? bildir(context, 'Önce bir cümle yazın.') : islem(s);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF4F8F7),
        appBar: AppBar(
          title: const Text('İletişim Kartları'),
          backgroundColor: _mor,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 160),
              children: [
                const Text('Bir karta dokunun; cümle büyük yazıyla açılır. '
                    'Karşınızdaki kişiye gösterin veya seslendirin.'),
                const SizedBox(height: 14),
                TextField(
                  controller: _kutu,
                  minLines: 1,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: 'Kendi cümlenizi yazın',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _yazilanla(_goster),
                      style: FilledButton.styleFrom(
                          backgroundColor: _mor, foregroundColor: Colors.white),
                      icon: const Icon(Icons.fullscreen),
                      label: const Text('Büyük göster'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _yazilanla((s) {
                        KartServisi.ekle(s);
                        _kutu.clear();
                        bildir(context, 'Kartlarınıza eklendi.');
                      }),
                      style: OutlinedButton.styleFrom(foregroundColor: _mor),
                      icon: const Icon(Icons.add),
                      label: const Text('Kartlarıma ekle'),
                    ),
                  ],
                ),
                ValueListenableBuilder<List<String>>(
                  valueListenable: KartServisi.liste,
                  builder: (context, l, _) => l.isEmpty
                      ? const SizedBox()
                      : _grup('Benim kartlarım', Icons.star_outline, l,
                          silinir: true),
                ),
                for (final (baslik, ikon, l) in _kartlar)
                  _grup(baslik, ikon, l),
              ],
            ),
          ),
        ),
      );

  Widget _grup(String baslik, IconData ikon, List<String> l,
          {bool silinir = false}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 22, bottom: 8),
            child: Row(
              children: [
                Icon(ikon, color: _mor),
                const SizedBox(width: 8),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(baslik,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                for (final s in l)
                  ListTile(
                    title: Text(s),
                    onTap: () => _goster(s),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SesDugmesi(s, renk: _mor),
                        if (silinir)
                          IconButton(
                            tooltip: 'Kartı sil',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => KartServisi.sil(s),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
}

/// Cümleyi ekranı dolduran yazıyla gösterir.
class BuyukKart extends StatelessWidget {
  final String metin;

  const BuyukKart(this.metin, {super.key});

  /// Metnin, kelimeleri bölünmeden kutuya sığdığı en büyük yazı boyutu.
  static double _boyut(String metin, TextStyle stil, Size kutu) {
    Size olc(String s, double b, double en) {
      final p = TextPainter(
        text: TextSpan(text: s, style: stil.copyWith(fontSize: b)),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: en);
      final boyut = p.size;
      p.dispose();
      return boyut;
    }

    final kelimeler = metin.split(RegExp(r'\s+'));
    for (var b = 120.0; b > 24; b -= 4) {
      if (olc(metin, b, kutu.width).height <= kutu.height &&
          kelimeler
              .every((k) => olc(k, b, double.infinity).width <= kutu.width)) {
        return b;
      }
    }
    return 24;
  }

  @override
  Widget build(BuildContext context) {
    const stil = TextStyle(
      fontFamily: 'Atkinson Hyperlegible',
      color: Colors.black,
      fontWeight: FontWeight.bold,
      letterSpacing: 0,
      height: 1.25,
    );
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Kartı gösterin'),
        backgroundColor: _mor,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, k) => Center(
                    child: SingleChildScrollView(
                      child: Text(
                        metin,
                        textAlign: TextAlign.center,
                        textScaler: TextScaler.noScaling,
                        style: stil.copyWith(
                            fontSize: _boyut(metin, stil, k.biggest)),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Sağda erişilebilirlik düğmesine yer kalır
              Padding(
                padding: const EdgeInsets.only(right: 72, bottom: 64),
                child: SesDugmesi(metin, renk: _mor, genis: true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
