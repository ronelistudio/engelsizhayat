import 'turkce.dart';

/// Haklarım rehberindeki bir hak veya hizmet.
///
/// Metinler Aile ve Sosyal Hizmetler Bakanlığının sayfalarından ve "Engelli
/// Bireylere Yönelik Hizmetlerimiz" rehberinden özetlenmiştir. Her yıl değişen
/// tutarlar bilerek yazılmamıştır.
class Hak {
  final String baslik;
  final String grup;
  final String ozet;
  final List<String> kosullar;
  final String basvuru;
  final String kaynak;

  const Hak({
    required this.baslik,
    required this.grup,
    required this.ozet,
    required this.kosullar,
    required this.basvuru,
    required this.kaynak,
  });

  String get arama => aramaMetni('$baslik $grup $ozet ${kosullar.join(' ')}');

  /// Sesli okuma ve paylaşma için düz metin.
  String get metin => '$baslik. $ozet '
      'Koşullar: ${kosullar.join(' ')} '
      'Nereye başvurulur? $basvuru';
}

/// Metinlerin kaynak sayfalarla karşılaştırıldığı tarih.
const haklarTarihi = '2 Aralık 2026';

const hakGruplari = [
  'İlk adım', 'Maddi destek', 'Ulaşım', 'Vergi', 'İş', 'Eğitim', 'Bakım',
  'Yaşam',
];

const _sss =
    'https://aile.gov.tr/sss/engelli-ve-yasli-hizmetleri-genel-mudurlugu';
const _rehber =
    'https://www.aile.gov.tr/media/278422/hizmet_rehber_engelli_hizmetleri.pdf';

const haklar = <Hak>[
  // ── İlk adım ──
  Hak(
    baslik: 'Engelli sağlık kurulu raporu',
    grup: 'İlk adım',
    ozet: 'Hakların çoğu için önce bu rapor gerekir. Yetişkinler için rapora '
        'ESKR, 18 yaş altı için ÇÖZGER denir.',
    kosullar: [
      'Yetişkinlerde başvuruyu kişi veya vasisi yapar.',
      'Çocuklarda bakım veren kişi, ÇÖZGER vermeye yetkili hastaneye '
          'dilekçeyle başvurur.',
      'Rapora itiraz süresi, raporu aldığınız veya e-Devlet\'te gördüğünüz '
          'tarihten itibaren 30 gündür. İtiraz İl Sağlık Müdürlüğüne yapılır.',
    ],
    basvuru: 'Sağlık Bakanlığının yetkilendirdiği hastaneler. Liste Bakanlığın '
        'internet sitesindedir.',
    kaynak: '$_sss/engelliler-icin-saglik-kurulu-raporlari/',
  ),
  Hak(
    baslik: 'Engelli kimlik kartı',
    grup: 'İlk adım',
    ozet: 'Ücretsiz ulaşım, müze ve indirim gibi haklarda gösterilen karttır.',
    kosullar: [
      'Sağlık kurulu raporunda en az %40 engel oranı.',
      '18 yaş altında raporda özel gereksinim ifadelerinden birinin bulunması.',
      'Şahsen başvuruda 2 fotoğraf, kimlik fotokopisi ve raporun aslı veya '
          'onaylı örneği istenir. e-Devlet başvurusunda belge istenmez.',
    ],
    basvuru: 'e-Devlet, Aile ve Sosyal Hizmetler İl Müdürlüğü veya Sosyal '
        'Hizmet Merkezi.',
    kaynak: '$_sss/engelliler-icin-kimlik-karti/',
  ),

  // ── Maddi destek ──
  Hak(
    baslik: 'Engelli aylığı',
    grup: 'Maddi destek',
    ozet: 'Sosyal güvencesi olmayan ve geliri düşük engellilere bağlanan '
        'aylıktır (2022 sayılı Kanun).',
    kosullar: [
      '18 yaş üstünde en az %40 engel oranı; 18 yaş altında raporda özel '
          'gereksinim ifadesi.',
      'Hanede kişi başına düşen gelirin net asgari ücretin üçte birini '
          'geçmemesi.',
      'SSK, Bağ-Kur veya Emekli Sandığı kapsamında olmamak.',
    ],
    basvuru: 'Bulunduğunuz ilçedeki Sosyal Yardımlaşma ve Dayanışma Vakfı. '
        'Başvurunuzun durumunu Alo 144\'ten sorabilirsiniz.',
    kaynak: '$_sss/sosyal-yardimlar/',
  ),
  Hak(
    baslik: 'Evde bakım yardımı',
    grup: 'Maddi destek',
    ozet: 'Bakıma ihtiyacı olan engelliye evde bakan aile üyesine veya yakınına '
        'her ay ödenen destektir.',
    kosullar: [
      'Yetişkinlerde raporda "ağır engelli" veya "tam bağımlı" ifadesi.',
      '18 yaş altında "Çok İleri Düzeyde", "Belirgin" veya "Özel Koşul" '
          'gereksinimi ifadelerinden biri.',
      'Hanede kişi başına düşen aylık gelirin net asgari ücretin üçte '
          'ikisinden az olması.',
      'Bakım heyetinin, kişinin başkasının yardımı olmadan yaşayamayacağını '
          'belirlemesi.',
    ],
    basvuru: 'Engellinin oturduğu ildeki Aile ve Sosyal Hizmetler İl Müdürlüğü '
        'veya Sosyal Hizmet Merkezi.',
    kaynak: '$_sss/evde-bakim-yardimi-ve-gunduz-hizmetleri/',
  ),
  Hak(
    baslik: 'Evde tıbbi cihaz kullananlara elektrik desteği',
    grup: 'Maddi destek',
    ozet: 'Evinde cihaza bağlı yaşayan hastaların elektrik giderine destek '
        'verilir.',
    kosullar: [
      'Cihaz kullanımının raporla belgelenmesi.',
      'Bazı yardımları alanlar kapsam dışında kalabilir; başvuruda sorun.',
    ],
    basvuru: 'Sosyal Yardımlaşma ve Dayanışma Vakfı.',
    kaynak: '$_sss/sosyal-yardimlar/',
  ),

  // ── Ulaşım ──
  Hak(
    baslik: 'Şehir içi ücretsiz ulaşım',
    grup: 'Ulaşım',
    ozet: 'Belediye otobüsü, metro, tramvay, Marmaray ve şehir içi deniz '
        'hatları ücretsizdir.',
    kosullar: [
      'En az %40 engel oranı.',
      'Raporunda "ağır engelli" ifadesi olanların bir refakatçisi de '
          'ücretsiz biner.',
    ],
    basvuru: 'Bulunduğunuz yerin belediyesi.',
    kaynak: _rehber,
  ),
  Hak(
    baslik: 'Tren yolculuğu',
    grup: 'Ulaşım',
    ozet: 'TCDD\'nin Yüksek Hızlı Tren dâhil koltuklu seferleri engelli kimlik '
        'kartı olanlara ücretsizdir.',
    kosullar: [
      'Engelli kimlik kartı.',
      'Yer ayırtma ve refakatçi koşullarını bilet alırken TCDD\'ye sorun.',
    ],
    basvuru: 'TCDD Taşımacılık gişeleri ve bilet kanalları.',
    kaynak: '$_sss/engelliler-icin-kimlik-karti/',
  ),
  Hak(
    baslik: 'Uçak bileti indirimi',
    grup: 'Ulaşım',
    ozet: 'THY ve AJet yurt içi uçuşlarda %20, yurt dışı uçuşlarda %25 indirim '
        'uygular.',
    kosullar: [
      'Engelli kimlik kartı.',
      'Refakatçi bulundurma hakkı olanların refakatçisi de yararlanır.',
    ],
    basvuru: 'THY (0850 333 08 49) ve AJet (0850 333 25 38) çağrı merkezleri '
        'veya satış ofisleri.',
    kaynak: _rehber,
  ),
  Hak(
    baslik: 'Şehirler arası otobüs indirimi',
    grup: 'Ulaşım',
    ozet: 'Şehirler arası otobüs biletlerinde %30 indirim vardır.',
    kosullar: [
      'Engelli kimlik kartı.',
      'İndirimli koltuk sayısı sınırlıdır; erken bilet almanız iyi olur.',
      'Refakatçiye indirim yapılmaz.',
    ],
    basvuru: 'Otobüs firması.',
    kaynak: '$_sss/engelliler-icin-kimlik-karti/',
  ),
  Hak(
    baslik: 'Engelli park kartı',
    grup: 'Ulaşım',
    ozet: 'Aracınızla engelli park yerlerini kullanmanızı sağlar.',
    kosullar: [
      'Kart, engelli kişinin adına kayıtlı araç için verilir.',
    ],
    basvuru: 'Trafik denetleme birimleri.',
    kaynak: '$_sss/engelliler-icin-motorlu-tasit-aliminda-sunulan-hizmet-ve-'
        'muafiyetler/',
  ),

  // ── Vergi ──
  Hak(
    baslik: 'ÖTV\'siz araç alma',
    grup: 'Vergi',
    ozet: 'Koşulları sağlayanlar 10 yılda bir kez ÖTV ödemeden sıfır araç '
        'alabilir.',
    kosullar: [
      'Yetişkinlerde %90 ve üzeri engel oranı; 18 yaş altında "Özel Koşul '
          'Gereksinimi Vardır" ifadesi.',
      '%90\'ın altında, raporunda yalnızca özel tertibatlı taşıt kullanması '
          'gerektiği yazan ve aracında tadilat yaptıranlar.',
      'Ortopedik engeli %40 ve üzeri olup sürücü belgesi alamayanlar için de '
          'düzenleme vardır.',
      'Araç fiyatı için her yıl değişen bir üst sınır uygulanır. Araç '
          'seçmeden önce güncel sınırı ve yerlilik koşulunu sorun.',
    ],
    basvuru: 'Gelir İdaresi Başkanlığı ve vergi daireleri.',
    kaynak: '$_sss/engelliler-icin-motorlu-tasit-aliminda-sunulan-hizmet-ve-'
        'muafiyetler/',
  ),
  Hak(
    baslik: 'Motorlu taşıtlar vergisi muafiyeti',
    grup: 'Vergi',
    ozet: 'Koşulları sağlayan araçlar için MTV ödenmez.',
    kosullar: [
      '%90 ve üzeri engel oranında, kişinin adına kayıtlı araç.',
      '%90\'ın altında, kişinin durumuna uygun hâle getirilmiş özel tertibatlı '
          'araç.',
    ],
    basvuru: 'Sağlık kurulu raporuyla vergi dairesi.',
    kaynak: _rehber,
  ),
  Hak(
    baslik: 'Gelir vergisi indirimi',
    grup: 'Vergi',
    ozet: 'Çalışan engellilerin veya bakmakla yükümlü olduğu engelli bulunan '
        'çalışanların gelir vergisi azalır.',
    kosullar: [
      'Ücretli çalışanlar, serbest meslek sahipleri ve basit usulde '
          'vergilendirilen terzi, tamirci gibi esnaf yararlanabilir.',
      'Çalışanlardan kimlik örneği ve iş yerinden alınan çalışma belgesi '
          'istenir.',
    ],
    basvuru: 'İllerde Defterdarlık, ilçelerde Vergi Dairesi veya Mal Müdürlüğü.',
    kaynak: '$_sss/gelir-vergisi-indirimi/',
  ),
  Hak(
    baslik: 'Emlak vergisi muafiyeti',
    grup: 'Vergi',
    ozet: 'Tek evi olan engelliler emlak vergisi ödemez.',
    kosullar: [
      'Tek konut sahibi olmak.',
      'Konutun 200 metrekareden küçük olması.',
    ],
    basvuru: 'Evin bulunduğu yerin belediyesi.',
    kaynak: _rehber,
  ),

  // ── İş ──
  Hak(
    baslik: 'EKPSS ile kamuda çalışma',
    grup: 'İş',
    ozet: 'Kamu kurumlarında memur kadrolarının %3\'ü engellilere ayrılır. '
        'Yerleştirme EKPSS sınavı veya kurayla yapılır.',
    kosullar: [
      'Yetişkinlerde en az %40 engel oranı.',
      'Ortaöğretim, ön lisans ve lisans mezunları sınava; ilkokul, ortaokul ve '
          'özel eğitim okulu mezunları kuraya başvurur.',
      'Sınav iki yılda bir yapılır, sonucu dört yıl geçerlidir.',
    ],
    basvuru: 'Tarihler ÖSYM ve Bakanlık sitelerinde duyurulur.',
    kaynak: _rehber,
  ),
  Hak(
    baslik: 'Özel sektörde işe yerleşme',
    grup: 'İş',
    ozet: '50 ve üzeri çalışanı olan özel iş yerleri, çalışanlarının %3\'ü '
        'oranında engelli çalıştırmak zorundadır.',
    kosullar: [
      'Kamu iş yerlerindeki işçi kadrolarında oran %4\'tür.',
    ],
    basvuru: 'İŞKUR il müdürlükleri veya iskur.gov.tr.',
    kaynak: '$_sss/ozel-sektorde-isci-olarak-istihdam/',
  ),
  Hak(
    baslik: 'Kendi işini kurma desteği',
    grup: 'İş',
    ozet: 'Kendi işini kurmak isteyen engellilerin projelerine İŞKUR maddi '
        'destek verebilir.',
    kosullar: [
      'En az %40 engel oranı.',
      'Projenin, duyurulan başvuru döneminde sunulması.',
    ],
    basvuru: 'Çalışma ve İş Kurumu (İŞKUR) İl Müdürlüğü. KOSGEB\'in '
        'girişimcilik eğitimlerini de sorabilirsiniz.',
    kaynak: _rehber,
  ),
  Hak(
    baslik: 'Erken ve malulen emeklilik',
    grup: 'İş',
    ozet: 'Engelli çalışanlar, yaşıtlarından daha erken emekli olabilir.',
    kosullar: [
      'Erken emeklilik için çalışma gücünde en az %40 kayıp.',
      'Malulen emeklilik için en az %60 kayıp ve en az 1800 prim günü.',
      'Gereken gün ve süre kişiye göre değişir; SGK\'den hesaplatın.',
    ],
    basvuru: 'Sosyal Güvenlik Kurumu (SGK).',
    kaynak: '$_sss/calisan-engellilerin-erken-emekliligi-ve-malulen-emekliligi/',
  ),

  // ── Eğitim ──
  Hak(
    baslik: 'Özel eğitim',
    grup: 'Eğitim',
    ozet: 'Özel eğitim ihtiyacı olan öğrenciler değerlendirilip uygun okula '
        'veya rehabilitasyon merkezine yönlendirilir.',
    kosullar: [
      'Ücretin devletçe belirlenen kısmını Millî Eğitim Bakanlığı karşılar.',
      'Özel eğitim öğrencilerinin okula taşınması ücretsizdir.',
      'Başvuruyu kişi, aile veya okul yapabilir.',
    ],
    basvuru: 'Oturduğunuz ilçenin Rehberlik ve Araştırma Merkezi (RAM).',
    kaynak: '$_sss/egitim/',
  ),
  Hak(
    baslik: 'Sınavlarda kolaylık',
    grup: 'Eğitim',
    ozet: 'Üniversite sınavında görme engelliler ve az görenler için 30 dakika '
        'ek süre ve gerekirse okuyucu yardımı vardır.',
    kosullar: [
      'Engel durumunuzu ve isteğinizi sınav başvurusunda bildirin.',
    ],
    basvuru: 'Sınavı yapan kurum (ÖSYM).',
    kaynak: '$_sss/egitim/',
  ),
  Hak(
    baslik: 'Açık öğretim kaydı',
    grup: 'Eğitim',
    ozet: 'Açık öğretime kaydolan engelliler kayıt ücreti ödemez.',
    kosullar: ['Engel durumunun belgelenmesi.'],
    basvuru: 'Kaydolacağınız açık öğretim kurumu.',
    kaynak: _rehber,
  ),

  // ── Bakım ──
  Hak(
    baslik: 'Gündüzlü bakım ve aktif yaşam merkezleri',
    grup: 'Bakım',
    ozet: 'Ailesiyle yaşayan engellilere gün içinde eğitim, spor ve sosyal '
        'etkinlikler sunulur. Aileye de destek verilir.',
    kosullar: [
      'Merkezin hizmet verdiği engel grubuna uygun sağlık kurulu raporu.',
      'Bulaşıcı hastalık olmadığını gösteren rapor.',
    ],
    basvuru: 'Aktif Yaşam Merkezi, Sosyal Hizmet Merkezi veya Aile ve Sosyal '
        'Hizmetler İl Müdürlüğü.',
    kaynak: _rehber,
  ),
  Hak(
    baslik: 'Geçici misafir bakımı',
    grup: 'Bakım',
    ozet: 'Aile kısa süre ayrılmak zorunda kalırsa engelli kişi, yılda 30 güne '
        'kadar resmî bakım merkezinde ücretsiz kalabilir.',
    kosullar: [
      'Ailesinde engelli birey bulunan herkes yararlanabilir.',
      'Dilekçe, sağlık kurulu raporu ve T.C. kimlik numarası istenir.',
    ],
    basvuru: 'Aile ve Sosyal Hizmetler İl Müdürlüğü, Sosyal Hizmet Merkezi '
        'veya resmî bakım merkezi.',
    kaynak: _rehber,
  ),
  Hak(
    baslik: 'Yatılı bakım',
    grup: 'Bakım',
    ozet: 'Ailesinin yanında bakılamayan engelliler resmî veya özel bakım '
        'merkezlerinde kalabilir.',
    kosullar: [
      'Günlük ihtiyaçlarını tek başına karşılayamama.',
      'Özel merkez ücretinin Bakanlıkça ödenmesi için raporda "ağır engelli" '
          'veya "tam bağımlı" ifadesi ve gelir koşulu aranır.',
    ],
    basvuru: 'Aile ve Sosyal Hizmetler İl Müdürlüğü, Sosyal Hizmet Merkezi '
        'veya e-Devlet.',
    kaynak: _rehber,
  ),

  // ── Yaşam ──
  Hak(
    baslik: 'Müze, ören yeri ve millî parklar',
    grup: 'Yaşam',
    ozet: 'Müzelere, ören yerlerine, millî parklara ve tabiat parklarına giriş '
        'ücretsizdir. Devlet tiyatroları da ücretsizdir.',
    kosullar: ['Engelli kimlik kartı.'],
    basvuru: 'Girişte kartınızı gösterin.',
    kaynak: _rehber,
  ),
  Hak(
    baslik: 'TOKİ konut kontenjanı',
    grup: 'Yaşam',
    ozet: 'TOKİ projelerinde konutların %5\'i engellilere ayrılır. Hak sahipleri '
        'kurayla belirlenir.',
    kosullar: ['Yetişkinlerde en az %40 engel oranı.'],
    basvuru: 'Proje duyurularında belirtilen yerler. Duyuruları TOKİ\'den '
        'izleyin.',
    kaynak: '$_sss/engelliler-icin-kimlik-karti/',
  ),
  Hak(
    baslik: 'Cep telefonu tarifeleri',
    grup: 'Yaşam',
    ozet: 'Operatörlerin engellilere özel tarifeleri vardır.',
    kosullar: ['Koşullar ve indirim oranı operatöre göre değişir.'],
    basvuru: 'Kendi operatörünüz.',
    kaynak: _rehber,
  ),
  Hak(
    baslik: 'Araç ve gereçlerde KDV muafiyeti',
    grup: 'Yaşam',
    ozet: 'Engellilerin eğitimi, işi ve günlük yaşamı için özel üretilmiş araç '
        've gereçlerde KDV alınmaz.',
    kosullar: [
      'Ürünün engellilerin kullanımı için özel üretilmiş olması.',
    ],
    basvuru: 'Satın almadan önce satıcıya ve vergi dairesine sorun.',
    kaynak: '$_sss/engellilere-saglanan-diger-indirim-ve-muafiyetler/',
  ),
  Hak(
    baslik: 'Apartmanda rampa ve asansör isteme',
    grup: 'Yaşam',
    ozet: 'Oturduğunuz binada erişiminizi sağlayacak değişikliği kat '
        'maliklerinden isteyebilirsiniz.',
    kosullar: [
      'İstek reddedilirse veya üç ay içinde yanıtlanmazsa kat maliki, '
          'belediyeden ya da il özel idaresinden komisyon kurulmasını ister.',
      'Bu yolla yapılan değişikliğin masrafı başvurana aittir.',
    ],
    basvuru: 'Önce apartman yönetimi, sonra binanın bulunduğu yerin belediyesi '
        'veya il özel idaresi.',
    kaynak: _rehber,
  ),
];
