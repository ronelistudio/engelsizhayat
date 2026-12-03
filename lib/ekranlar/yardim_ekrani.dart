import 'package:material_ui/material_ui.dart';

import 'ortak.dart';

/// Yardım & Destek: sık sorulan sorular ve iletişim bilgileri.
class YardimEkrani extends StatelessWidget {
  const YardimEkrani({super.key});

  static const _renk = Color(0xFF00695C);

  static const _sorular = [
    (
      soru: 'Engelli park yeri rezervasyonu nasıl yapılır?',
      cevap: 'Rezervasyon şimdilik deneme amaçlıdır ve gerçek bir yer ayırmaz. '
          'Otopark listesinin sonundaki "Rezervasyonu deneyin" kartına dokunun, '
          'bir otopark, tarih ve saat seçin. Deneme rezervasyonunuz '
          'Rezervasyonlarım sekmesinde görünür.',
    ),
    (
      soru: 'Otopark listesinde neler var?',
      cevap: 'Seçtiğiniz ildeki, açık haritalarda ve belediye verilerinde '
          'kayıtlı otoparklar. Siteye veya personele özel olanlar alınmaz. '
          'Engelli yeri olduğu bilinenler en üsttedir. Diğerlerinde engelli '
          'yeri bilgisi girilmemiştir; bu, engelli yeri olmadığı anlamına '
          'gelmez.',
    ),
    (
      soru: 'Rezervasyonumu nasıl iptal ederim?',
      cevap: 'Rezervasyonlarım sekmesinde ilgili rezervasyonun yanındaki '
          'iptal düğmesine dokunmanız yeterlidir.',
    ),
    (
      soru: 'Karekod tarama ne işe yarar?',
      cevap: 'Otopark girişlerindeki Engelsiz Yaşam karekodunu taradığınızda '
          'o otoparkın bilgileri doğrudan açılır. Alt çubuktaki karekod '
          'düğmesini kullanın.',
    ),
    (
      soru: 'Şehrimi nasıl değiştiririm?',
      cevap: 'Profil sekmesindeki "Şehrim" bölümünden veya Ana Menü\'deki '
          'şehir kartından ilinizi seçin. Tüm hizmetler seçtiğiniz ile göre '
          'listelenir.',
    ),
    (
      soru: 'Yerlerin bilgileri nereden geliyor?',
      cevap: 'Hastane, istasyon, müze gibi yerlerin bilgileri '
          'OpenStreetMap, Overture Maps ve belediye açık verilerinden alınır. Bilgiler '
          'eksik veya eski olabilir. "Erişim bilgisi yok" yazan yerlere '
          'gitmeden önce arayıp sormanızı öneririz.',
    ),
    (
      soru: 'Favorilerim ve konumum kimseyle paylaşılıyor mu?',
      cevap: 'Hayır. Favorileriniz yalnızca bu cihazda saklanır. Konumunuz '
          'yalnızca "Yakınımdakiler"e dokunduğunuzda, yerleri uzaklığa göre '
          'sıralamak için kullanılır ve kaydedilmez. Haritayı açtığınızda '
          'baktığınız bölgenin görüntüleri OpenStreetMap sunucularından iner.',
    ),
    (
      soru: 'Acil bilgilerim ve notlarım nerede saklanıyor?',
      cevap: 'Acil bilgi kartınız, yer notlarınız ve kendi iletişim '
          'kartlarınız yalnızca bu cihazda saklanır. Konum mesajını siz '
          '"gönder"e basmadan uygulama kimseye göndermez. Uygulamayı '
          'silerseniz veya tarayıcı verilerini temizlerseniz bu bilgiler de '
          'silinir.',
    ),
    (
      soru: 'İletişim kartları ne işe yarar?',
      cevap: 'Konuşmadan derdinizi anlatmanız içindir. Seçtiğiniz cümle ekranı '
          'dolduran yazıyla açılır; karşınızdakine gösterebilir veya telefona '
          'okutabilirsiniz. Kendi cümlelerinizi de ekleyebilirsiniz.',
    ),
    (
      soru: 'Uygulama internetsiz çalışır mı?',
      cevap: 'Telefonda, bir kez açtığınız şehrin yerleri cihazınıza iner ve '
          'sonra internetsiz de görüntülenir. Yeni bir şehir seçerken ve '
          'haritayı kullanırken internet gerekir.',
    ),
    (
      soru: 'Engelli Araç Kartı bilgilerim nerede saklanıyor?',
      cevap: 'Araç kartı bilgileriniz yalnızca kendi cihazınızda saklanır, '
          'herhangi bir sunucuya gönderilmez.',
    ),
    (
      soru: 'Yazı boyutunu veya kontrastı nasıl değiştiririm?',
      cevap: 'Ekranın köşesindeki erişilebilirlik düğmesine dokunarak yazı '
          'boyutu, yüksek kontrast ve diğer ayarları değiştirebilirsiniz.',
    ),
    (
      soru: 'Listelenen yerlerin bilgileri yanlışsa ne yapmalıyım?',
      cevap: 'Aşağıdaki e-posta adresine yerin adını ve hatayı yazmanız '
          'yeterli. Bilgileri en kısa sürede güncelleriz.',
    ),
  ];

  static const _iletisim = [
    (ikon: Icons.email_outlined, baslik: 'E-posta', deger: 'destek@engelsizyasam.app'),
    (ikon: Icons.phone_outlined, baslik: 'Destek hattı', deger: '0850 000 00 00'),
    (ikon: Icons.support_agent, baslik: 'Alo 183 Sosyal Destek', deger: '183'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F7),
      appBar: AppBar(
        title: const Text('Yardım & Destek'),
        backgroundColor: _renk,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Sık sorulan sorular',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (final s in _sorular)
                      ExpansionTile(
                        leading:
                            const Icon(Icons.help_outline, color: _renk),
                        title: Text(s.soru,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        childrenPadding:
                            const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        expandedAlignment: Alignment.centerLeft,
                        children: [
                          Text(s.cevap,
                              style: const TextStyle(height: 1.4)),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text('Bize ulaşın',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    for (final i in _iletisim)
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFFE0F2F1),
                          child: Icon(i.ikon, color: _renk),
                        ),
                        title: Text(i.baslik),
                        subtitle: Text(i.deger),
                        trailing: IconButton(
                          tooltip: '${i.baslik} bilgisini kopyala',
                          icon: const Icon(Icons.copy),
                          onPressed: () => kopyala(
                              context, i.deger, '${i.deger} kopyalandı.'),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Acil durumlarda 112\'yi arayın.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.red.shade800, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
