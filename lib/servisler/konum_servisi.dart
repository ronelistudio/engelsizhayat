import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Konum alınamadığında kullanıcıya gösterilecek açıklama.
class KonumHatasi implements Exception {
  final String mesaj;
  const KonumHatasi(this.mesaj);
}

/// Konumu yalnızca istendiğinde okur; hiçbir yere kaydetmez veya göndermez.
Future<LatLng> konumAl() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const KonumHatasi('Cihazınızın konum özelliği kapalı. Açıp yeniden deneyin.');
    }
    var izin = await Geolocator.checkPermission();
    if (izin == LocationPermission.denied) {
      izin = await Geolocator.requestPermission();
    }
    if (izin == LocationPermission.denied ||
        izin == LocationPermission.deniedForever) {
      throw const KonumHatasi(
          'Konum izni verilmedi. Ayarlardan izin verirseniz yakınınızdaki yerleri gösterebiliriz.');
    }
    final p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
    return LatLng(p.latitude, p.longitude);
  } on KonumHatasi {
    rethrow;
  } catch (_) {
    throw const KonumHatasi('Konumunuz alınamadı. Lütfen yeniden deneyin.');
  }
}

double uzaklikMetre(LatLng a, double lat, double lon) =>
    Geolocator.distanceBetween(a.latitude, a.longitude, lat, lon);

/// 850 → "850 m", 2340 → "2,3 km", 41200 → "41 km"
String uzaklikMetni(double metre) {
  if (metre < 995) return '${(metre / 10).round() * 10} m';
  final km = metre / 1000;
  return '${km < 10 ? km.toStringAsFixed(1).replaceAll('.', ',') : km.round()} km';
}
