import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/mekan.dart';
import 'depo_web.dart' if (dart.library.io) 'depo_io.dart';

/// Kullanıcının seçtiği şehri tutar; şehir verilerini gerektiğinde indirir.
class SehirServisi {
  SehirServisi._();

  static const _anahtar = 'secili_sehir';
  static const _tazelemeSuresi = Duration(days: 7);

  /// İl dosyalarının yayınlandığı adres (kaynak klasör: `web/veri`).
  static final Uri _adres = kIsWeb
      ? Uri.base.resolve('veri/')
      : Uri.parse('https://ronelistudio.github.io/engelsizhayat/veri/');

  /// Seçili ilin plaka kodu. Varsayılan: İstanbul (34).
  static final ValueNotifier<String> secili = ValueNotifier('34');

  static final Map<String, Future<Map<String, List<Mekan>>>> _onbellek = {};

  /// Testlerde sahte sunucu kullanabilmek için değiştirilebilir.
  @visibleForTesting
  static http.Client istemci = http.Client();

  /// Uygulama açılırken kayıtlı şehri okur.
  static Future<void> yukle() async {
    final prefs = await SharedPreferences.getInstance();
    secili.value = prefs.getString(_anahtar) ?? '34';
  }

  static Future<void> sec(String kod) async {
    secili.value = kod;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_anahtar, kod);
  }

  /// Bir ilin tüm kategorilerdeki yerlerini döndürür
  /// (anahtar: kategori kodu, ör. "saglik"). İndirilemezse hata verir;
  /// sonraki çağrı yeniden dener.
  static Future<Map<String, List<Mekan>>> veri(String kod) =>
      _onbellek[kod] ??= _getir(kod);

  static Future<Map<String, List<Mekan>>> _getir(String kod) async {
    try {
      final kayitli = await depoOku('$kod.json');
      if (kayitli != null) {
        try {
          final sonuc = _coz(kayitli.metin);
          if (DateTime.now().difference(kayitli.tarih) > _tazelemeSuresi) {
            // Eski veri hemen gösterilir, yenisi sonraki açılış için iner.
            _indir(kod).then((_) {}, onError: (_) {});
          }
          return sonuc;
        } on FormatException {
          // Bozuk dosya: yeniden indirilir.
        }
      }
      return _coz(await _indir(kod));
    } catch (_) {
      _onbellek.remove(kod);
      rethrow;
    }
  }

  static Future<String> _indir(String kod) async {
    final yanit = await istemci
        .get(_adres.resolve('$kod.json'))
        .timeout(const Duration(seconds: 60));
    if (yanit.statusCode != 200) {
      throw http.ClientException('Sunucu yanıtı: ${yanit.statusCode}');
    }
    final metin = utf8.decode(yanit.bodyBytes);
    jsonDecode(metin) as Map; // Bozuk yanıt saklanmasın
    await depoYaz('$kod.json', metin);
    return metin;
  }

  static Map<String, List<Mekan>> _coz(String metin) =>
      (jsonDecode(metin) as Map<String, dynamic>).map((k, v) => MapEntry(
            k,
            (v as List)
                .map((e) => Mekan.fromJson(e as Map<String, dynamic>))
                .toList(),
          ));
}
