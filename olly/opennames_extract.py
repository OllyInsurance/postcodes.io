# Extract OS Open Names rows of the given LOCAL_TYPEs into a tab-separated file for COPY.
import csv, glob, sys, os, re, unicodedata
src, out, types = sys.argv[1], sys.argv[2], set(sys.argv[3].split(","))
hdr = open(os.path.join(src, "Doc/OS_Open_Names_Header.csv"), encoding="utf-8-sig").read().strip().split(",")
ix = {h: i for i, h in enumerate(hdr)}
def search(s):
    s = unicodedata.normalize("NFKD", s or "").encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z0-9 ]+", " ", s).strip()
n = 0
with open(out, "w", newline="") as f:
    w = csv.writer(f, delimiter="\t", lineterminator="\n")
    for p in sorted(glob.glob(os.path.join(src, "Data/*.csv"))):
        for r in csv.reader(open(p, encoding="utf-8")):
            if r[ix["LOCAL_TYPE"]] not in types: continue
            g = lambda k: r[ix[k]]
            w.writerow([g("ID"), g("GEOMETRY_X"), g("GEOMETRY_Y"), g("MBR_XMIN") or g("GEOMETRY_X"), g("MBR_YMIN") or g("GEOMETRY_Y"),
                        g("MBR_XMAX") or g("GEOMETRY_X"), g("MBR_YMAX") or g("GEOMETRY_Y"), g("LOCAL_TYPE"), g("POSTCODE_DISTRICT"),
                        g("NAME1"), g("NAME1_LANG"), search(g("NAME1")), g("NAME2"), g("NAME2_LANG"), search(g("NAME2")),
                        g("COUNTY_UNITARY"), g("COUNTY_UNITARY_TYPE").rsplit("/", 1)[-1], g("DISTRICT_BOROUGH"),
                        g("DISTRICT_BOROUGH_TYPE").rsplit("/", 1)[-1], g("REGION"), g("COUNTRY")])
            n += 1
print(n, "rows")
