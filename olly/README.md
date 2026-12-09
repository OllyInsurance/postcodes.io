# Olly additions to postcodes.io (branch `olly`)

Upstream's `places` holds populated places only. Olly loads every OS Open Names
type except `Postcode` (the `postcodes` table already covers them) and the
`Section Of Named/Numbered Road` segments (duplicates of the named roads), so
stations, roads, water, woodland, schools etc. are searchable via `/places`.
`api/app/queries/places.ts` ranks by type (settlements, then transport, then
roads, then the rest).

Load or refresh (live insert, no restart; existing codes are kept):

    curl -sL -o on.zip "https://api.os.uk/downloads/v1/products/OpenNames/downloads?area=GB&format=CSV&redirect"
    unzip -q on.zip -d on
    python3 olly/opennames_extract.py on all.tsv "-Postcode,Section Of Named Road,Section Of Numbered Road"
    (sed '/\\copy/q' olly/opennames_load.sql; cat all.tsv; echo '\.'; sed '1,/\\copy/d' olly/opennames_load.sql) \
      | docker exec -i olly-postcode-db psql -U postcodesio -d postcodesiodb -q

Types loaded: every LOCAL_TYPE in the release except `Postcode`,
`Section Of Named Road`, `Section Of Numbered Road` (72 of 75 in 2026-10;
1,197,929 rows, about 2 minutes).

Ranking (`api/app/queries/places.ts`): places in `PREFERRED_REGION` (env, e.g.
`London`; unset = no bias) first, then by type: city, town, suburb/village,
hamlet, railway station, other transport, roads, everything else.
