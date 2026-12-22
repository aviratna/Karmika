#!/usr/bin/env python3
"""Makes the migration that loads every Vidarbha village.

Sources (downloaded separately; not kept in this repository):
  1. Local Government Directory (LGD), Government of India,
     https://lgdirectory.gov.in : villages, talukas and districts of the 11
     Vidarbha districts with Marathi and English names and census codes
     (webservices districtList / subdistrictList / villageList, saved as one
     JSON file: {"districts": [...], "subdistricts": {...}, "villages": {...}}).
  2. DataMeet "Indian Village Boundaries" for Maharashtra
     (https://github.com/datameet/indian_village_boundaries, mh/), licensed
     ODbL: village shapes, used here only for each village's middle point.

The LGD list has rural villages only, so each taluka's main town is added
as "<taluka> (town)", placed at the middle of the taluka's villages until a
better location is known (admins can correct it).

Usage:
  make_villages.py LGD.json mh.csv mh1.geojson mh2.geojson OUT.sql
"""
import csv
import json
import re
import sys

lgd_path, csv_path, geo1, geo2, out_path = sys.argv[1:6]
lgd = json.load(open(lgd_path, encoding="utf-8"))


def clean(s):
    return re.sub(r"\s+", " ", (s or "").strip())


def q(s):
    return "'" + s.replace("'", "''") + "'"


# DataMeet: CEN_2001 (shape) -> census 2011 village code (csv).
cen01_to_11 = {}
with open(csv_path, encoding="utf-8") as f:
    for row in csv.DictReader(f):
        cen01_to_11[row["CEN_2001"]] = row["village_code_2011"].lstrip("0")


def centroid(ring):
    a = cx = cy = 0.0
    for (x0, y0), (x1, y1) in zip(ring, ring[1:]):
        c = x0 * y1 - x1 * y0
        a += c
        cx += (x0 + x1) * c
        cy += (y0 + y1) * c
    if abs(a) < 1e-12:
        xs, ys = zip(*ring)
        return sum(xs) / len(xs), sum(ys) / len(ys), 0.0
    return cx / (3 * a), cy / (3 * a), abs(a) / 2


point = {}  # census 2011 code -> (lng, lat)
for path in (geo1, geo2):
    for ft in json.load(open(path, encoding="utf-8"))["features"]:
        code = cen01_to_11.get(ft["properties"].get("CEN_2001", ""))
        g = ft.get("geometry")
        if not code or not g:
            continue
        polys = [g["coordinates"]] if g["type"] == "Polygon" else g["coordinates"]
        best = max((centroid(p[0]) for p in polys), key=lambda c: c[2])
        point[code] = (round(best[0], 5), round(best[1], 5))

rows = []
districts = {d["districtCode"]: d for d in lgd["districts"]}
located = 0
for dcode, subs in lgd["subdistricts"].items():
    dist = districts[int(dcode)]
    d_en, d_mr = clean(dist["districtNameEnglish"]), clean(dist["districtNameLocal"])
    for sd in subs:
        t_en, t_mr = clean(sd["subdistrictNameEnglish"]), clean(sd["subdistrictNameLocal"])
        pts = []
        for v in lgd["villages"][str(sd["subdistrictCode"])]:
            en = clean(v["villageNameEnglish"])
            mr = clean(v["villageNameLocal"]) or en
            census = str(v.get("census2011Code") or "").strip().lstrip("0")
            p = point.get(census)
            if p:
                located += 1
                pts.append(p)
            rows.append((f"lgd{v['villageCode']}", mr, mr, en, t_en, t_mr, d_en, d_mr,
                         str(v["villageCode"]), census or None, p))
        # The taluka's main town (not in the LGD village list).
        mid = (round(sum(x for x, _ in pts) / len(pts), 5), round(sum(y for _, y in pts) / len(pts), 5)) if pts else None
        rows.append((f"town{sd['subdistrictCode']}", f"{t_mr} (शहर)", f"{t_mr} (शहर)", f"{t_en} (town)",
                     t_en, t_mr, d_en, d_mr, None, None, mid))

with open(out_path, "w", encoding="utf-8") as out:
    out.write(f"""-- Kaam Mitra · every village of the 11 Vidarbha districts ({len(rows)} places).
-- MADE BY supabase/tools/make_villages.py. Do not edit by hand.
--
-- Names: Local Government Directory (LGD), Government of India, lgdirectory.gov.in.
-- Village locations: derived from DataMeet "Indian Village Boundaries"
-- (github.com/datameet/indian_village_boundaries), © DataMeet contributors,
-- licensed under the Open Database License (ODbL 1.0). This village table
-- (names joined with locations) is shared under the same licence.
-- Towns ("... (town)") are placed at the middle of their taluka for now.
-- {located} of {len(rows)} places have a location; the rest have none yet.

-- The four placeholder villages are no longer offered.
update public.villages set active = false where id in ('v1', 'v2', 'v3', 'v4');

""")
    for i in range(0, len(rows), 500):
        out.write("insert into public.villages (id, name_mr, name_hi, name_en, taluka, taluka_mr, district, district_mr,"
                  " lgd_code, census_code, location) values\n")
        vals = []
        for (vid, mr, hi, en, t_en, t_mr, d_en, d_mr, lgd_code, census, p) in rows[i:i + 500]:
            loc = f"extensions.st_geogfromtext('POINT({p[0]} {p[1]})')" if p else "null"
            vals.append(f"  ({q(vid)}, {q(mr)}, {q(hi)}, {q(en)}, {q(t_en)}, {q(t_mr)}, {q(d_en)}, {q(d_mr)}, "
                        f"{lgd_code or 'null'}, {census or 'null'}, {loc})")
        out.write(",\n".join(vals) + "\non conflict (id) do nothing;\n\n")
print(f"wrote {out_path}: {len(rows)} places, {located} villages located")
