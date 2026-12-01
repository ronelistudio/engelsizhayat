import '../models/mekan.dart';

/// Demo amaçlı örnek veriler. İleride gerçek bir API'den çekilecek.

const List<Mekan> ornekSaglikYerleri = [
  Mekan(
    id: 's1',
    ad: 'Ataşehir Devlet Hastanesi',
    tur: 'Hastane',
    adres: 'Barbaros Mah. Sağlık Cad. No:12, Ataşehir / İstanbul',
    mesafeKm: 1.8,
    puan: 7.9,
    bilgi: '7/24 acil servis',
    aciklama:
        'Tüm katlara asansörle erişim, engelli bireyler için öncelikli kayıt '
        'bankosu ve tekerlekli sandalye ödünç verme noktası bulunur.',
    telefon: '0216 000 00 01',
    ozellikler: [
      'Rampa giriş',
      'Engelli tuvaleti',
      'Öncelikli sıra',
      'Tekerlekli sandalye ödünç',
      'Sesli yönlendirme',
    ],
  ),
  Mekan(
    id: 's2',
    ad: 'Kadıköy Fizik Tedavi Merkezi',
    tur: 'Fizik Tedavi',
    adres: 'Caferağa Mah. Moda Cad. No:45, Kadıköy / İstanbul',
    mesafeKm: 4.6,
    puan: 8.6,
    bilgi: '08:30 – 18:00',
    aciklama:
        'Ortopedik ve nörolojik rehabilitasyon hizmetleri. Havuz terapisi '
        'alanına lift ile erişim sağlanır.',
    telefon: '0216 000 00 02',
    ozellikler: ['Geniş kapılar', 'Asansör', 'Havuz lifti', 'Engelli otoparkı'],
  ),
  Mekan(
    id: 's3',
    ad: 'Ümraniye Aile Sağlığı Merkezi',
    tur: 'Aile Hekimi',
    adres: 'Atatürk Mah. Sağlık Sok. No:3, Ümraniye / İstanbul',
    mesafeKm: 3.2,
    puan: 7.1,
    bilgi: '08:00 – 17:00',
    aciklama:
        'Zemin katta muayene odası bulunur. İşaret dili bilen personelle '
        'randevu alınabilir.',
    telefon: '0216 000 00 03',
    ozellikler: ['Zemin kat muayene', 'İşaret dili desteği', 'Rampa giriş'],
  ),
  Mekan(
    id: 's4',
    ad: 'Merkez Eczanesi',
    tur: 'Eczane',
    adres: 'Barbaros Mah. Halk Cad. No:8, Ataşehir / İstanbul',
    mesafeKm: 0.9,
    puan: 8.2,
    bilgi: '09:00 – 21:00',
    aciklama:
        'Basamaksız giriş ve alçaltılmış servis bankosu. İlaçlar istenirse '
        'araca kadar getirilir.',
    telefon: '0216 000 00 04',
    ozellikler: ['Basamaksız giriş', 'Alçak banko', 'Araca teslim'],
  ),
  Mekan(
    id: 's5',
    ad: 'Görme Engelliler Göz Kliniği',
    tur: 'Hastane',
    adres: 'Kozyatağı Mah. Değirmen Sok. No:20, Kadıköy / İstanbul',
    mesafeKm: 5.4,
    puan: 8.9,
    bilgi: '09:00 – 19:00',
    aciklama:
        'Hissedilebilir yüzeyler, Braille tabelalar ve sesli sıra çağırma '
        'sistemi ile görme engelli hastalara uygun düzenlenmiştir.',
    telefon: '0216 000 00 05',
    ozellikler: ['Hissedilebilir yüzey', 'Braille tabela', 'Sesli sıra sistemi'],
  ),
];

const List<Mekan> ornekUlasimHatlari = [
  Mekan(
    id: 'u1',
    ad: 'M4 Kadıköy – Sabiha Gökçen Metrosu',
    tur: 'Metro',
    adres: 'En yakın durak: Ataşehir İstasyonu',
    mesafeKm: 0.7,
    puan: 8.8,
    bilgi: 'Her 5 dakikada bir',
    aciklama:
        'Tüm istasyonlarda asansör ve hissedilebilir yüzey bulunur. '
        'Peron ile vagon arası düz geçişlidir.',
    ozellikler: ['Asansör', 'Hissedilebilir yüzey', 'Sesli anons', 'Düz biniş'],
  ),
  Mekan(
    id: 'u2',
    ad: '19F Ataşehir – Kadıköy',
    tur: 'Otobüs',
    adres: 'En yakın durak: Ataşehir Bulvarı',
    mesafeKm: 0.3,
    puan: 7.2,
    bilgi: 'Her 12 dakikada bir',
    aciklama:
        'Alçak tabanlı otobüslerle işletilir. Tekerlekli sandalye için '
        'açılır rampa ve sabitleme alanı vardır.',
    ozellikler: ['Alçak taban', 'Açılır rampa', 'Sandalye sabitleme alanı'],
  ),
  Mekan(
    id: 'u3',
    ad: 'Kadıköy – Karaköy Vapuru',
    tur: 'Deniz',
    adres: 'İskele: Kadıköy İskelesi',
    mesafeKm: 4.9,
    puan: 7.6,
    bilgi: 'Her 20 dakikada bir',
    aciklama:
        'İskeleye rampayla erişim sağlanır. Görevliler biniş ve inişte '
        'yardımcı olur.',
    ozellikler: ['Rampa', 'Görevli yardımı', 'Engelli oturma alanı'],
  ),
  Mekan(
    id: 'u4',
    ad: 'Marmaray Söğütlüçeşme İstasyonu',
    tur: 'Metro',
    adres: 'Söğütlüçeşme, Kadıköy / İstanbul',
    mesafeKm: 5.1,
    puan: 8.4,
    bilgi: 'Her 8 dakikada bir',
    aciklama:
        'Engelli bireyler için ücretsiz geçiş turnikesi ve tüm katlara '
        'asansör bulunur.',
    ozellikler: ['Asansör', 'Geniş turnike', 'Sesli anons'],
  ),
  Mekan(
    id: 'u5',
    ad: 'Engelli Servis Aracı (Belediye)',
    tur: 'Servis',
    adres: 'Randevu ile kapıdan alım',
    mesafeKm: 0,
    puan: 9.1,
    bilgi: 'Randevulu, ücretsiz',
    aciklama:
        'Belediyenin rampalı engelli servis aracı, en az bir gün önceden '
        'randevu alınarak hastane ve resmi kurum ziyaretleri için kullanılabilir.',
    telefon: '153',
    ozellikler: ['Rampalı araç', 'Kapıdan alım', 'Refakatçi hakkı'],
  ),
];

const List<Mekan> ornekEtkinlikler = [
  Mekan(
    id: 'k1',
    ad: 'Sesli Betimlemeli Film Gösterimi',
    tur: 'Sinema',
    adres: 'Kadıköy Belediyesi Kültür Merkezi',
    mesafeKm: 4.4,
    puan: 9.0,
    bilgi: 'Her Cumartesi 14:00',
    aciklama:
        'Görme engelli izleyiciler için sesli betimleme, işitme engelli '
        'izleyiciler için altyazılı gösterim. Giriş ücretsizdir.',
    ozellikler: ['Sesli betimleme', 'Altyazı', 'Tekerlekli sandalye alanı'],
  ),
  Mekan(
    id: 'k2',
    ad: 'Dokunsal Sanat Sergisi',
    tur: 'Müze',
    adres: 'Ataşehir Sanat Galerisi',
    mesafeKm: 1.5,
    puan: 8.7,
    bilgi: '10:00 – 18:00 (Pazartesi kapalı)',
    aciklama:
        'Eserlere dokunarak deneyimlenebilen sergi. Braille açıklamalar ve '
        'sesli rehber mevcuttur.',
    ozellikler: ['Dokunulabilir eserler', 'Braille açıklama', 'Sesli rehber'],
  ),
  Mekan(
    id: 'k3',
    ad: 'İşaret Dili Tercümanlı Tiyatro',
    tur: 'Tiyatro',
    adres: 'Caddebostan Kültür Merkezi',
    mesafeKm: 6.2,
    puan: 8.3,
    bilgi: 'Ayın son Cuması 20:00',
    aciklama:
        'Oyun boyunca sahne kenarında işaret dili tercümanı bulunur. Ön '
        'sıralar engelli seyircilere ayrılmıştır.',
    ozellikler: ['İşaret dili', 'Ayrılmış koltuk', 'Rampa giriş'],
  ),
  Mekan(
    id: 'k4',
    ad: 'Engelsiz Park Yürüyüşü',
    tur: 'Açık Hava',
    adres: 'Ataşehir Millet Bahçesi',
    mesafeKm: 2.1,
    puan: 8.0,
    bilgi: 'Pazar 10:00',
    aciklama:
        'Düz ve geniş yürüyüş yollarında rehber eşliğinde grup yürüyüşü. '
        'Tekerlekli sandalye kullanıcıları için uygun parkur.',
    ozellikler: ['Düz parkur', 'Rehber eşliği', 'Engelli tuvaleti'],
  ),
];
