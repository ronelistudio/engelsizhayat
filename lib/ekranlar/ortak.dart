import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../servisler/ses_servisi.dart';

/// Ekranın altında kısa bilgi gösterir.
void bildir(BuildContext context, String mesaj) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      content: Text(mesaj),
    ));
}

/// Telefon, mesaj veya web bağlantısını ilgili uygulamada açar.
Future<void> baglantiAc(BuildContext context, Uri uri) async {
  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!ok && context.mounted) bildir(context, 'Bağlantı açılamadı.');
}

Uri telefonUri(String numara) =>
    Uri.parse('tel:${numara.replaceAll(RegExp(r'[^0-9+]'), '')}');

/// Panoya kopyalar; tarayıcı izin vermezse bunu söyler.
Future<void> kopyala(
    BuildContext context, String metin, String basariMesaji) async {
  var ok = true;
  try {
    await Clipboard.setData(ClipboardData(text: metin));
  } catch (_) {
    ok = false;
  }
  if (context.mounted) bildir(context, ok ? basariMesaji : 'Kopyalanamadı.');
}

/// Cihazın paylaşma menüsünü açar; yoksa metni panoya kopyalar.
Future<void> paylas(BuildContext context, String metin) async {
  try {
    final kutu = context.findRenderObject() as RenderBox?;
    final sonuc = await SharePlus.instance.share(ShareParams(
      text: metin,
      // iPad'de paylaşma penceresinin açılacağı yer
      sharePositionOrigin:
          kutu == null ? null : kutu.localToGlobal(Offset.zero) & kutu.size,
      mailToFallbackEnabled: false,
    ));
    if (sonuc.status != ShareResultStatus.unavailable) return;
  } catch (_) {}
  if (context.mounted) await kopyala(context, metin, 'Metin kopyalandı.');
}

/// Verilen metni okutan / susturan düğme.
class SesDugmesi extends StatelessWidget {
  final String metin;
  final Color? renk;

  /// true ise yazılı geniş düğme, değilse yalnızca simge.
  final bool genis;

  const SesDugmesi(this.metin, {super.key, this.renk, this.genis = false});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String?>(
        valueListenable: SesServisi.okunan,
        builder: (context, okunan, _) {
          final okunuyor = okunan == metin;
          final ikon = Icon(okunuyor ? Icons.stop_circle : Icons.volume_up);
          final yazi = okunuyor ? 'Durdur' : 'Sesli oku';
          Future<void> bas() async {
            final ok = await SesServisi.okuVeyaDur(metin);
            if (!ok && context.mounted) {
              bildir(context, 'Bu cihazda seslendirme kullanılamıyor.');
            }
          }

          return genis
              ? OutlinedButton.icon(
                  onPressed: bas,
                  style: OutlinedButton.styleFrom(
                      foregroundColor: renk,
                      minimumSize: const Size.fromHeight(50)),
                  icon: ikon,
                  label: Text(yazi),
                )
              : IconButton(
                  tooltip: yazi, color: renk, onPressed: bas, icon: ikon);
        },
      );
}
