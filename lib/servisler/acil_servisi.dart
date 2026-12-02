import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Acil durumda gösterilecek kişisel bilgiler. Yalnızca bu cihazda saklanır.
class AcilBilgi {
  final String yakinAd;
  final String yakinTelefon;
  final String kanGrubu;
  final String saglik; // hastalık, engel durumu
  final String ilac; // ilaç ve alerjiler

  const AcilBilgi({
    this.yakinAd = '',
    this.yakinTelefon = '',
    this.kanGrubu = '',
    this.saglik = '',
    this.ilac = '',
  });

  bool get bos => [yakinAd, yakinTelefon, kanGrubu, saglik, ilac]
      .every((s) => s.isEmpty);

  /// Görevliye gösterilecek veya okutulacak satırlar.
  List<(String, String)> get satirlar => [
        if (kanGrubu.isNotEmpty) ('Kan grubu', kanGrubu),
        if (saglik.isNotEmpty) ('Sağlık ve engel durumu', saglik),
        if (ilac.isNotEmpty) ('İlaç ve alerjiler', ilac),
        if (yakinAd.isNotEmpty || yakinTelefon.isNotEmpty)
          ('Aranacak yakınım', '$yakinAd $yakinTelefon'.trim()),
      ];
}

class AcilServisi {
  AcilServisi._();

  static const _anahtar = 'acil_bilgi';
  static final ValueNotifier<AcilBilgi> bilgi =
      ValueNotifier(const AcilBilgi());

  static Future<void> yukle() async {
    final prefs = await SharedPreferences.getInstance();
    final l = prefs.getStringList(_anahtar);
    bilgi.value = l == null || l.length != 5
        ? const AcilBilgi()
        : AcilBilgi(
            yakinAd: l[0],
            yakinTelefon: l[1],
            kanGrubu: l[2],
            saglik: l[3],
            ilac: l[4],
          );
  }

  static Future<void> kaydet(AcilBilgi b) async {
    bilgi.value = b;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_anahtar,
        [b.yakinAd, b.yakinTelefon, b.kanGrubu, b.saglik, b.ilac]);
  }
}

/// Mesaj uygulamasını hazır metinle açan adres. Mesajı kullanıcı gönderir.
Uri smsUri(String numara, String metin) => Uri.parse(
    'sms:${numara.replaceAll(RegExp(r'[^0-9+]'), '')}'
    '?body=${Uri.encodeComponent(metin)}');

String konumMesaji(double lat, double lon) =>
    'Yardıma ihtiyacım var. Konumum: '
    'https://www.google.com/maps/search/?api=1&query='
    '${lat.toStringAsFixed(6)},${lon.toStringAsFixed(6)}';
