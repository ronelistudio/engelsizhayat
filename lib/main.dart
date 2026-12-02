import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;

import 'ekranlar/giris_ekrani.dart';
import 'erisilebilirlik/erisilebilirlik.dart';
import 'erisilebilirlik/erisilebilirlik_araci.dart';
import 'servisler/acil_servisi.dart';
import 'servisler/favori_servisi.dart';
import 'servisler/kart_servisi.dart';
import 'servisler/not_servisi.dart';
import 'servisler/sehir_servisi.dart';
import 'servisler/ses_servisi.dart';
import 'tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SehirServisi.yukle();
  await FavoriServisi.yukle();
  await NotServisi.yukle();
  await AcilServisi.yukle();
  await KartServisi.yukle();
  final ayarlar = ErisilebilirlikAyarlari();
  await ayarlar.yukle();
  runApp(EngelsizYasamApp(ayarlar: ayarlar));
}

/// Sayfadan çıkınca sesli okumayı susturur.
class _SesGozcusu extends NavigatorObserver {
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      SesServisi.dur();
}

class EngelsizYasamApp extends StatefulWidget {
  final ErisilebilirlikAyarlari? ayarlar;

  const EngelsizYasamApp({super.key, this.ayarlar});

  @override
  State<EngelsizYasamApp> createState() => _EngelsizYasamAppState();
}

class _EngelsizYasamAppState extends State<EngelsizYasamApp> {
  final _sesGozcusu = _SesGozcusu();
  final _aracAnahtari = GlobalKey();
  late final ErisilebilirlikAyarlari _ayar =
      widget.ayarlar ?? ErisilebilirlikAyarlari();

  @override
  void initState() {
    super.initState();
    _ayar.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _ayar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema =
        acikTema(altiCiziliBaglantilar: _ayar.altiCiziliBaglantilar);

    return ErisilebilirlikKapsam(
      ayarlar: _ayar,
      child: MaterialApp(
        title: 'Engelsiz Yaşam',
        debugShowCheckedModeBanner: false,
        locale: const Locale('tr'),
        supportedLocales: const [Locale('tr'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: tema,
        // Erişilebilirlik katmanı: yazı ölçeği + gri tonlama + yüksek kontrast + araç çubuğu
        builder: (context, child) {
          final mq = MediaQuery.of(context);
          Widget sayfa = MediaQuery(
            data: mq.copyWith(
              // Telefonun yazı boyutu ile buradaki ayar birlikte uygulanır.
              textScaler: TextScaler.linear(
                  (mq.textScaler.scale(16) / 16 * _ayar.fontOlcegi)
                      .clamp(0.85, 2.0)),
            ),
            child: child ?? const SizedBox(),
          );
          if (_ayar.griTon) {
            sayfa = ColorFiltered(
              colorFilter: const ColorFilter.matrix(griTonMatrisi),
              child: sayfa,
            );
          }
          final ekran = Stack(
            children: [
              sayfa,
              ErisilebilirlikAraci(key: _aracAnahtari),
            ],
          );
          return _ayar.yuksekKontrast
              ? ColorFiltered(
                  colorFilter: ColorFilter.matrix(yuksekKontrastMatrisi),
                  child: ekran,
                )
              : ekran;
        },
        navigatorObservers: [_sesGozcusu],
        home: const GirisEkrani(),
      ),
    );
  }
}
