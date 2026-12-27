#!/usr/bin/env python3
"""Write PyJHora reference vectors used by the Dart test-suite.

PyJHora is the open-source Python implementation of P.V.R. Narasimha Rao's
"Vedic Astrology: An Integrated Approach" and Jagannatha Hora (jhora).
The app itself never runs Python; this script records what the reference
implementation says so `flutter test` can prove the Dart engine agrees with
it (panchanga elements, planetary positions, lagna, navamsa, Vimshottari
dasha and Ashtakavarga).

Usage:
  /home/ubuntu/tools/dinam-venv/bin/python tools/gen_reference.py
"""
from __future__ import annotations

import json
import os
from datetime import datetime

from jhora import const, utils
from jhora.panchanga import drik
from jhora.horoscope.chart import ashtakavarga, charts
from jhora.horoscope.dhasa.graha import vimsottari

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "test", "fixtures", "pyjhora_reference.json")

drik.set_ayanamsa_mode("LAHIRI")

PANCHANGA_CASES = [
    # label, date (y,m,d), time IST (h,m), place (name, lat, lon)
    ("1900-06-15 06:00 Dindigul", (1900, 6, 15), (6, 0), ("Dindigul", 10.3624, 77.9695)),
    ("1950-01-01 12:00 Chennai", (1950, 1, 1), (12, 0), ("Chennai", 13.0827, 80.2707)),
    ("1990-08-15 10:30 Madurai", (1990, 8, 15), (10, 30), ("Madurai", 9.9252, 78.1198)),
    ("2026-12-27 12:00 Dindigul", (2026, 12, 27), (12, 0), ("Dindigul", 10.3624, 77.9695)),
    ("2026-12-27 17:30 Dindigul", (2026, 12, 27), (17, 30), ("Dindigul", 10.3624, 77.9695)),
    ("2100-03-21 18:00 Chennai", (2100, 3, 21), (18, 0), ("Chennai", 13.0827, 80.2707)),
    ("2149-11-11 06:30 Delhi", (2149, 11, 11), (6, 30), ("Delhi", 28.6139, 77.2090)),
]

CHART_CASES = [
    ("1990-08-15 10:30 Madurai", (1990, 8, 15), (10, 30), ("Madurai", 9.9252, 78.1198)),
    ("2001-02-03 23:45 Chennai", (2001, 2, 3), (23, 45), ("Chennai", 13.0827, 80.2707)),
    ("1975-11-20 05:15 Coimbatore", (1975, 11, 20), (5, 15), ("Coimbatore", 11.0168, 76.9558)),
]

PLANET_NAMES = ["sun", "moon", "mars", "mercury", "jupiter", "venus", "saturn", "rahu", "ketu"]
DASHA_LORDS = {0: "sun", 1: "moon", 2: "mars", 3: "mercury", 4: "jupiter", 5: "venus", 6: "saturn", 7: "rahu", 8: "ketu"}


def iso_from_local_jd(jd):
    y, m, d, _ = utils.jd_to_gregorian(jd)
    return f"{y:04d}-{m:02d}-{d:02d}"


def fmt_hours(h):
    h = float(h) % 24.0
    hh = int(h)
    mm = int(round((h - hh) * 60))
    if mm == 60:
        hh += 1
        mm = 0
    return f"{hh % 24:02d}:{mm:02d}"


def main():
    out = {"source": "PyJHora " + __import__("importlib.metadata", fromlist=["version"]).version("PyJHora"),
           "ayanamsa": "LAHIRI", "panchanga": [], "charts": []}

    for label, (y, m, d), (hh, mi), (pname, lat, lon) in PANCHANGA_CASES:
        place = drik.Place(pname, lat, lon, 5.5)
        jd = utils.julian_day_number((y, m, d), (hh, mi, 0))
        pp = drik.planetary_positions(jd, place)
        planets = {}
        for pid, (sign, deg) in pp[:9]:
            planets[PLANET_NAMES[pid]] = [int(sign), round(float(deg), 6)]
        sr = drik.sunrise(jd, place)
        ss = drik.sunset(jd, place)
        asc = drik.ascendant(jd, place)
        case = {
            "label": label,
            "date": f"{y:04d}-{m:02d}-{d:02d}",
            "time_ist": f"{hh:02d}:{mi:02d}",
            "place": {"name": pname, "lat": lat, "lon": lon},
            "tithi": int(drik.tithi(jd, place)[0]),
            "nakshatra": int(drik.nakshatra(jd, place)[0]),
            "yoga": int(drik.yogam(jd, place)[0]),
            "karana": int(drik.karana(jd, place)[0]),
            "sunrise_ist": fmt_hours(sr[0]),
            "sunset_ist": fmt_hours(ss[0]),
            "lagna": [int(asc[0]), round(float(asc[1]), 6)],
            "planets": planets,
        }
        out["panchanga"].append(case)
        print("panchanga", label, "tithi", case["tithi"], "nak", case["nakshatra"], "yoga", case["yoga"],
              "karana", case["karana"], "asc", case["lagna"], "sunrise", case["sunrise_ist"])

    for label, (y, m, d), (hh, mi), (pname, lat, lon) in CHART_CASES:
        place = drik.Place(pname, lat, lon, 5.5)
        dob, tob = (y, m, d), (hh, mi, 0)
        jd = utils.julian_day_number(dob, tob)
        rasi = charts.rasi_chart(jd, place)
        nav = charts.divisional_chart(jd, place, divisional_chart_factor=9)
        rasi_map = {"lagna": [int(rasi[0][1][0]), round(float(rasi[0][1][1]), 6)]}
        nav_map = {"lagna": int(nav[0][1][0])}
        h2p = [""] * 12
        for pid, (sign, deg) in rasi[1:]:
            if pid == "L":
                rasi_map["lagna"] = [int(sign), round(float(deg), 6)]
            else:
                rasi_map[PLANET_NAMES[pid]] = [int(sign), round(float(deg), 6)]
        for pid, (sign, deg) in nav:
            name = "lagna" if pid == "L" else PLANET_NAMES[int(pid)]
            nav_map[name] = int(sign)
        for pid, (sign, deg) in rasi:
            if pid == "L":
                h2p[sign] = "L" if not h2p[sign] else h2p[sign]
            else:
                h2p[sign] = (h2p[sign] + "/" if h2p[sign] and h2p[sign] != "L" else h2p[sign]) + str(pid)
        bav, sav, _ = ashtakavarga.get_ashtaka_varga(h2p)

        bal, maha = vimsottari.get_dhasa_antardhasa(
            dob, tob, place, dhasa_level_index=const.MAHA_DHASA_DEPTH.MAHA_DHASA_ONLY, return_exact_bounds=True)
        _, antara = vimsottari.get_dhasa_antardhasa(
            dob, tob, place, dhasa_level_index=const.MAHA_DHASA_DEPTH.ANTARA, return_exact_bounds=True)
        mahas = []
        for lords, start, end, years in maha:
            mahas.append({"lord": DASHA_LORDS[lords[0]], "start": iso_from_local_jd(start),
                          "end": iso_from_local_jd(end), "years": round(float(years), 4)})
        antaras = []
        for lords, start, end, years in antara[:9]:
            antaras.append({"maha": DASHA_LORDS[lords[0]], "antar": DASHA_LORDS[lords[1]],
                            "start": iso_from_local_jd(start), "end": iso_from_local_jd(end)})
        case = {
            "label": label,
            "date": f"{y:04d}-{m:02d}-{d:02d}",
            "time_ist": f"{hh:02d}:{mi:02d}",
            "place": {"name": pname, "lat": lat, "lon": lon},
            "rasi": rasi_map,
            "navamsa": nav_map,
            "dasha_balance": [int(v) for v in bal],
            "mahadashas": mahas,
            "mahadasha0_antardashas": antaras,
            "sav": [int(v) for v in sav],
            "bav": [[int(v) for v in row] for row in bav],
        }
        out["charts"].append(case)
        print("chart", label, "lagna", rasi_map["lagna"], "dasha", mahas[0], "sav sum", sum(case["sav"]))

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w") as f:
        json.dump(out, f, indent=1)
    print("wrote", OUT)

    # Dart copy of the Parashari Ashtakavarga benefic-place tables.
    lines = [
        "// GENERATED by tools/gen_reference.py from PyJHora " + out["source"] + " (AGPL-3.0-or-later).\n",
        "// Parashari Bhinnashtakavarga benefic places, from P.V.R. Narasimha Rao's\n",
        "// \"Vedic Astrology: An Integrated Approach\" as implemented in PyJHora.\n",
        "// Key = planet being assessed (0 Sun .. 6 Saturn, 7 Lagna); each row is a\n",
        "// contributor (0 Sun .. 6 Saturn, 7 Lagna) listing houses 1..12 counted\n",
        "// from that contributor where the contributor gives a benefic point.\n\n",
        "const Map<int, List<List<int>>> kAshtakaBenefic = {\n",
    ]
    for k in range(8):
        lines.append(f"  {k}: [\n")
        for r in const.ashtaka_varga_dict[str(k)]:
            lines.append("    [" + ", ".join(str(int(x)) for x in r) + "],\n")
        lines.append("  ],\n")
    lines.append("};\n")
    dart_out = os.path.join(ROOT, "lib", "core", "ashtakavarga_tables.dart")
    with open(dart_out, "w") as f:
        f.write("".join(lines))
    print("wrote", dart_out)


if __name__ == "__main__":
    main()
