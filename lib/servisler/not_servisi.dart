import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/mekan.dart';
import 'favori_servisi.dart';

/// Kullanıcının bir yer için kendi gözlemi.
typedef YerNotu = ({Favori yer, Erisim erisim, String metin});

/// Kişisel erişim notları. Yalnızca bu cihazda saklanır.
class NotServisi {
  NotServisi._();

  static const _anahtar = 'erisim_notlari';
  static final ValueNotifier<List<YerNotu>> liste = ValueNotifier(const []);

  static Future<void> yukle() async {
    final prefs = await SharedPreferences.getInstance();
    final sonuc = <YerNotu>[];
    for (final s in prefs.getStringList(_anahtar) ?? const <String>[]) {
      try {
        final j = jsonDecode(s) as Map<String, dynamic>;
        sonuc.add((
          yer: favoriCoz(j),
          erisim: Erisim.values.byName(j['e'] as String),
          metin: j['n'] as String,
        ));
      } catch (_) {
        // Okunamayan kayıt atlanır.
      }
    }
    liste.value = sonuc;
  }

  static YerNotu? bul(String id) =>
      liste.value.where((n) => n.yer.mekan.id == id).firstOrNull;

  /// Notu kaydeder; aynı yerin eski notunun yerine geçer.
  static Future<void> kaydet(YerNotu n) => _yaz([
        n,
        ...liste.value.where((x) => x.yer.mekan.id != n.yer.mekan.id),
      ]);

  static Future<void> sil(String id) =>
      _yaz(liste.value.where((x) => x.yer.mekan.id != id).toList());

  static Future<void> _yaz(List<YerNotu> yeni) async {
    liste.value = yeni;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_anahtar, [
      for (final n in yeni)
        jsonEncode({
          ...favoriJson(n.yer),
          'e': n.erisim.name,
          'n': n.metin,
        }),
    ]);
  }
}
