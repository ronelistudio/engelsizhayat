import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/mekan.dart';

/// Kaydedilen bir yer; bilgisiyle birlikte saklanır, internetsiz de açılır.
typedef Favori = ({String il, String kategori, Mekan mekan});

Map<String, dynamic> favoriJson(Favori f) =>
    {'il': f.il, 'k': f.kategori, 'm': f.mekan.toJson()};

Favori favoriCoz(Map<String, dynamic> j) => (
      il: j['il'] as String,
      kategori: j['k'] as String,
      mekan: Mekan.fromJson(j['m'] as Map<String, dynamic>),
    );

/// Favori yerler. Yalnızca bu cihazda saklanır.
class FavoriServisi {
  FavoriServisi._();

  static const _anahtar = 'favoriler';
  static final ValueNotifier<List<Favori>> liste = ValueNotifier(const []);

  static Future<void> yukle() async {
    final prefs = await SharedPreferences.getInstance();
    final sonuc = <Favori>[];
    for (final s in prefs.getStringList(_anahtar) ?? const <String>[]) {
      try {
        sonuc.add(favoriCoz(jsonDecode(s) as Map<String, dynamic>));
      } catch (_) {
        // Okunamayan kayıt atlanır.
      }
    }
    liste.value = sonuc;
  }

  static bool varMi(String id) => liste.value.any((f) => f.mekan.id == id);

  /// Ekler veya çıkarır; eklendiyse true döner.
  static Future<bool> degistir(Favori f) async {
    final vardi = varMi(f.mekan.id);
    liste.value = vardi
        ? liste.value.where((x) => x.mekan.id != f.mekan.id).toList()
        : [f, ...liste.value];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_anahtar, [
      for (final x in liste.value) jsonEncode(favoriJson(x)),
    ]);
    return !vardi;
  }
}
