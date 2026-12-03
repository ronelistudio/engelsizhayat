// Bütün otoparkları birleştirip web/veri/<plaka>.json dosyalarının "otopark"
// bölümünü yeniden yazar; diğer bölümlere dokunmaz.
//
// Önce:      tool/overture_birlestir.mjs, tool/otopark_cek.mjs
// Kullanım:  node tool/otopark_birlestir.mjs
//
// Kaynak sırası (aynı otoparkta öndeki kalır): belediye listeleri, OpenStreetMap,
// Overture işletme kayıtları. Herkese açık olmayanlar (özel, site, personel) alınmaz.
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const KOK = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
const ARAC = process.env.DUCKDB_KLASORU || path.join(KOK, '..', 'araclar', 'duckdb');
const { DuckDBInstance } = createRequire(path.join(ARAC, 'package.json'))('@duckdb/node-api');
const c = await (await DuckDBInstance.create(':memory:')).connect();
const q = async (s) => (await c.runAndReadAll(s)).getRowObjectsJson();
const dosya = (ad) => `'${path.join(ARAC, ad).replace(/\\/g, '/').replace(/'/g, "''")}'`;

const kucuk = (s) => s.toLocaleLowerCase('tr');
const sade = (s) => kucuk(s || '').replace(/ı/g, 'i').normalize('NFD')
  .replace(/[\u0300-\u036f]/g, '').replace(/[^a-z0-9]+/g, ' ').trim();
const basHarf = (s) => kucuk(s).replace(/(^|[\s(/&.\-])(\p{L})/gu, (_, a, b) => a + b.toLocaleUpperCase('tr'));
const duzelt = (s) => {
  s = s.replace(/\s+/g, ' ').trim();
  const harf = s.replace(/[^\p{L}]/gu, '');
  const bozuk = (harf.length > 6 && harf === harf.toLocaleUpperCase('tr')) || /\p{Ll}[İÇĞÖŞÜ]|[ÇĞİÖŞÜ]\p{Lu}\p{Ll}/u.test(s);
  s = bozuk ? basHarf(s) : s;
  return s.replace(/\b[İIiı]spark\b/giu, 'İSPARK').replace(/(^|\s)[İiIı]spark(?=\s|$)/giu, '$1İSPARK');
};
const yuvarla = (x) => +(+x).toFixed(5);
const mt = (a, b) => Math.hypot((a.la - b.la) * 111320, (a.lo - b.lo) * 111320 * Math.cos((a.la * Math.PI) / 180));
const tel = (p) => {
  let d = (p || '').replace(/\D/g, '');
  if (d.startsWith('90') && d.length === 12) d = d.slice(2);
  if (d.startsWith('0') && d.length === 11) d = d.slice(1);
  return /^[2-58]\d{9}$/.test(d) ? `+90 ${d.slice(0, 3)} ${d.slice(3, 6)} ${d.slice(6, 8)} ${d.slice(8)}` : undefined;
};

/** Yakındaki kayıtları hızlı bulmak için ızgara (hücre yaklaşık 300 m). */
class Izgara {
  constructor() { this.m = new Map(); }
  ekle(r) { const k = `${Math.floor(r.la / 0.003)},${Math.floor(r.lo / 0.003)}`; const l = this.m.get(k); if (l) l.push(r); else this.m.set(k, [r]); }
  * yakin(r, cap) {
    const a = Math.floor(r.la / 0.003), b = Math.floor(r.lo / 0.003);
    for (let i = -1; i <= 1; i++) for (let k = -1; k <= 1; k++) {
      for (const x of this.m.get(`${a + i},${b + k}`) || []) { const m = mt(x, r); if (m <= cap) yield [m, x]; }
    }
  }
}

const ACIK = new Set([undefined, 'yes', 'customers', 'permissive', 'destination', 'public', 'unknown']);
const OZEL_AD = /personel|lojman|\bsite(si| ici)?\b|yed ?di ?emin|yediemin|\btir\b|kamyon|minibus|servis arac|2 el|oto satis|galeri|kurtar|cekici|\bozel mulk|askeri|orduevi|misafirhane|ambulans|bisiklet|motosiklet/;
const TUR = {
  surface: 'Açık Otopark', rooftop: 'Açık Otopark', street_side: 'Yol Kenarı Otoparkı', lane: 'Yol Kenarı Otoparkı',
  on_kerb: 'Yol Kenarı Otoparkı', half_on_kerb: 'Yol Kenarı Otoparkı', layby: 'Yol Kenarı Otoparkı',
  underground: 'Kapalı Otopark', 'multi-storey': 'Kapalı Otopark', sheds: 'Kapalı Otopark',
};
const ENGELLI = 'Engelli Otoparkı';
const ENGELLI_AD = /engelli(ler)? (oto|park|arac)/; // "Engelliler Merkezi Önü" sayılmaz
/** Yalnızca "otopark" anlamına gelen, ayırt etmeyen adlar. */
const jeton = (s) => new Set(sade(s).split(' ').filter((x) => x && !/^(otopark\w*|oto|park\w*|parking|car|acik|kapali|katli|cok|yer|alti|zemin|zeminalti|yeralti|yol|kenari|ustu|ispark|ve|yikama|alani|yeri|belediye\w*)$/.test(x)));

// ---------- OpenStreetMap ----------
function osmKayit(s) {
  const t = Object.fromEntries((Array.isArray(s.e) ? s.e : s.e?.entries || []).map((x) => [x.key, x.value]));
  if (!ACIK.has(t.access) || /garage/.test(t.parking || '') || /^(hgv|bus|ambulance|emergency)$/.test(t.parking_space || '')) return null;
  let ad = t['name:tr'] || s.ad || '';
  if (/^[iı]\W?spark$/i.test(sade(ad)) && t.branch) ad = `${t.branch}`;
  if (!/[a-z]/.test(sade(ad)) || /^(layby|parking|free parking|car park|otopark|oto park|park|park yeri|parking lot)$/.test(sade(ad))) ad = '';
  if (OZEL_AD.test(sade(ad))) return null;
  ad = duzelt(ad);
  if (ad && !/par[kc]|parking|garaj/i.test(sade(ad))) ad += ' Otoparkı';
  if (ad && /^[a-z]?\d{0,2}$/.test(sade(ad).replace(/ otoparki$/, ''))) ad = `Otopark ${sade(ad).replace(/ otoparki$/, '').toUpperCase()}`;

  // Yerlerinin çoğu engelli görünen büyük otoparklar, yanlış girilmiş kayıtlardır
  const sayi = parseInt(t['capacity:disabled'], 10), kd = sayi >= 20 && !(sayi <= +t.capacity * 0.2) ? 0 : sayi;
  const engelli = kd > 0 || t['capacity:disabled'] === 'yes' || t.parking_space === 'disabled' || ENGELLI_AD.test(sade(ad));
  const tur = engelli ? ENGELLI : TUR[t.parking] || (t.covered === 'yes' || t.building ? 'Kapalı Otopark' : 'Otopark');
  const r = { i: s.kayit.split('@')[0], a: ad, t: tur, la: yuvarla(s.la), lo: yuvarla(s.lo) };
  if (s.ilce) r.c = s.ilce;
  const sokak = [t['addr:street'], t['addr:housenumber']].filter(Boolean).join(' No:');
  if (sokak) r.r = sokak;
  if (t.opening_hours) r.s = t.opening_hours;
  const p = tel(t.phone || t['contact:phone']); if (p) r.p = p;
  const w = t.website || t['contact:website']; if (w && /^https?:/.test(w)) r.w = w;
  const e = { yes: 'y', limited: 'l', no: 'n' }[t.wheelchair]; if (e) r.e = e;
  const o = [];
  if (kd > 0) o.push(`${kd} engelli park yeri`); else if (engelli) o.push('Engelli park yeri var');
  if (/^\d+$/.test(t.capacity || '') && +t.capacity > 1) o.push(`Toplam ${t.capacity} araçlık`);
  if (t.fee === 'no') o.push('Ücretsiz'); else if (t.fee) o.push('Ücretli');
  if (t.access === 'customers') o.push('Yalnızca müşteriler için');
  if (t.parking === 'underground') o.push('Yer altı'); else if (t.parking === 'multi-storey') o.push('Katlı');
  if (o.length) r.o = o;
  r._alan = s.en * s.boy;
  return r;
}

// ---------- Belediyeler ----------
function belediyeler() {
  const oku = (ad) => JSON.parse(fs.readFileSync(path.join(ARAC, ad), 'utf8'));
  const saat = (s) => { const t = (s || '').replace(/\s*–\s*/, '-').trim(); return /^24/.test(t) ? '24/7' : /^\d\d:\d\d-\d\d:\d\d$/.test(t) ? t : undefined; };
  const ispark = oku('ispark.json').map((x) => ({
    il: '34', i: `i${x.parkID}`, a: duzelt(x.parkName), _isletme: 'ispark',
    t: { 'KAPALI OTOPARK': 'Kapalı Otopark', 'AÇIK OTOPARK': 'Açık Otopark', 'YOL ÜSTÜ': 'Yol Kenarı Otoparkı' }[x.parkType] || 'Otopark',
    la: yuvarla(x.lat), lo: yuvarla(x.lng), c: { EYÜP: 'Eyüpsultan', KAĞITHANE: 'Kâğıthane' }[x.district] || basHarf(x.district), s: saat(x.workHours),
    o: ['İSPARK işletiyor', ...(x.capacity > 0 ? [`Toplam ${x.capacity} araçlık`] : []), ...(x.freeTime > 0 ? [`İlk ${x.freeTime} dakika ücretsiz`] : [])],
  }));
  const izelman = oku('izelman.json').map((x) => {
    const top = (d) => (d ? d.free + d.occupied : 0), kd = top(x.occupancy?.disabled), g = x.openingHours?.monday;
    const ad = x.name.replace(/^\d+ /, '').replace('Merekezi', 'Merkezi').replace('Vasif Cinar', 'Vasıf Çınar').replace('Sabanci', 'Sabancı');
    return {
      il: '35', i: `z${x.ufid}`.toLowerCase(), a: /otopark/i.test(ad) ? ad : `${ad} Otoparkı`, _isletme: 'izelman',
      t: kd ? ENGELLI : x.type === 'OnStreet' ? 'Yol Kenarı Otoparkı' : 'Otopark',
      la: yuvarla(x.lat), lo: yuvarla(x.lng), s: x.nonstop ? '24/7' : saat(g),
      o: ['İZELMAN işletiyor', ...(kd ? [`${kd} engelli park yeri`] : []), `Toplam ${top(x.occupancy?.total) + kd} araçlık`, x.isPaid ? 'Ücretli' : 'Ücretsiz'],
    };
  });
  return [...ispark, ...izelman].filter((r) => r.la && r.lo);
}

// ---------- Overture işletme kayıtları: kategori güvenilmez, adında otopark geçmeli ----------
function isletme(s) {
  const n = sade(s.ad);
  if (!/\botopark|\boto park(i|lari)?\b|\bispark\b|\bcar ?park\b|\bparking\b|\bkatli park/.test(n) || OZEL_AD.test(n)) return null;
  if (/kokorec|\batm\b|\bofis|\bsube|servis|lastik|kaporta|rent|kiralama|emlak|insaat|kafe|cafe|restoran|restaurant|bufe|durag|\bcami|market|muhendis|sistem|bariyer|otomasyon|cizgi|ltd|sanayi|lunapark|karavan|camping|kamp|karsisi|\byani\b|\bustu$|giris|cikis|daire|baskanlig|mudurlu|vale\b/.test(n)) return null;
  if (/atm|restaurant|dealer|real_estate|bank|lodging|hotel|apartment|school|cafe|coffee/.test(s.k || '')) return null;
  const r = { i: 'v' + s.id.replace(/-/g, '').slice(0, 14), a: duzelt(s.ad), la: yuvarla(s.la), lo: yuvarla(s.lo) };
  if (ENGELLI_AD.test(n)) r.o = ['Engelli park yeri var'];
  r.t = r.o ? ENGELLI : /kapali|katli|yer ?alti|zemin ?alti/.test(n) ? 'Kapalı Otopark' : /\bacik\b/.test(n) ? 'Açık Otopark' : 'Otopark';
  if (/^(oto ?park|acik otopark|kapali otopark|ucretsiz otopark|parking|car ?park)$/.test(n)) r.a = '';
  if (s.c && !/bölgesi|türkiye|turkey/i.test(s.c) && s.c.length < 30) r.c = duzelt(s.c);
  const adres = (s.r || '').replace(/\s+/g, ' ').trim();
  if (adres.length > 5 && adres.length < 90 && !/unnamed|https?:|www/i.test(adres) && /\s/.test(adres) && /\p{L}{3}/u.test(adres) && sade(adres) !== n) r.r = duzelt(adres);
  const p = tel(s.p); if (p) r.p = p;
  if (s.w && /^https?:\/\//.test(s.w) && s.w.length < 120) r.w = s.w;
  return r;
}

// Adı olmayan otoparkların yerini anlatmaya yarayan, bilinen yerler
const NIRENGI = ['kamu', 'saglik', 'kultur', 'ulasim', 'park', 'alisveris', 'konaklama'];
const nirengiMi = (k, m) => !/^(Eczane|Muayenehane|Diş Kliniği)$/.test(m.t) && m.a.length < 45 && !(k === 'park' && /^park$/i.test(m.a));

const resmi = belediyeler();
const genel = { resmi: 0, osm: 0, isletme: 0, ozel: 0, tekrar: 0, adli: 0 }; let toplam = 0;
const turler = {}, sayilar = [];
for (let n = 1; n <= 81; n++) {
  const plaka = String(n).padStart(2, '0');
  const yol = path.join(KOK, 'web', 'veri', `${plaka}.json`);
  const veri = JSON.parse(fs.readFileSync(yol, 'utf8'));
  const dizin = new Izgara(), liste = [];
  const ekle = (r, kaynak) => { r._j = jeton(r.a); dizin.ekle(r); liste.push(r); genel[kaynak]++; };
  /** Aynı otoparkın daha önce eklenmiş kaydı. */
  const es = (r, j) => {
    for (const [m, x] of dizin.yakin(r, 200)) {
      const ortak = [...j].filter((w) => x._j.has(w)).length;
      if (ortak && ortak === Math.min(j.size, x._j.size) && ortak / Math.max(j.size, x._j.size) >= 0.5) return x;
      if (r._isletme && r._isletme === x._isletme && m < 120) return x;
      // Adsız kayıt, dibindeki otoparkın parçası sayılır
      if ((!j.size || !x._j.size) && m < (r.i[0] === 'v' || /^[iz]/.test(x.i) ? 70 : 25)) return x;
    }
    return null;
  };
  for (const { il, ...r } of resmi.filter((x) => x.il === plaka)) ekle(r, 'resmi');

  const satirlar = await q(`SELECT * FROM ${dosya('otopark.parquet')} WHERE plaka='${plaka}' AND (sinif='parking' OR (sinif='parking_space' AND e['parking_space']='disabled'))`);
  const gorulen = new Set(), osm = [];
  for (const s of satirlar) {
    gorulen.add(s.kayit.split('@')[0]);
    const r = osmKayit(s);
    if (!r) { genel.ozel++; continue; }
    if (/ispark/.test(sade(`${s.ad} ${JSON.stringify(s.e)}`))) r._isletme = 'ispark';
    osm.push(r);
  }
  const osmYol = path.join(KOK, 'tool', 'osm_ham', `${plaka}.json`);
  if (fs.existsSync(osmYol)) {
    for (const r of JSON.parse(fs.readFileSync(osmYol, 'utf8')).otopark || []) if (!gorulen.has(r.i)) osm.push({ ...r, a: r.a === 'Engelli Park Yeri' ? '' : r.a, t: /\d engelli/.test(r.o) ? r.t : 'Otopark' });
  }
  // Engelli yeri olanlar, sonra adlılar, sonra büyük alanlar önce: tekrar sayılınca onlar kalır
  osm.sort((x, y) => (y.t === ENGELLI) - (x.t === ENGELLI) || !!y.a - !!x.a || (y._alan || 0) - (x._alan || 0));
  const birlestir = (r, kaynak) => {
    const x = es(r, jeton(r.a));
    if (!x) return ekle(r, kaynak);
    genel.tekrar++;
    for (const a of ['p', 'w', 'r', 'c', 's', 'e']) if (!x[a] && r[a]) x[a] = r[a];
    if (r.t === ENGELLI && x.t !== ENGELLI) { x.t = ENGELLI; x.o = [...new Set([...(x.o || []), ...r.o.filter((o) => /engelli/i.test(o))])]; }
  };
  for (const r of osm) birlestir(r, 'osm');
  for (const s of await q(`SELECT * FROM ${dosya('turkiye.parquet')} WHERE plaka='${plaka}' AND ad IS NOT NULL AND g>=0.5 AND coalesce(s,'') NOT LIKE '%closed%' AND (k='parking' OR ad ILIKE '%park%') ORDER BY g DESC, id`)) {
    const r = isletme(s); if (r) birlestir(r, 'isletme');
  }

  // Adsızlara ad, hepsine konumu anlatan adres
  const yerler = new Izgara();
  NIRENGI.forEach((k, onem) => { for (const m of veri[k] || []) if (nirengiMi(k, m)) yerler.ekle({ la: m.la, lo: m.lo, a: m.a, onem }); });
  for (const r of liste) {
    r._adli = !!r.a; if (r.a) genel.adli++;
    if (!r.a) r.a = r.t === ENGELLI ? 'Engelli Park Yeri' : r.t;
    if (!r.r) {
      let en = null;
      for (const [m, x] of yerler.yakin(r, 250)) { const puan = m + x.onem * 25; if (!en || puan < en[0]) en = [puan, x]; }
      if (en) r.r = `${en[1].a} yakını`;
    }
    if (r.c && !sade(r.r).includes(sade(r.c))) r.r = [r.r, r.c].filter(Boolean).join(', ');
    if (!r.r) delete r.r;
    turler[r.t] = (turler[r.t] || 0) + 1;
  }
  liste.sort((x, y) => y._adli - x._adli || x.a.localeCompare(y.a, 'tr') || (x.r || 'ÿ').localeCompare(y.r || 'ÿ', 'tr'));
  for (const r of liste) for (const k of Object.keys(r)) if (k[0] === '_' || r[k] === undefined) delete r[k];
  if (liste.length) veri.otopark = liste; else delete veri.otopark;
  fs.writeFileSync(yol, JSON.stringify(veri));
  toplam += liste.length; sayilar.push(`${plaka}:${liste.length}`);
}
console.log(sayilar.join(' ')); console.log(genel, turler, 'TOPLAM', toplam);
