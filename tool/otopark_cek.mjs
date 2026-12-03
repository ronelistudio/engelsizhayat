// Türkiye'deki bütün otoparkları (OpenStreetMap kaynaklı Overture "infrastructure"
// katmanı) il plakasıyla birlikte otopark.parquet dosyasına yazar.
//
// Kullanım:  node tool/otopark_cek.mjs
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const ARAC = process.env.DUCKDB_KLASORU || path.join(path.dirname(fileURLToPath(import.meta.url)), '..', '..', 'araclar', 'duckdb');
const { DuckDBInstance } = createRequire(path.join(ARAC, 'package.json'))('@duckdb/node-api');
process.chdir(ARAC);
const SURUM = '2026-11-18.0';
const S = `s3://overturemaps-us-west-2/release/${SURUM}`;
const c = await (await DuckDBInstance.create(`calisma-${SURUM}.duckdb`)).connect();
const q = async (s) => (await c.runAndReadAll(s)).getRowObjectsJson();
const z = (m) => console.log(new Date().toLocaleTimeString('tr'), m);
await c.run("INSTALL httpfs; LOAD httpfs; INSTALL spatial; LOAD spatial; SET s3_region='us-west-2'; SET preserve_insertion_order=false; SET http_timeout=120; SET http_retries=8; SET memory_limit='4GB'");
await c.run(`CREATE TABLE IF NOT EXISTS il AS SELECT region, names.primary ad, class, geometry FROM read_parquet('${S}/theme=divisions/type=division_area/*') WHERE country='TR' AND subtype='region'`);
await c.run(`CREATE TABLE IF NOT EXISTS park_ham AS
  SELECT id, class sinif, names.primary ad, source_tags e, sources[1].record_id kayit,
         (bbox.xmin+bbox.xmax)/2 lo, (bbox.ymin+bbox.ymax)/2 la,
         (bbox.xmax-bbox.xmin)*111320*cos(radians(bbox.ymin)) en, (bbox.ymax-bbox.ymin)*111320 boy
  FROM read_parquet('${S}/theme=base/type=infrastructure/*')
  WHERE bbox.xmin BETWEEN 25.5 AND 45 AND bbox.ymin BETWEEN 35.7 AND 42.3 AND class LIKE '%parking%'`);
z('kutu: ' + JSON.stringify(await q('SELECT sinif, count(*)::INT n FROM park_ham GROUP BY 1')));
await c.run(`CREATE TABLE IF NOT EXISTS ilce AS SELECT region, names.primary ad, class, geometry FROM read_parquet('${S}/theme=divisions/type=division_area/*') WHERE country='TR' AND subtype='county'`);
z('ilce siniri: ' + JSON.stringify(await q('SELECT class, count(*)::INT n FROM ilce GROUP BY 1')));
await c.run(`CREATE OR REPLACE TABLE park AS SELECT DISTINCT ON (p.id) p.*, right(il.region,2) plaka, ilce.ad ilce
  FROM park_ham p JOIN il ON ST_Within(ST_Point(p.lo,p.la), ST_GeomFromWKB(ST_AsWKB(il.geometry)))
  LEFT JOIN ilce ON ilce.region=il.region AND ST_Within(ST_Point(p.lo,p.la), ST_GeomFromWKB(ST_AsWKB(ilce.geometry)))`);
z('Turkiye: ' + JSON.stringify(await q('SELECT sinif, count(*)::INT n, count(distinct plaka)::INT il, count(ad)::INT adli FROM park GROUP BY 1')));
await c.run("COPY park TO 'otopark.parquet' (FORMAT parquet)");
// Belediyelerin resmî otopark listeleri
for (const [ad, url] of [['ispark', 'https://api.ibb.gov.tr/ispark/Park'], ['izelman', 'https://openapi.izmir.bel.tr/api/ibb/izum/otoparklar']]) {
  const l = await (await fetch(url)).json();
  if (!Array.isArray(l) || !l.length) throw new Error(`${ad} listesi boş`);
  fs.writeFileSync(`${ad}.json`, JSON.stringify(l));
  z(`${ad}: ${l.length}`);
}
z('tamam');
