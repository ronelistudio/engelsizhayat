import 'package:material_ui/material_ui.dart';

/// Şehir verilerindeki hizmet kategorileri. [kod], `web/veri/<il>.json`
/// içindeki anahtarla aynıdır.
class Kategori {
  final String kod;
  final String baslik;
  final String aciklama;
  final IconData ikon;
  final Color renk;

  const Kategori({
    required this.kod,
    required this.baslik,
    required this.aciklama,
    required this.ikon,
    required this.renk,
  });
}

const kategoriler = [
  Kategori(
    kod: 'otopark',
    baslik: 'Otopark',
    aciklama: 'Açık, kapalı ve yol kenarı otoparklar; engelli yeri olanlar üstte',
    ikon: Icons.local_parking,
    renk: Color(0xFF00695C),
  ),
  Kategori(
    kod: 'saglik',
    baslik: 'Sağlık',
    aciklama: 'Hastane, sağlık merkezi, eczane ve fizik tedavi',
    ikon: Icons.local_hospital_outlined,
    renk: Color(0xFF1565C0),
  ),
  Kategori(
    kod: 'ulasim',
    baslik: 'Ulaşım',
    aciklama: 'Metro, tren, tramvay, otogar, iskele ve havalimanı',
    ikon: Icons.directions_bus_outlined,
    renk: Color(0xFFE65100),
  ),
  Kategori(
    kod: 'kultur',
    baslik: 'Kültür & Etkinlik',
    aciklama: 'Müze, tiyatro, sinema, kütüphane ve kültür merkezi',
    ikon: Icons.theater_comedy_outlined,
    renk: Color(0xFF6A1B9A),
  ),
  Kategori(
    kod: 'kamu',
    baslik: 'Kamu & Sosyal Hizmet',
    aciklama: 'Belediye, PTT, emniyet, adliye ve sosyal hizmetler',
    ikon: Icons.account_balance_outlined,
    renk: Color(0xFF37474F),
  ),
  Kategori(
    kod: 'yeme',
    baslik: 'Yeme & İçme',
    aciklama: 'Restoran, kafe ve pastaneler; erişilebilir olanlar üstte',
    ikon: Icons.restaurant_outlined,
    renk: Color(0xFFC62828),
  ),
  Kategori(
    kod: 'alisveris',
    baslik: 'Alışveriş',
    aciklama: 'AVM, market ve mağazalar',
    ikon: Icons.shopping_bag_outlined,
    renk: Color(0xFFAD1457),
  ),
  Kategori(
    kod: 'konaklama',
    baslik: 'Konaklama',
    aciklama: 'Otel, pansiyon ve misafirhaneler',
    ikon: Icons.hotel_outlined,
    renk: Color(0xFF4E342E),
  ),
  Kategori(
    kod: 'tuvalet',
    baslik: 'Engelli Tuvaleti',
    aciklama: 'Tekerlekli sandalyeye uygun umumi tuvaletler',
    ikon: Icons.wc_outlined,
    renk: Color(0xFF00838F),
  ),
  Kategori(
    kod: 'park',
    baslik: 'Park & Doğa',
    aciklama: 'Parklar, millî parklar ve mesire alanları',
    ikon: Icons.park_outlined,
    renk: Color(0xFF2E7D32),
  ),
];

Kategori kategori(String kod) => kategoriler.firstWhere((k) => k.kod == kod);
