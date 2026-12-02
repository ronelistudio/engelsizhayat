// OpenStreetMap'ten (Overpass API) 81 il için erişilebilirlik odaklı yer
// verilerini çeker ve tool/osm_ham/<plaka>.json dosyalarına yazar.
// Uygulamadaki web/veri dosyalarını tool/overture_birlestir.mjs üretir.
//
// Kullanım:  node tool/osm_veri_cek.mjs            (eksik illeri çeker)
//            node tool/osm_veri_cek.mjs 34 06      (yalnızca bu illeri yeniden çeker)
//
// Veriler © OpenStreetMap katkıda bulunanlar, ODbL lisansı.

import fs from 'node:fs';
import https from 'node:https';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const KOK = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
const CIKTI = path.join(KOK, 'tool', 'osm_ham');
const SUNUCULAR = [
  'https://overpass-api.de/api/interpreter',
  'https://overpass.private.coffee/api/interpreter',
  'https://maps.mail.ru/osm/tools/overpass/api/interpreter',
];
const KATEGORI_SINIRI = 400; // Her il ve kategori için en fazla kayıt

// Büyük şehirler önce çekilir.
const ONCELIKLI = ['34', '06', '35', '16', '07', '01', '42', '27', '33', '41', '21', '38', '55', '26', '61', '20'];
const ILLER = [...new Set([
  ...ONCELIKLI,
  ...Array.from({ length: 81 }, (_, i) => String(i + 1).padStart(2, '0')),
])];

const WS = '[wheelchair~"^(yes|limited)$"]';
// Sunucuyu yormamak için her il birkaç küçük sorguyla çekilir.
const GRUPLAR = [
  `nwr[amenity~"^(hospital|clinic|doctors|dentist|pharmacy)$"](area.a);
   nwr[healthcare~"^(physiotherapist|rehabilitation)$"](area.a);`,
  `nwr[public_transport=station](area.a);
   nwr[railway~"^(station|halt)$"](area.a);
   nwr[amenity~"^(bus_station|ferry_terminal)$"](area.a);
   nwr[aeroway=aerodrome][iata](area.a);`,
  `nwr[tourism~"^(museum|gallery)$"](area.a);
   nwr[amenity~"^(theatre|cinema|arts_centre|library|community_centre)$"](area.a);
   nwr[amenity~"^(townhall|police|post_office|courthouse|social_facility)$"](area.a);
   nwr[office=government](area.a);`,
  `nwr[amenity~"^(restaurant|cafe|fast_food)$"]${WS}(area.a);
   nwr[shop~"^(mall|department_store)$"](area.a);
   nwr[tourism=hotel](area.a);
   nwr[amenity=toilets]${WS}(area.a);
   nwr[amenity=parking]["capacity:disabled"](area.a);
   nwr[amenity=parking_space][parking_space=disabled](area.a);
   nwr[leisure=park]${WS}(area.a);`,
  `nwr[shop=supermarket](area.a);`,
];

function sorgu(plaka, grup) {
  return `[out:json][timeout:240];
area["ISO3166-2"="TR-${plaka}"][admin_level=4]->.a;
(${grup});
out center tags;`;
}

// fetch() 300 sn'de başlık zaman aşımı verdiği için doğrudan https kullanılır.
function postIstek(url, govde) {
  return new Promise((coz, reddet) => {
    const istek = https.request(url, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'User-Agent': 'engelsiz-yasam-veri/1.0',
      },
      timeout: 400_000,
    }, (yanit) => {
      const parcalar = [];
      yanit.on('data', (p) => parcalar.push(p));
      yanit.on('end', () => coz({ durum: yanit.statusCode, metin: Buffer.concat(parcalar).toString('utf8') }));
    });
    istek.on('timeout', () => istek.destroy(new Error('zaman aşımı')));
    istek.on('error', reddet);
    istek.end(govde);
  });
}

// Etiketlerden kategori ve Türkçe tür adını bulur.
function sinifla(t) {
  const a = t.amenity, h = t.healthcare;
  const saglik = {
    hospital: 'Hastane', clinic: 'Sağlık Merkezi', doctors: 'Muayenehane',
    dentist: 'Diş Kliniği', pharmacy: 'Eczane',
  };
  if (saglik[a]) return ['saglik', saglik[a]];
  if (h === 'physiotherapist') return ['saglik', 'Fizik Tedavi'];
  if (h === 'rehabilitation') return ['saglik', 'Rehabilitasyon Merkezi'];

  if (t.aeroway === 'aerodrome') return ['ulasim', 'Havalimanı'];
  if (a === 'bus_station') return ['ulasim', 'Otogar / Terminal'];
  if (a === 'ferry_terminal') return ['ulasim', 'İskele'];
  if (t.public_transport === 'station' || t.railway === 'station' || t.railway === 'halt') {
    if (t.station === 'subway' || t.subway === 'yes') return ['ulasim', 'Metro İstasyonu'];
    if (t.station === 'light_rail' || t.light_rail === 'yes') return ['ulasim', 'Hafif Raylı İstasyonu'];
    if (t.tram === 'yes' || t.railway === 'tram_stop') return ['ulasim', 'Tramvay Durağı'];
    if (t.aerialway === 'yes' || t.aerialway === 'station') return ['ulasim', 'Teleferik'];
    if (t.ferry === 'yes') return ['ulasim', 'İskele'];
    if (t.bus === 'yes') return ['ulasim', 'Otogar / Terminal'];
    if (t.railway || t.train === 'yes') return ['ulasim', 'Tren İstasyonu'];
    return ['ulasim', 'İstasyon'];
  }

  const kultur = {
    theatre: 'Tiyatro', cinema: 'Sinema', arts_centre: 'Kültür Merkezi',
    library: 'Kütüphane', community_centre: 'Kültür Merkezi',
  };
  if (t.tourism === 'museum') return ['kultur', 'Müze'];
  if (t.tourism === 'gallery') return ['kultur', 'Sanat Galerisi'];
  if (kultur[a]) return ['kultur', kultur[a]];

  const kamu = {
    townhall: 'Belediye', police: 'Emniyet', post_office: 'PTT',
    courthouse: 'Adliye', social_facility: 'Sosyal Hizmet',
  };
  if (kamu[a]) return ['kamu', kamu[a]];
  if (t.office === 'government') return ['kamu', 'Kamu Kurumu'];

  const yeme = { restaurant: 'Restoran', cafe: 'Kafe', fast_food: 'Hızlı Yemek' };
  if (yeme[a]) return ['yeme', yeme[a]];

  const alis = { mall: 'AVM', supermarket: 'Market', department_store: 'Mağaza' };
  if (alis[t.shop]) return ['alisveris', alis[t.shop]];

  if (t.tourism === 'hotel') return ['konaklama', 'Otel'];
  if (a === 'toilets') return ['tuvalet', 'Engelli Tuvaleti'];
  if (a === 'parking' || a === 'parking_space') return ['otopark', 'Engelli Otoparkı'];
  if (t.leisure === 'park') return ['park', 'Park'];
  return null;
}

const VARSAYILAN_AD = {
  tuvalet: 'Engelli Tuvaleti', otopark: 'Engelli Park Yeri', park: 'Park',
};

function ozellikler(t) {
  const o = [];
  if (t.wheelchair === 'yes') o.push('Tekerlekli sandalye ile erişilebilir');
  if (t.wheelchair === 'limited') o.push('Kısmen erişilebilir');
  if (t['toilets:wheelchair'] === 'yes') o.push('Engelli tuvaleti');
  const kd = parseInt(t['capacity:disabled'], 10);
  if (kd > 0) o.push(`${kd} engelli park yeri`);
  if (t.capacity && t.amenity === 'parking') o.push(`Toplam ${t.capacity} araçlık`);
  if (t.tactile_paving === 'yes') o.push('Hissedilebilir yüzey');
  if (t.ramp === 'yes' || t['ramp:wheelchair'] === 'yes') o.push('Rampa');
  if (t.elevator === 'yes' || t.lift === 'yes') o.push('Asansör');
  if (t.hearing_loop === 'yes' || t.induction_loop === 'yes') o.push('İşitme döngüsü');
  if (t.emergency === 'yes') o.push('Acil servis');
  if (t.fee === 'no') o.push('Ücretsiz');
  if (t.changing_table === 'yes') o.push('Bebek bakım alanı');
  if (t.wheelchair === 'no') o.push('Tekerlekli sandalye için uygun değil');
  const aciklama = t['wheelchair:description:tr'] || t['wheelchair:description'];
  if (aciklama) o.push(aciklama);
  return o;
}

function kayit(el, kategori, tur) {
  const t = el.tags;
  const la = el.lat ?? el.center?.lat;
  const lo = el.lon ?? el.center?.lon;
  if (la == null || lo == null) return null;
  const ad = t['name:tr'] || t.name || t.brand || VARSAYILAN_AD[kategori];
  if (!ad) return null;

  const sokak = [t['addr:street'], t['addr:housenumber']].filter(Boolean).join(' No:');
  const ilce = t['addr:district'] || t['addr:city'] || undefined;
  const adres = [sokak, t['addr:neighbourhood'] || t['addr:suburb'], ilce]
    .filter(Boolean).join(', ');

  const r = {
    i: el.type[0] + el.id,
    a: ad,
    t: tur,
    la: Math.round(la * 1e6) / 1e6,
    lo: Math.round(lo * 1e6) / 1e6,
  };
  if (adres) r.r = adres;
  if (ilce) r.c = ilce;
  if (t.opening_hours) r.s = t.opening_hours;
  const tel = t.phone || t['contact:phone'];
  if (tel) r.p = tel.split(';')[0].trim();
  const web = t.website || t['contact:website'];
  if (web) r.w = web;
  const e = { yes: 'y', limited: 'l', no: 'n' }[t.wheelchair];
  if (e) r.e = e;
  const tw = { yes: 'y', no: 'n' }[t['toilets:wheelchair']];
  if (tw) r.tw = tw;
  const o = ozellikler(t);
  if (o.length) r.o = o;
  return r;
}

// Önce erişilebilirlik bilgisi olanlar, sonra ayrıntısı çok olanlar.
function oncelik(r) {
  return ({ y: 0, l: 1, n: 3 }[r.e] ?? 2) * 10 - (r.o?.length ?? 0) - (r.r ? 1 : 0);
}

let sunucuSirasi = 0;

async function grupCek(plaka, grup) {
  const govde = 'data=' + encodeURIComponent(sorgu(plaka, grup));
  let bosGoruldu = false;
  for (let deneme = 0; deneme < 25; deneme++) {
    const url = SUNUCULAR[sunucuSirasi % SUNUCULAR.length];
    try {
      const { durum, metin } = await postIstek(url, govde);
      if (durum !== 200 || !metin.startsWith('{')) {
        throw new Error(`${durum} ${metin.replace(/\s+/g, ' ').slice(0, 80)}`);
      }
      const json = JSON.parse(metin);
      if (json.remark && /error|timed out|memory/i.test(json.remark)) {
        throw new Error(json.remark.slice(0, 120));
      }
      // Bazı yedek sunucular eksik veriyle boş dönebiliyor:
      // boş sonucu bir kez başka sunucuda doğrula.
      if (!json.elements.length && !bosGoruldu) {
        bosGoruldu = true;
        throw new Error('boş sonuç, başka sunucuda doğrulanıyor');
      }
      return json.elements;
    } catch (h) {
      console.log(`  [${plaka}] ${new URL(url).host} hata: ${h.message}`);
      sunucuSirasi++; // sonraki denemede başka sunucu
      await new Promise((r) => setTimeout(r, Math.min(10_000 * (deneme + 1), 120_000)));
    }
  }
  throw new Error(`${plaka} çekilemedi`);
}

async function cek(plaka) {
  const tumu = [];
  for (const grup of GRUPLAR) {
    tumu.push(...(await grupCek(plaka, grup)));
    await new Promise((r) => setTimeout(r, 2000));
  }
  return tumu;
}

async function main() {
  fs.mkdirSync(CIKTI, { recursive: true });
  const secilen = process.argv.slice(2);
  const liste = secilen.length ? secilen : ILLER;
  const hatalar = [];

  for (const plaka of liste) {
    const dosya = path.join(CIKTI, `${plaka}.json`);
    if (!secilen.length && fs.existsSync(dosya)) continue;
    try {
      const elemanlar = await cek(plaka);
      const gruplar = {};
      const gorulen = new Set();
      for (const el of elemanlar) {
        if (!el.tags) continue;
        const s = sinifla(el.tags);
        if (!s) continue;
        const r = kayit(el, s[0], s[1]);
        if (!r) continue;
        const anahtar = `${s[0]}|${r.a.toLowerCase()}|${r.la.toFixed(3)}|${r.lo.toFixed(3)}`;
        if (gorulen.has(anahtar)) continue; // aynı yerin tekrarları
        gorulen.add(anahtar);
        (gruplar[s[0]] ??= []).push(r);
      }
      for (const k of Object.keys(gruplar)) {
        gruplar[k] = gruplar[k]
          .sort((x, y) => oncelik(x) - oncelik(y) || x.a.localeCompare(y.a, 'tr'))
          .slice(0, KATEGORI_SINIRI)
          .sort((x, y) => x.a.localeCompare(y.a, 'tr'));
      }
      fs.writeFileSync(dosya, JSON.stringify(gruplar));
      const ozet = Object.entries(gruplar).map(([k, v]) => `${k}:${v.length}`).join(' ');
      console.log(`${plaka} tamam — ${ozet}`);
    } catch (h) {
      console.log(`${plaka} BAŞARISIZ: ${h.message}`);
      hatalar.push(plaka);
    }
    await new Promise((r) => setTimeout(r, 4000));
  }
  console.log(hatalar.length ? `Eksik kalan iller: ${hatalar.join(' ')}` : 'Tüm iller tamam.');
}

main();
