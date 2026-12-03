import '../data/turkce.dart';

/// Tekerlekli sandalye ile erişim durumu (OpenStreetMap "wheelchair" etiketi).
enum Erisim { uygun, kismen, uygunDegil, bilinmiyor }

/// Bir hizmet bölümünde listelenen yer (hastane, istasyon, müze vb.).
/// Veriler OpenStreetMap ve Overture Maps'ten alınır (bkz. tool/VERI_KAYNAKLARI.md).
class Mekan {
  final String id;
  final String ad;
  final String tur; // ör. "Hastane", "Eczane", "Metro İstasyonu"
  final String adres;
  final String? ilce;
  final String? saat;
  final String? telefon;
  final String? web;
  final Erisim erisim;
  final bool? engelliTuvaleti;
  final double lat;
  final double lon;
  final List<String> ozellikler;

  Mekan({
    required this.id,
    required this.ad,
    required this.tur,
    required this.adres,
    this.ilce,
    this.saat,
    this.telefon,
    this.web,
    this.erisim = Erisim.bilinmiyor,
    this.engelliTuvaleti,
    required this.lat,
    required this.lon,
    this.ozellikler = const [],
  });

  /// Arama için sadeleştirilmiş ad, tür, adres ve ilçe.
  late final String arama = aramaMetni('$ad $tur $adres ${ilce ?? ''}');

  /// OpenStreetMap saat biçimini (ör. "Mo-Sa 09:00-19:00") Türkçeleştirir.
  String? get saatTr {
    if (saat == null) return null;
    if (saat!.trim() == '24/7') return '7/24 açık';
    const gunler = {
      'Mo': 'Pzt', 'Tu': 'Sal', 'We': 'Çar', 'Th': 'Per',
      'Fr': 'Cum', 'Sa': 'Cmt', 'Su': 'Paz', 'PH': 'Resmî tatil',
    };
    return saat!
        .replaceAllMapped(RegExp(r'\b(Mo|Tu|We|Th|Fr|Sa|Su|PH)\b'),
            (m) => gunler[m[1]]!)
        .replaceAll(RegExp(r'\boff\b'), 'kapalı')
        .replaceAll(';', ' ·');
  }

  /// Engelliler için ayrılmış yeri olduğu bilinen otopark.
  bool get engelliOtoparki => tur == 'Engelli Otoparkı';

  bool get erisilebilir => erisim == Erisim.uygun || erisim == Erisim.kismen;

  Map<String, dynamic> toJson() => {
        'i': id,
        'a': ad,
        't': tur,
        if (adres.isNotEmpty) 'r': adres,
        'c': ?ilce,
        's': ?saat,
        'p': ?telefon,
        'w': ?web,
        'e': ?switch (erisim) {
          Erisim.uygun => 'y',
          Erisim.kismen => 'l',
          Erisim.uygunDegil => 'n',
          Erisim.bilinmiyor => null,
        },
        'tw': ?switch (engelliTuvaleti) {
          true => 'y',
          false => 'n',
          null => null,
        },
        'la': lat,
        'lo': lon,
        if (ozellikler.isNotEmpty) 'o': ozellikler,
      };

  factory Mekan.fromJson(Map<String, dynamic> j) => Mekan(
        id: j['i'] as String,
        ad: j['a'] as String,
        tur: j['t'] as String,
        adres: (j['r'] as String?) ?? '',
        ilce: j['c'] as String?,
        saat: j['s'] as String?,
        telefon: j['p'] as String?,
        web: j['w'] as String?,
        erisim: switch (j['e']) {
          'y' => Erisim.uygun,
          'l' => Erisim.kismen,
          'n' => Erisim.uygunDegil,
          _ => Erisim.bilinmiyor,
        },
        engelliTuvaleti: switch (j['tw']) {
          'y' => true,
          'n' => false,
          _ => null,
        },
        lat: (j['la'] as num).toDouble(),
        lon: (j['lo'] as num).toDouble(),
        ozellikler: ((j['o'] as List?) ?? const []).cast<String>(),
      );
}
