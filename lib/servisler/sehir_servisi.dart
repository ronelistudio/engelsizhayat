import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/mekan.dart';

/// Kullanıcının seçtiği şehri tutar ve şehir verilerini yükler.
class SehirServisi {
  SehirServisi._();

  static const _anahtar = 'secili_sehir';

  /// Seçili ilin plaka kodu. Varsayılan: İstanbul (34).
  static final ValueNotifier<String> secili = ValueNotifier('34');

  static final Map<String, Future<Map<String, List<Mekan>>>> _onbellek = {};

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
  /// (anahtar: kategori kodu, ör. "saglik").
  static Future<Map<String, List<Mekan>>> veri(String kod) =>
      _onbellek[kod] ??= _oku(kod);

  static Future<Map<String, List<Mekan>>> _oku(String kod) async {
    try {
      final ham = await rootBundle.loadString('assets/veri/$kod.json');
      final json = jsonDecode(ham) as Map<String, dynamic>;
      return json.map((k, v) => MapEntry(
            k,
            (v as List)
                .map((e) => Mekan.fromJson(e as Map<String, dynamic>))
                .toList(),
          ));
    } catch (_) {
      _onbellek.remove(kod);
      return {};
    }
  }
}
