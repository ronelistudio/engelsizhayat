import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Uygulama genelinde erişilebilirlik tercihlerini tutar ve cihaza kaydeder.
///
/// - `fontOlcegi`: metin ölçeği (0.85 – 1.6 arası)
/// - `yuksekKontrast`: siyah zemin, açık renkli metin
/// - `griTon`: sayfayı gri tonlamaya çevirir (renk körlüğü olan kullanıcılar
///   için renk yerine şekil ve metne odaklanmak)
/// - `altiCiziliBaglantilar`: metin düğmelerinin altını çizer
class ErisilebilirlikAyarlari extends ChangeNotifier {
  double fontOlcegi = 1.0;
  bool yuksekKontrast = false;
  bool griTon = false;
  bool altiCiziliBaglantilar = false;

  static const _anahtar = 'erisilebilirlik';

  /// Kayıtlı tercihleri okur.
  Future<void> yukle() async {
    final l = (await SharedPreferences.getInstance()).getStringList(_anahtar);
    if (l == null || l.length != 4) return;
    fontOlcegi = (double.tryParse(l[0]) ?? 1).clamp(_min, _max);
    yuksekKontrast = l[1] == '1';
    griTon = l[2] == '1';
    altiCiziliBaglantilar = l[3] == '1';
    super.notifyListeners();
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
    SharedPreferences.getInstance().then((p) => p.setStringList(_anahtar, [
          '$fontOlcegi',
          yuksekKontrast ? '1' : '0',
          griTon ? '1' : '0',
          altiCiziliBaglantilar ? '1' : '0',
        ]));
  }

  static const _adim = 0.15;
  static const _min = 0.85;
  static const _max = 1.6;

  void fontBuyut() {
    fontOlcegi = (fontOlcegi + _adim).clamp(_min, _max);
    notifyListeners();
  }

  void fontKucult() {
    fontOlcegi = (fontOlcegi - _adim).clamp(_min, _max);
    notifyListeners();
  }

  void fontOlcegiSifirla() {
    fontOlcegi = 1.0;
    notifyListeners();
  }

  void yuksekKontrastDegistir() {
    yuksekKontrast = !yuksekKontrast;
    notifyListeners();
  }

  void griTonDegistir() {
    griTon = !griTon;
    notifyListeners();
  }

  void altiCiziliBaglantilarDegistir() {
    altiCiziliBaglantilar = !altiCiziliBaglantilar;
    notifyListeners();
  }
}

/// Alt ağaca erişilebilirlik ayarlarını taşıyan inherited widget.
class ErisilebilirlikKapsam extends InheritedNotifier<ErisilebilirlikAyarlari> {
  const ErisilebilirlikKapsam({
    super.key,
    required ErisilebilirlikAyarlari ayarlar,
    required super.child,
  }) : super(notifier: ayarlar);

  static ErisilebilirlikAyarlari of(BuildContext context) {
    final kapsam =
        context.dependOnInheritedWidgetOfExactType<ErisilebilirlikKapsam>();
    assert(kapsam != null, 'ErisilebilirlikKapsam bulunamadı');
    return kapsam!.notifier!;
  }
}
