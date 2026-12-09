\set ON_ERROR_STOP on
CREATE TEMP TABLE on_stage (
  code text, x int, y int, bx0 int, by0 int, bx1 int, by1 int, local_type text, outcode text,
  name_1 text, name_1_lang text, name_1_search text, name_2 text, name_2_lang text, name_2_search text,
  county_unitary text, county_unitary_type text, district_borough text, district_borough_type text, region text, country text);
\copy on_stage FROM STDIN WITH (FORMAT csv, DELIMITER E'\t', NULL '', QUOTE E'\x01')
BEGIN;
INSERT INTO places (code, longitude, latitude, location, eastings, northings, min_eastings, min_northings, max_eastings, max_northings,
  bounding_polygon, local_type, outcode, name_1, name_1_lang, name_1_search, name_1_search_ts, name_2, name_2_lang, name_2_search, name_2_search_ts,
  county_unitary, county_unitary_type, district_borough, district_borough_type, region, country)
SELECT s.code, ST_X(p), ST_Y(p), p::geography, s.x, s.y, s.bx0, s.by0, s.bx1, s.by1,
  ST_Transform(ST_MakeEnvelope(s.bx0, s.by0, greatest(s.bx1, s.bx0 + 1), greatest(s.by1, s.by0 + 1), 27700), 4326)::geography,
  s.local_type, s.outcode, s.name_1, s.name_1_lang, s.name_1_search, to_tsvector('simple', coalesce(s.name_1_search, '')),
  s.name_2, s.name_2_lang, s.name_2_search, CASE WHEN s.name_2_search IS NULL THEN NULL ELSE to_tsvector('simple', s.name_2_search) END,
  s.county_unitary, nullif(s.county_unitary_type, ''), s.district_borough, nullif(s.district_borough_type, ''), s.region, s.country
FROM on_stage s CROSS JOIN LATERAL (SELECT ST_Transform(ST_SetSRID(ST_MakePoint(s.x, s.y), 27700), 4326) AS p) t
ON CONFLICT (code) DO NOTHING;
COMMIT;
ANALYZE places;
SELECT count(*) AS places_now FROM places;
