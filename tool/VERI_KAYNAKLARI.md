# Yer verilerinin kaynakları

`web/veri/*.json` dosyaları şu kaynaklardan birleştirilip elenerek üretilir:

- **OpenStreetMap** — © OpenStreetMap katkıda bulunanlar, ODbL 1.0 (https://www.openstreetmap.org/copyright)
- **Overture Maps Foundation, Places, 2026-11-18.0 sürümü** (https://overturemaps.org). Kayıtların kaynağına göre:
  - Meta, Microsoft ve diğerleri: CDLA-Permissive-2.0
  - Foursquare: Apache License 2.0 (© Foursquare Labs, Inc.). Kayıtlar Aralık 2026'da elendi, yazımları düzeltildi ve birleştirildi.
  - AllThePlaces: CC0 1.0
- **İstanbul Büyükşehir Belediyesi Açık Veri Portalı**, İSPARK otopark listesi (https://data.ibb.gov.tr)
- **İzmir Büyükşehir Belediyesi Açık Veri Portalı**, İZELMAN otopark listesi (https://acikveri.bizizmir.com)

Birleştirilmiş veritabanı **ODbL 1.0** ile paylaşılır: https://opendatacommons.org/licenses/odbl/1-0/

Kimliği `n`, `w`, `r` ile başlayan kayıtlar OpenStreetMap'ten, `v` ile başlayanlar Overture'dan, `i` İSPARK'tan, `z` İZELMAN'dan gelir.
Erişilebilirlik bilgisi yalnızca OpenStreetMap'te vardır.

Üretim sırası: `osm_veri_cek.mjs` → `overture_cek.mjs` → `overture_birlestir.mjs` → `otopark_cek.mjs` → `otopark_birlestir.mjs`
