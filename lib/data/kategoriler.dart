import 'package:material_ui/material_ui.dart';

/// Şehir verilerindeki hizmet kategorileri. [kod], `assets/veri/<il>.json`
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
    aciklama: 'Tekerlekli sandalyeyle girilebilen restoran ve kafeler',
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
    aciklama: 'Oteller ve erişilebilirlik bilgileri',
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
    aciklama: 'Erişilebilir parklar ve yürüyüş alanları',
    ikon: Icons.park_outlined,
    renk: Color(0xFF2E7D32),
  ),
  Kategori(
    kod: 'otopark',
    baslik: 'Engelli Park Yerleri',
    aciklama: 'Haritada işaretli engelli park alanları',
    ikon: Icons.local_parking,
    renk: Color(0xFF00695C),
  ),
];

Kategori kategori(String kod) => kategoriler.firstWhere((k) => k.kod == kod);
