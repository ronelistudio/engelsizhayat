import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Telefonda indirilen il dosyalarını saklar (internetsiz kullanım için).
Future<File> _dosya(String ad) async {
  final klasor = await getApplicationSupportDirectory();
  return File('${klasor.path}/veri/$ad');
}

Future<({String metin, DateTime tarih})?> depoOku(String ad) async {
  try {
    final f = await _dosya(ad);
    if (!await f.exists()) return null;
    return (metin: await f.readAsString(), tarih: await f.lastModified());
  } catch (_) {
    return null;
  }
}

Future<void> depoYaz(String ad, String metin) async {
  try {
    final f = await _dosya(ad);
    await f.parent.create(recursive: true);
    // Yarım kalan yazma eski dosyayı bozmasın diye önce geçici dosyaya yazılır.
    final gecici = File('${f.path}.gecici');
    await gecici.writeAsString(metin, flush: true);
    await gecici.rename(f.path);
  } catch (_) {
    // Saklanamazsa uygulama çevrimiçi çalışmaya devam eder.
  }
}
