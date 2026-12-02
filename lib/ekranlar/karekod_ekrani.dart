import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../data/kategoriler.dart';
import '../data/ornek_veriler.dart';
import '../models/mekan.dart';
import '../servisler/sehir_servisi.dart';
import 'mekan_liste_ekrani.dart';
import 'otopark_detay_ekrani.dart';

/// Karekod tarama ekranı. Otopark ve mekân girişlerindeki
/// `engelsizyasam:<id>` biçimindeki kodları okuyup ilgili sayfayı açar.
/// Kamera kullanılamazsa kod elle de girilebilir.
class KarekodEkrani extends StatefulWidget {
  const KarekodEkrani({super.key});

  @override
  State<KarekodEkrani> createState() => _KarekodEkraniState();
}

class _KarekodEkraniState extends State<KarekodEkrani> {
  static const _renk = Color(0xFF00695C);
  final _kontrolcu = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );
  final _elleKod = TextEditingController();
  bool _islendi = false;

  @override
  void dispose() {
    _kontrolcu.dispose();
    _elleKod.dispose();
    super.dispose();
  }

  /// Okunan kodu çözümler; tanınırsa ilgili sayfayı açar.
  Future<void> _kodIsle(String ham) async {
    if (_islendi) return;
    var id = ham.trim();
    if (id.toLowerCase().startsWith('engelsizyasam:')) {
      id = id.substring('engelsizyasam:'.length);
    }
    id = id.split(':').last.toLowerCase();

    Widget? hedef;
    for (final p in ornekParkYerleri) {
      if (p.id == id) hedef = OtoparkDetayEkrani(parkYeri: p);
    }
    // Seçili şehrin yerleri (kayıt kimliği, ör. n123456)
    final il = SehirServisi.secili.value;
    final veri = await SehirServisi.veri(il)
        .catchError((Object _) => <String, List<Mekan>>{});
    for (final e in veri.entries) {
      for (final m in e.value) {
        if (m.id == id) {
          hedef = MekanDetayEkrani(
              mekan: m, kategori: kategori(e.key), il: il);
        }
      }
    }
    if (!mounted || _islendi) return;

    if (hedef == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Bu karekod tanınmadı: $ham'),
          ),
        );
      return;
    }
    _islendi = true;
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => hedef!));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F7),
      appBar: AppBar(
        title: const Text('Karekod Tara'),
        backgroundColor: _renk,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Feneri aç/kapat',
            icon: const Icon(Icons.flashlight_on_outlined),
            onPressed: () => _kontrolcu.toggleTorch(),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Otopark veya mekân girişindeki karekodu kare alanın '
                'içine getirin.',
                style: TextStyle(fontSize: 15, color: Colors.grey.shade900),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      MobileScanner(
                        controller: _kontrolcu,
                        onDetect: (yakalama) {
                          final deger = yakalama.barcodes
                              .map((b) => b.rawValue)
                              .whereType<String>()
                              .firstOrNull;
                          if (deger != null) _kodIsle(deger);
                        },
                        errorBuilder: (context, hata) => Container(
                          color: Colors.black87,
                          padding: const EdgeInsets.all(24),
                          alignment: Alignment.center,
                          child: const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.no_photography_outlined,
                                  color: Colors.white, size: 48),
                              SizedBox(height: 12),
                              Text(
                                'Kameraya erişilemedi. Kamera iznini '
                                'kontrol edin veya kodu aşağıya elle girin.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                      IgnorePointer(
                        child: Center(
                          child: FractionallySizedBox(
                            widthFactor: 0.65,
                            heightFactor: 0.65,
                            child: Container(
                              decoration: BoxDecoration(
                                border:
                                    Border.all(color: Colors.white, width: 3),
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Kodu elle girin',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _elleKod,
                      textInputAction: TextInputAction.go,
                      onSubmitted: _kodIsle,
                      decoration: InputDecoration(
                        hintText: 'ör. p1',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: () => _kodIsle(_elleKod.text),
                      style: FilledButton.styleFrom(backgroundColor: _renk),
                      child: const Text('Aç'),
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
