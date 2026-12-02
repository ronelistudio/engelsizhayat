// Türkiye'deki Overture Maps yerlerini uzaktan okuyup il plakasıyla birlikte
// turkiye.parquet dosyasına yazar (dünya dosyası indirilmez).
//
// Hazırlık:  ../araclar/duckdb klasöründe  npm install @duckdb/node-api
// Kullanım:  node tool/overture_cek.mjs
// Yeni sürüm için aşağıdaki SURUM değerini değiştirin.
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
z('il siniri: ' + JSON.stringify(await q('SELECT class, count(*) n, count(distinct region) r FROM il GROUP BY 1')));
await c.run(`CREATE TABLE IF NOT EXISTS y AS SELECT id, names.primary ad, basic_category k, taxonomy.primary t, confidence g, phones[1] p, websites[1] w, addresses[1].freeform r, addresses[1].locality c, addresses[1].country ulke, sources[1].dataset kaynak, operating_status s, (bbox.xmin+bbox.xmax)/2 lo, (bbox.ymin+bbox.ymax)/2 la FROM read_parquet('${S}/theme=places/type=place/*') WHERE bbox.xmin BETWEEN 25.5 AND 45 AND bbox.ymin BETWEEN 35.7 AND 42.3`);
z('kutu: ' + JSON.stringify(await q('SELECT count(*) n FROM y')));
await c.run(`CREATE OR REPLACE TABLE tr AS SELECT y.*, right(il.region,2) plaka FROM y JOIN il ON ST_Within(ST_Point(y.lo,y.la), ST_GeomFromWKB(ST_AsWKB(il.geometry)))`);
z('Turkiye: ' + JSON.stringify(await q('SELECT count(*) n, count(distinct id) tekil, count(distinct plaka) il FROM tr')));
await c.run("COPY (SELECT DISTINCT ON (id) * FROM tr) TO 'turkiye.parquet' (FORMAT parquet)");
z('tamam');
