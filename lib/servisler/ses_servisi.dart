import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Metinleri cihazın kendi Türkçe sesiyle okur; internete bir şey göndermez.
class SesServisi {
  SesServisi._();

  static FlutterTts? _tts;

  /// Okunmakta olan metin; sessizken null.
  static final ValueNotifier<String?> okunan = ValueNotifier(null);

  static Future<FlutterTts> _hazirla() async {
    if (_tts != null) return _tts!;
    final tts = FlutterTts();
    void bitti() => okunan.value = null;
    tts.setCompletionHandler(bitti);
    tts.setCancelHandler(bitti);
    tts.setErrorHandler((_) => bitti());
    await tts.setLanguage('tr-TR');
    await tts.setSpeechRate(kIsWeb ? 0.9 : 0.45);
    return _tts = tts;
  }

  /// Metni okur; aynı metin zaten okunuyorsa susturur.
  /// Cihaz seslendirmeyi desteklemiyorsa false döner.
  static Future<bool> okuVeyaDur(String metin) async {
    final ayniydi = okunan.value == metin;
    try {
      final tts = await _hazirla();
      if (okunan.value != null) await tts.stop();
      if (ayniydi) {
        okunan.value = null;
        return true;
      }
      okunan.value = metin;
      await tts.speak(metin);
      return true;
    } catch (_) {
      okunan.value = null;
      return false;
    }
  }

  static Future<void> dur() async {
    if (okunan.value == null) return;
    okunan.value = null;
    try {
      await _tts?.stop();
    } catch (_) {}
  }
}
