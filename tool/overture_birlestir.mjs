// Overture Maps yerlerini eler, tool/osm_ham verisiyle birleştirir ve
// uygulamanın okuduğu web/veri/<plaka>.json dosyalarını yazar.
//
// Önce:      tool/overture_cek.mjs  (Türkiye'yi turkiye.parquet'e indirir)
// Kullanım:  node tool/overture_birlestir.mjs          (81 il)
//            node tool/overture_birlestir.mjs 75 34    (yalnızca bu iller)
//
// Lisans ve kaynaklar: tool/VERI_KAYNAKLARI.md

import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const KOK = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
const ARAC = process.env.DUCKDB_KLASORU || path.join(KOK, '..', 'araclar', 'duckdb');
const { DuckDBInstance } = createRequire(path.join(ARAC, 'package.json'))('@duckdb/node-api');
const GUVEN = 0.6; // Overture güven puanı bunun altındaysa alınmaz
// Yanlış olması insanı yolda bırakacak türlerde daha yüksek güven aranır.
const GUVEN_TUR = { Hastane: 0.9, 'Otogar / Terminal': 0.75, Adliye: 0.75, Emniyet: 0.7, Belediye: 0.7 };
const SINIR = Number(process.env.SINIR || 1e6); // il + kategori başına en fazla kayıt
const KATEGORILER = ['saglik', 'ulasim', 'kultur', 'kamu', 'yeme', 'alisveris', 'konaklama', 'tuvalet', 'park', 'otopark'];

const kucuk = (s) => s.toLocaleLowerCase('tr');
const sade = (s) => kucuk(s).replace(/ı/g, 'i').normalize('NFD')
  .replace(/[\u0300-\u036f]/g, '').replace(/[^a-z0-9]+/g, ' ').trim();

// ---------- Sınıflama: kategori tek başına güvenilmez, ad da doğrulamalı ----------
function sinifla(k, t, n) {
  const v = (re) => re.test(n);
  if (!n || n.length < 3) return null;
  if (v(/\b(koyu|koy|mahallesi|apartmani|sitesi|derneg\w*|vakfi|caddesi|sokak|sokagi)$/)) return null;
  if (v(/\bkapan(di|ma|mis|ik)\w*|\btasindi|alternatif tip|hacamat|sac ekim|estetik|masaj|zayiflama|temsilcili|\bbayi|lojistik|turk ?telekom|sigorta|\bbank/)) return null;
  if (v(/veteriner|\bpet\b|\btv\b|radyo|gazete|emlak|insaat|mobilya|\boto (yikama|tamir|galeri)|kuafor|guzellik/)) return null;

  if (v(/\beczane(si)?\b/) && !v(/eczaneler|eczaci|depo/)) return ['saglik', 'Eczane'];
  if (v(/aile sagli|toplum sagli|saglik ocagi|saglik evi|\basm\b|saglikli hayat/)) return ['saglik', 'Sağlık Merkezi'];
  if (v(/rehabilitasyon/)) return ['saglik', 'Rehabilitasyon Merkezi'];
  if (v(/fizik tedavi|fizyoterapi/)) return ['saglik', 'Fizik Tedavi'];
  if (v(/\bdis (klinigi|hekimi|poliklinigi|sagligi)|\bdent\b/) || /^dent/.test(k)) {
    return v(/depo|laborat|malzeme|akademi|medikal|teknik|protez lab|ticaret|ltd/) ? null : ['saglik', 'Diş Kliniği'];
  }
  if (v(/hastane(si|leri)?\b|\bhospital\b/) && /hospital|health|clinic|medical|care|doctor/.test(k)) {
    // Hastanede OpenStreetMap esastır; buradan yalnızca kesin görünen ilçe ve özel hastaneler alınır
    // (Overture'da kapanmış, taşınmış ve bölüm/ek bina kayıtları çok).
    if (!v(/(hastanesi|hospital)$/) || v(/egitim|arastirma|numune|sehir hast|askeri|gata|mevki|yatakli|hayvan|universite|unv|fakulte|dis hastanesi|^(ozel |diger )?(hastane|devlet hastanesi|city hospital)/)) return null;
    return v(/servis|klinig|poli?ki?lini|polik|ortopedi|ortapedi|ek bina|yogun bakim|yemekhane|morg|ameliyat|heliport|insaati|santiye|eski|yani|karsisi|duragi|metro|cami|kafe|cafe|kantin|otopark|acil|bolumu|lojman|baskanlig|baskan|blok|kafeterya/) ? null : ['saglik', 'Hastane'];
  }
  if (v(/\btip merkezi|\bsaglik merkezi|poliklinik/) && /hospital|health|clinic|medical|care|doctor/.test(k)) return ['saglik', 'Sağlık Merkezi'];
  if (/clinic|doctor|outpatient|medical/.test(k) && v(/klinik|klinig|\bdr\b|doktor|muayene/)) return ['saglik', 'Muayenehane'];

  if (v(/\botogar(i)?$|otobus terminali$|sehirler ?arasi.*terminali$/) && !v(/eski|^otogar$|minibus/) && /transit|transport|travel|bus/.test(k) && !v(/taksi|kafe|cafe|bufe|otopark|yazihane|bilet|turizm|seyahat/)) return ['ulasim', 'Otogar / Terminal'];
  // Havalimanları yalnızca OpenStreetMap'ten alınır: Overture'da çok sayıda hayali konum var.

  if (v(/\bmuze(si|leri)?\b|\bmuseum\b/) && !v(/cafe|kafe|restoran|hotel|otel|magaza|mudurlu/)) return ['kultur', 'Müze'];
  if (v(/kutuphane(si)?\b/)) return ['kultur', 'Kütüphane'];
  if (v(/\bsinema(si|lari)?\b|cinemaximum|\bcineverse\b|paribu cineverse/) && /theat|cinema|movie|entertain|arts/.test(k + t)) return ['kultur', 'Sinema'];
  if (v(/\btiyatro(su|lari)?\b/) && /theat|perform|arts|entertain|event/.test(k + t)) return ['kultur', 'Tiyatro'];
  if (v(/kultur (merkezi|evi)\b|halk egitim\w* merkezi$|genclik merkezi$/) && !v(/dugun/)) return ['kultur', 'Kültür Merkezi'];

  if (/government|town_hall|police|post_office|courthouse|social_or_community|public_service/.test(k)) {
    if (v(/\bbelediye(si)?( baskanligi)?$/)) return ['kamu', 'Belediye'];
    if (v(/emniyet (mud|amir)|polis (merkezi|karakolu)|karakolu$/)) return ['kamu', 'Emniyet'];
    if (v(/^ptt\b|\bptt( subesi| merkez\w*| mudurlugu)?$/)) return ['kamu', 'PTT'];
    if (v(/adliye(si)?$|adalet sarayi$/)) return ['kamu', 'Adliye'];
    if (v(/sosyal hizmet|aile ve sosyal|bakim merkezi|huzurevi|engelsiz yasam/)) return ['kamu', 'Sosyal Hizmet'];
    if (v(/mudurlugu$|kaymakamligi$|valiligi$|muftulugu$|\bafad\b|itfaiye|il ozel idaresi|\bsgk\b|iskur/)) return ['kamu', 'Kamu Kurumu'];
    return null;
  }
  if (/senior_living|nursing/.test(k) && v(/huzurevi|bakim/)) return ['kamu', 'Sosyal Hizmet'];

  if (/^(hotel|lodging|resort|bed_and_breakfast|hostel|motel|inn)$/.test(k)) {
    if (v(/yurdu|\byurt\b|kafe|\bcafe\b|dugun/)) return null;
    if (v(/\b(otel|oteli|hotel|hotels|resort)\b/)) return ['konaklama', 'Otel'];
    if (v(/pansiyon|\bapart\b|konagi|ogretmen ?evi|bungalov|bungalow|hostel|motel|misafirhane|tatil koyu/)) return ['konaklama', 'Pansiyon / Misafirhane'];
    return null;
  }
  if (/^(park|national_park|nature_reserve|garden)$/.test(k)) {
    return v(/\bpark(i)?\b|kent ormani|piknik|mesire|milli park|botanik|millet bahcesi/) && !v(/otopark|lunapark|aquapark|cafe|kafe|otel|avm|sanayi|mudurlu|idari|cay bahcesi|residence|evleri|konut|restoran/) ? ['park', 'Park'] : null;
  }
  if (/^(restaurant|casual_eatery|fast_food_restaurant|cafe|coffee_shop|non_alcoholic_beverage_venue|bakery|dessert_shop)$/.test(k)) {
    if (v(/\b(sut|sarkuteri|market|bufe|tekel|kasap|manav|kuruyemis|ses isik|muzik|organizasyon|nargile|bar|pub|polisevi|spor|avm|catering|yemek fabrikasi|gida|ticaret|ltd|sanayi|dugun)\b/)) return null;
    if (v(/pastane|\bfirin|\bborek|unlu mamul/)) return ['yeme', 'Pastane / Fırın'];
    if (/^(cafe|coffee_shop|non_alc)/.test(k) || v(/\bcay evi|\bkahve(si)?\b|\bcoffee\b/)) return ['yeme', 'Kafe'];
    if (/^fast_food/.test(k)) return ['yeme', 'Hızlı Yemek'];
    if (/^restaurant/.test(k) || v(/lokanta|restoran|restaurant|kebap|doner|pide|lahmacun|sofra|mutfa|ocakbasi|kofte|corba|balik|burger|pizza/)) return ['yeme', 'Restoran'];
    return null;
  }
  if (/shopping_mall/.test(k)) return v(/\bavm\b|alisveris merkezi|\bmall\b|\boutlet\b/) && !v(/otopark|magaza/) ? ['alisveris', 'Çarşı / Mağaza'] : null;
  if (/grocery|supermarket|convenience_store|food_and_beverage_store|superstore/.test(k)) {
    return v(/market|\bbim\b|\ba ?101\b|^sok\b|migros|carrefour|gross/) && !v(/petrol|telefon|yapi market|hirdavat/) ? ['alisveris', 'Market'] : null;
  }
  return null;
}

// ---------- Yazım düzeltme ----------
const SOZLUK = {
  mudurlugu: 'Müdürlüğü', kaymakamligi: 'Kaymakamlığı', valiligi: 'Valiliği', muftulugu: 'Müftülüğü',
  baskanligi: 'Başkanlığı', saglik: 'Sağlık', sagligi: 'Sağlığı', egitim: 'Eğitim', ogretmenevi: 'Öğretmenevi',
  ozel: 'Özel', genclik: 'Gençlik', kultur: 'Kültür', muzesi: 'Müzesi', muze: 'Müze', kutuphanesi: 'Kütüphanesi',
  universitesi: 'Üniversitesi', klinigi: 'Kliniği', dis: 'Diş', hukumet: 'Hükümet', ilce: 'İlçe', il: 'İl',
  halk: 'Halk', isletme: 'İşletme', amirligi: 'Amirliği', sehit: 'Şehit', parki: 'Parkı', arastirma: 'Araştırma', hastaliklari: 'Hastalıkları', kadin: 'Kadın', dogum: 'Doğum', agiz: 'Ağız', poliklinigi: 'Polikliniği', cocuk: 'Çocuk', goz: 'Göz', calisma: 'Çalışma', is: 'İş',
};
const basHarf = (s) => kucuk(s).replace(/(^|[\s(/&.\-])(\p{L})/gu, (_, a, b) => a + b.toLocaleUpperCase('tr'));
const tumuBuyuk = (s) => { const h = s.replace(/[^\p{L}]/gu, ''); return h.length > 5 && h === h.toLocaleUpperCase('tr'); };
function adDuzelt(ad, resmi, yerAdlari) {
  ad = ad.replace(/\s+/g, ' ').trim();
  if (tumuBuyuk(ad)) ad = basHarf(ad);
  // "GenÇLİK", "Eczanesİ" gibi bozuk büyük harfler
  ad = ad.split(' ').map((w) => ((/^.+[İÇĞÖŞÜ]/u.test(w.replace(/^[^\p{L}]+/u, '')) || /^[ÇĞİÖŞÜ]\p{Lu}\p{Ll}/u.test(w)) && /\p{Ll}/u.test(w) ? basHarf(w) : w)).join(' ');
  if (!resmi) return ad;
  return ad.split(' ').map((w) => {
    if (!/^\p{L}+$/u.test(w)) return w;
    const s = sade(w);
    return SOZLUK[s] || (/^[A-Za-z]+$/.test(w) && s.length >= 4 && yerAdlari.get(s)) || w;
  }).join(' ');
}
function adresDuzelt(r, ilce, ad) {
  r = (r || '').replace(/["“”]/g, '').replace(/\s+/g, ' ').replace(/[,\s]+$/, '').trim();
  const kotu = r.length < 6 || r.length > 90 || !/\s/.test(r) || !/\p{L}{3}/u.test(r)
    || /@|https?:|www\.|\btel\b|telefon|hizmet ver|yakında/i.test(r) || sade(r) === sade(ad);
  if (kotu) r = '';
  if (tumuBuyuk(r)) r = basHarf(r);
  if (ilce && !sade(r).includes(sade(ilce))) r = [r, ilce].filter(Boolean).join(', ');
  return r;
}
function telDuzelt(p) {
  let d = (p || '').replace(/\D/g, '');
  if (d.startsWith('90') && d.length === 12) d = d.slice(2);
  if (d.startsWith('0') && d.length === 11) d = d.slice(1);
  return /^[2-58]\d{9}$/.test(d) ? `+90 ${d.slice(0, 3)} ${d.slice(3, 6)} ${d.slice(6, 8)} ${d.slice(8)}`
    : /^444\d{4}$/.test(d) ? `444 ${d.slice(3, 4)} ${d.slice(4)}` : undefined;
}

// ---------- Aynı yeri bulma ----------
const mt = (a, b) => Math.hypot((a.la - b.la) * 111320, (a.lo - b.lo) * 111320 * Math.cos((a.la * Math.PI) / 180));
const DOLGU = new Set(('ve t c tc ozel otel oteli hotel cafe kafe restaurant restoran restorant lokanta lokantasi market eczanesi eczane '
  + 'subesi sube il ilce merkez merkezi park parki devlet dr dt baskanligi').split(' '));
const jeton = (s) => new Set(sade(s).replace(/belediye(si)?( baskanligi)?/g, 'belediye').split(' ').filter((x) => x && !DOLGU.has(x)));
const TEK_OLAN = new Set(['Belediye', 'Emniyet', 'Adliye', 'Kamu Kurumu', 'Sosyal Hizmet', 'Hastane', 'Müze', 'Otogar / Terminal', 'Havalimanı', 'Kültür Merkezi', 'Kütüphane', 'Otel']);

class Dizin {
  constructor(zincirler) { this.z = zincirler; this.izgara = new Map(); this.adlar = new Map(); this.tel = new Map(); this.turler = new Map(); }
  _h(r) { return [Math.floor(r.la / 0.003), Math.floor(r.lo / 0.003)]; }
  ekle(r) {
    r._j = jeton(r.a);
    const it = (m, k) => { const l = m.get(k); if (l) l.push(r); else m.set(k, [r]); };
    it(this.izgara, this._h(r).join()); it(this.adlar, [...r._j].sort().join(' ') || sade(r.a));
    it(this.turler, r.t);
    if (r.p) it(this.tel, r.p.replace(/\D/g, '').slice(-10));
  }
  bul(r) {
    const j = jeton(r.a), anahtar = [...j].sort().join(' ') || sade(r.a);
    const cap = this.z.has(sade(r.a)) ? 120 : TEK_OLAN.has(r.t) ? 4000 : j.size ? 1500 : 150;
    for (const x of this.adlar.get(anahtar) || []) if (mt(x, r) < cap) return x;
    if (r.p) for (const x of this.tel.get(r.p.replace(/\D/g, '').slice(-10)) || []) if (mt(x, r) < 300) return x;
    // Yakınında aynı türden bir yer varsa büyük olasılıkla onun başka adla girilmiş kopyasıdır.
    const kopya = { 'Otogar / Terminal': 2000, Hastane: 700, Belediye: 1500, Adliye: 1500 }[r.t];
    if (kopya) for (const x of this.turler.get(r.t) || []) if (mt(x, r) < kopya) return x;
    const [a, b] = this._h(r);
    for (let i = -1; i <= 1; i++) for (let k = -1; k <= 1; k++) {
      for (const x of this.izgara.get(`${a + i},${b + k}`) || []) {
        const m = mt(x, r);
        if (m > 250) continue;
        if (!j.size || !x._j.size) continue;
        let o = 0; for (const w of j) if (x._j.has(w)) o++;
        if (o === Math.min(j.size, x._j.size) && o / Math.max(j.size, x._j.size) >= 0.5) return x;
      }
    }
    return null;
  }
}

// ---------- Adı başka ile ait kayıtlar (ör. Uşak'ta görünen "İzmir Otogar") ----------
const IL_ADLARI = [...fs.readFileSync(path.join(KOK, 'lib', 'data', 'sehirler.dart'), 'utf8').matchAll(/kod: '(\d+)', ad: '([^']+)'/g)]
  .map(([, kod, ad]) => [kod, sade(ad)]);
const ONEMLI = new Set(['Hastane', 'Otogar / Terminal', 'Adliye', 'Emniyet', 'Belediye', 'Kamu Kurumu']);
function baskaIl(ad, plaka) {
  // Adında başka ilin ilçesi geçen terminal ve hastaneler (ör. Bitlis'te "Erciş Otogarı")
  if (/otogar|terminal|hastane/.test(ad) && ad.split(' ').some((w) => w.length > 4 && baskinIl.has(w) && baskinIl.get(w) !== plaka)) return true;
  const ilk = IL_ADLARI.find(([, n]) => ad.startsWith(n + ' '));
  return !!ilk && ilk[0] !== plaka && !ad.includes(IL_ADLARI.find(([k]) => k === plaka)[1]);
}

// ---------- Ana akış ----------
const c = await (await DuckDBInstance.create(':memory:')).connect();
const q = async (s) => (await c.runAndReadAll(s)).getRowObjectsJson();
await c.run(`CREATE VIEW tr AS SELECT * FROM '${path.join(ARAC, 'turkiye.parquet').replace(/\\/g, '/').replace(/'/g, "''")}'`);

// İlçe adı -> baskın il (koordinatı yanlış zincir şubelerini ayıklamak için) ve doğru yazımı
const yerAdlari = new Map(), baskinIl = new Map(), topla = new Map();
for (const r of await q('SELECT c, plaka, count(*)::INT n FROM tr WHERE c IS NOT NULL GROUP BY 1,2')) {
  const s = sade(r.c); if (!s) continue;
  const t = topla.get(s) || { n: 0, il: {}, yaz: {} }; topla.set(s, t);
  t.n += r.n; t.il[r.plaka] = (t.il[r.plaka] || 0) + r.n; t.yaz[r.c] = (t.yaz[r.c] || 0) + r.n;
}
const enCok = (o) => Object.entries(o).sort((x, y) => y[1] - x[1])[0];
for (const [s, t] of topla) {
  if (t.n < 30) continue;
  const [il, n] = enCok(t.il); if (n / t.n > 0.9) baskinIl.set(s, il);
  const yaz = enCok(t.yaz)[0]; if (!/\s/.test(yaz)) yerAdlari.set(s, tumuBuyuk(yaz) ? basHarf(yaz) : yaz);
}

const istenen = process.argv.slice(2);
const iller = istenen.length ? istenen : Array.from({ length: 81 }, (_, i) => String(i + 1).padStart(2, '0'));
const genel = {}; let toplam = 0;
fs.mkdirSync(path.join(KOK, 'web', 'veri'), { recursive: true });
for (const plaka of iller) {
  const osmYol = path.join(KOK, 'tool', 'osm_ham', `${plaka}.json`);
  const osm = fs.existsSync(osmYol) ? JSON.parse(fs.readFileSync(osmYol, 'utf8')) : {};
  const ist = { ham: 0, ilgisiz: 0, dusukGuven: 0, yanlisIl: 0, tekrar: 0, osmdeVar: 0, eklenen: 0 };
  const satirlar = await q(`SELECT * FROM tr WHERE plaka='${plaka}' ORDER BY g DESC, id`);
  const adSay = new Map(); for (const s of satirlar) if (s.ad) { const k = sade(s.ad); adSay.set(k, (adSay.get(k) || 0) + 1); }
  const zincir = new Set([...adSay].filter(([, n]) => n >= 6).map(([k]) => k));
  const dizin = {}, yeni = {};
  for (const k of KATEGORILER) { dizin[k] = new Dizin(zincir); for (const r of osm[k] || []) dizin[k].ekle(r); }
  for (const s of satirlar) {
    ist.ham++;
    if (!s.ad || /closed/.test(s.s || '')) continue;
    const sn = sinifla(s.k || '', s.t || '', sade(s.ad));
    if (!sn) { ist.ilgisiz++; continue; }
    if (s.g < (GUVEN_TUR[sn[1]] || GUVEN) || (ONEMLI.has(sn[1]) && baskaIl(sade(s.ad), plaka)))  { ist.dusukGuven++; continue; }
    const bi = s.c && baskinIl.get(sade(s.c));
    if (bi && bi !== plaka) { ist.yanlisIl++; continue; }
    const [kat, tur] = sn, resmi = kat === 'kamu' || kat === 'saglik' || kat === 'kultur' || kat === 'park';
    const r = { i: 'v' + s.id.replace(/-/g, '').slice(0, 14), a: adDuzelt(s.ad, resmi, yerAdlari), t: tur, la: +(+s.la).toFixed(5), lo: +(+s.lo).toFixed(5) };
    let ilce = s.c && !/bölgesi|türkiye|turkey/i.test(s.c) && s.c.length < 30 ? s.c.trim() : '';
    if (ilce) ilce = yerAdlari.get(sade(ilce)) || (tumuBuyuk(ilce) ? basHarf(ilce) : ilce);
    // Hastanede telefon ve ilçe bilgisi de şart
    if (tur === 'Hastane' && !(telDuzelt(s.p) && ilce)) { ist.dusukGuven++; continue; }
    const adres = adresDuzelt(s.r, ilce, s.ad);
    if (adres) r.r = adres; if (ilce) r.c = ilce;
    const tel = telDuzelt(s.p); if (tel) r.p = tel;
    if (s.w && /^https?:\/\//.test(s.w) && s.w.length < 120) r.w = s.w;
    const es = dizin[kat].bul(r);
    if (es) {
      if (es.i[0] === 'v') ist.tekrar++; else { ist.osmdeVar++; }
      for (const a of ['p', 'w', 'r', 'c']) if (!es[a] && r[a]) es[a] = r[a];
      continue;
    }
    dizin[kat].ekle(r); (yeni[kat] ??= []).push(r); ist.eklenen++;
  }
  const cikti = {}; let n = 0;
  for (const k of KATEGORILER) {
    // OSM kayıtları (erişim bilgisi olanlar) hep kalır; kalan yer güven sırasıyla dolar.
    const l = [...(osm[k] || []), ...(yeni[k] || [])].slice(0, Math.max(SINIR, (osm[k] || []).length));
    if (!l.length) continue;
    for (const r of l) delete r._j;
    cikti[k] = l.sort((x, y) => x.a.localeCompare(y.a, 'tr')); n += l.length;
    const g = (genel[k] ??= { osm: 0, aday: 0, son: 0, dolu: 0 });
    g.osm += (osm[k] || []).length; g.aday += (osm[k] || []).length + (yeni[k] || []).length; g.son += l.length; g.dolu++;
  }
  fs.writeFileSync(path.join(KOK, 'web', 'veri', `${plaka}.json`), JSON.stringify(cikti));
  toplam += n;
  console.log(plaka, 'toplam', n, JSON.stringify(ist));
}
console.table(genel); console.log('TOPLAM', toplam);
