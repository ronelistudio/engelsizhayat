import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Kullanıcının kendi yazdığı iletişim kartları. Yalnızca bu cihazda saklanır.
class KartServisi {
  KartServisi._();

  static const _anahtar = 'iletisim_kartlari';
  static final ValueNotifier<List<String>> liste = ValueNotifier(const []);

  static Future<void> yukle() async {
    final prefs = await SharedPreferences.getInstance();
    liste.value = prefs.getStringList(_anahtar) ?? const [];
  }

  static Future<void> ekle(String metin) =>
      _yaz([metin, ...liste.value.where((m) => m != metin)]);

  static Future<void> sil(String metin) =>
      _yaz(liste.value.where((m) => m != metin).toList());

  static Future<void> _yaz(List<String> yeni) async {
    liste.value = yeni;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_anahtar, yeni);
  }
}
