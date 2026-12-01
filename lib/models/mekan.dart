/// Sağlık, Ulaşım ve Kültür & Etkinlik bölümlerinde listelenen
/// erişilebilir bir yeri (hastane, durak, etkinlik vb.) temsil eder.
class Mekan {
  final String id;
  final String ad;
  final String tur; // Filtre çiplerinde kullanılan kategori, ör. "Hastane"
  final String adres;
  final double mesafeKm;
  final double puan;
  final String bilgi; // Kısa ek bilgi, ör. çalışma saati, sefer sıklığı, tarih
  final String aciklama;
  final String? telefon;
  final List<String> ozellikler; // Erişilebilirlik özellikleri

  const Mekan({
    required this.id,
    required this.ad,
    required this.tur,
    required this.adres,
    required this.mesafeKm,
    required this.puan,
    required this.bilgi,
    required this.aciklama,
    this.telefon,
    required this.ozellikler,
  });
}
