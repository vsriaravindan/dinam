#!/usr/bin/env python3
"""Build Dinam 2.0's offline astronomy assets from Swiss Ephemeris.

This script is the only build-time dependency on astronomy libraries. It
computes true sidereal positions (Lahiri / Chitrapaksha ayanamsa) with the
Swiss Ephemeris (the same engine used by Jagannatha Hora) and writes:

  assets/data/ephemeris.bin   6-hourly sidereal longitudes, 1899-12-31 .. 2151-01-02
                              for Sun, Moon, Mars, Mercury, Jupiter, Venus,
                              Saturn, Rahu (true node) and Ketu, plus daily
                              Lahiri ayanamsa. 0.01 degree resolution, uint16 LE.
  assets/data/tithi.json      [tithi 1..30, startMinuteSince1950] event rows
  assets/data/moon.json       [moon sign 0..11, startMinuteSince1950] event rows
  assets/data/places.json     Indian places from the GeoNames list bundled with
                              PyJHora (CC BY 4.0) + the Tamil Nadu places the
                              original Dinam shipped.

The JSON event tables are read by the Kotlin background receivers; the Dart
engine reads the binary directly and computes every panchanga element from
the longitudes.

Usage:
  /home/ubuntu/tools/dinam-venv/bin/python tools/gen_ephemeris.py [--skip-events]

Requirements: pyswisseph (pip). PyJHora is only needed for the reference
vectors (tools/gen_reference.py), not for this generator.
"""
from __future__ import annotations

import argparse
import csv
import json
import math
import os
import struct
import sys
import time
from datetime import datetime, timezone

import numpy as np
import swisseph as swe

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "assets", "data")

MAGIC = b"DNM2"
VERSION = 1
STEP_DAYS = 0.25  # 6 hours
START_JD = swe.julday(1899, 12, 31, 0.0)
END_JD = swe.julday(2151, 1, 2, 0.0)
N_SAMPLES = int(math.ceil((END_JD - START_JD) / STEP_DAYS)) + 3
EPOCH_JD = swe.julday(1950, 1, 1, 0.0)  # 2433282.5
MIN_PER_DAY = 1440.0

# Order matters: this is the planet index order used everywhere in the app.
PLANETS = [
    ("sun", swe.SUN, 0.0),
    ("moon", swe.MOON, 0.0),
    ("mars", swe.MARS, 0.0),
    ("mercury", swe.MERCURY, 0.0),
    ("jupiter", swe.JUPITER, 0.0),
    ("venus", swe.VENUS, 0.0),
    ("saturn", swe.SATURN, 0.0),
    ("rahu", swe.TRUE_NODE, 0.0),
    ("ketu", swe.TRUE_NODE, 180.0),
]

FLAGS = swe.FLG_SWIEPH | swe.FLG_TRUEPOS | swe.FLG_SPEED | swe.FLG_SIDEREAL


def setup():
    swe.set_sid_mode(swe.SIDM_LAHIRI)
    return swe


def planet_longitude(jd_ut: float, pid: int, offset: float) -> float:
    res, _ = swe.calc_ut(jd_ut, pid, FLAGS)
    return (res[0] + offset) % 360.0


def build_binary():
    print(f"computing {N_SAMPLES} samples x {len(PLANETS)} grahas ...", flush=True)
    t0 = time.time()
    jds = START_JD + np.arange(N_SAMPLES, dtype=np.float64) * STEP_DAYS
    arrays = []
    for name, pid, offset in PLANETS:
        arr = np.empty(N_SAMPLES, dtype=np.uint16)
        for i in range(N_SAMPLES):
            lon = planet_longitude(float(jds[i]), pid, offset)
            arr[i] = int(round(lon * 100.0)) % 36000
        arrays.append(arr)
        print(f"  {name:8s} done ({time.time() - t0:.1f}s)", flush=True)

    day_count = int(math.ceil((END_JD - START_JD) / 1.0)) + 3
    ay = np.empty(day_count, dtype=np.uint16)
    for i in range(day_count):
        jd = START_JD + i
        ay[i] = int(round(swe.get_ayanamsa_ut(jd) * 100.0))
    print(f"  ayanamsa done ({time.time() - t0:.1f}s)", flush=True)

    out = os.path.join(DATA, "ephemeris.bin")
    os.makedirs(DATA, exist_ok=True)
    with open(out, "wb") as f:
        f.write(MAGIC)
        f.write(struct.pack("<I", VERSION))
        f.write(struct.pack("<d", START_JD))
        f.write(struct.pack("<f", STEP_DAYS))
        f.write(struct.pack("<I", N_SAMPLES))
        f.write(struct.pack("<I", day_count))
        f.write(struct.pack("<B", len(PLANETS)))
        f.write(b"\x00\x00\x00")
        for arr in arrays:
            f.write(arr.astype("<u2").tobytes())
        f.write(ay.astype("<u2").tobytes())
    size = os.path.getsize(out)
    print(f"wrote {out} ({size / 1e6:.2f} MB) in {time.time() - t0:.1f}s")
    return arrays, ay


class FastEph:
    """Cubic (Catmull-Rom) interpolation over the 6-hourly sample grid."""

    def __init__(self, arrays):
        self.a = [a.astype(np.float64) / 100.0 for a in arrays]

    def lon(self, p: int, jd):
        jd = np.asarray(jd, dtype=np.float64)
        x = (jd - START_JD) / STEP_DAYS
        i = np.floor(x).astype(np.int64)
        i = np.clip(i, 1, N_SAMPLES - 3)
        u = x - i
        arr = self.a[p]
        p1 = arr[i]
        def rel(v):
            return p1 + ((v - p1 + 180.0) % 360.0) - 180.0
        p0 = rel(arr[i - 1])
        p2 = rel(arr[i + 1])
        p3 = rel(arr[i + 2])
        u2 = u * u
        u3 = u2 * u
        val = 0.5 * (
            2.0 * p1
            + (-p0 + p2) * u
            + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * u2
            + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * u3
        )
        return val % 360.0


def find_transitions(value_fn, out_value_fn, jd_start, jd_end, coarse_minutes):
    """Uniform coarse scan + bisection. Returns [(jd, new_value), ...]."""
    step = coarse_minutes / MIN_PER_DAY
    n = int(math.ceil((jd_end - jd_start) / step)) + 1
    jds = jd_start + np.arange(n) * step
    vals = value_fn(jds)
    changes = np.nonzero(vals[1:] != vals[:-1])[0]
    rows = []
    for idx in changes:
        lo = jds[idx]
        hi = jds[idx + 1]
        v0 = vals[idx]
        v1 = vals[idx + 1]
        for _ in range(40):
            mid = (lo + hi) / 2.0
            vm = int(value_fn(np.array([mid]))[0])
            if vm == v0:
                lo = mid
            else:
                hi = mid
        rows.append((hi, int(out_value_fn(v1))))
    return rows


def tithi_index(moon, sun):
    return (np.floor(((moon - sun) % 360.0) / 12.0).astype(np.int64)) + 1


def build_event_tables(eph: FastEph):
    t0 = time.time()
    # Scan the full range a little wider than the data (one extra day each side).
    jd_start = START_JD + 0.05
    jd_end = END_JD - 0.05

    def tithi_vals(jds):
        return tithi_index(eph.lon(1, jds), eph.lon(0, jds))

    def moon_vals(jds):
        return np.floor(eph.lon(1, jds) / 30.0).astype(np.int64)

    def write_rows(path, rows, first_value):
        epoch_min = (rows[0][0] - EPOCH_JD) * MIN_PER_DAY
        out_rows = [[first_value, int(round(epoch_min)) - 1]]
        seen_min = out_rows[0][1]
        for jd, val in rows:
            m = int(round((jd - EPOCH_JD) * MIN_PER_DAY))
            if m <= seen_min:
                m = seen_min + 1
            out_rows.append([val, m])
            seen_min = m
        with open(path, "w") as f:
            json.dump({"epoch": "1950-01-01T00:00:00Z", "rows": out_rows}, f, separators=(",", ":"))
        print(f"wrote {os.path.basename(path)}: {len(out_rows)} rows, first={out_rows[:3]}")

    first_t = int(tithi_index(eph.lon(1, np.array([jd_start])), eph.lon(0, np.array([jd_start])))[0])
    tr = find_transitions(tithi_vals, lambda v: v, jd_start, jd_end, 20)
    write_rows(os.path.join(DATA, "tithi.json"), tr, first_t)

    first_m = int(moon_vals(np.array([jd_start]))[0])
    tr = find_transitions(moon_vals, lambda v: v, jd_start, jd_end, 30)
    write_rows(os.path.join(DATA, "moon.json"), tr, first_m)
    print(f"event tables built in {time.time() - t0:.1f}s")


def build_places():
    old = {}
    old_path = os.path.join(DATA, "places.json")
    if os.path.exists(old_path):
        for p in json.load(open(old_path))["places"]:
            old[p[0]] = p
    places = []
    seen = set()
    pj = None
    try:
        import jhora
        pj = os.path.join(os.path.dirname(jhora.__file__), "data", "geonames_places_5k.csv")
    except Exception:
        pass
    if pj and os.path.exists(pj):
        for r in csv.DictReader(open(pj, encoding="utf-8-sig")):
            if r["country"] != "India":
                continue
            name = r["place_name"].strip()
            try:
                lat = round(float(r["latitude"]), 4)
                lon = round(float(r["longitude"]), 4)
            except ValueError:
                continue
            key = (name.lower(), round(lat, 2), round(lon, 2))
            if key in seen:
                continue
            seen.add(key)
            places.append([name, lat, lon, r["state"].strip()])
    # Add any original Tamil Nadu place that the GeoNames 5k list lacks.
    for name, p in old.items():
        key = (name.lower(), round(p[1], 2), round(p[2], 2))
        if key not in seen:
            seen.add(key)
            places.append([p[0], p[1], p[2], "Tamil Nadu"])
    places.sort(key=lambda p: (p[0].lower(), p[1]))
    with open(os.path.join(DATA, "places.json"), "w") as f:
        json.dump({"places": places}, f, separators=(",", ":"), ensure_ascii=False)
    has_dgl = [p for p in places if p[0].lower() == "dindigul"]
    print(f"wrote places.json: {len(places)} Indian places, dindigul={has_dgl[:2]}")


def validate_interpolation(eph: FastEph, arrays):
    """Max interpolation error against direct Swiss Ephemeris calls."""
    rng = np.random.default_rng(7)
    worst = [0.0] * len(PLANETS)
    for _ in range(250):
        # keep away from the very edges
        jd = START_JD + 2.0 + rng.random() * (END_JD - START_JD - 4.0)
        for p, (name, pid, offset) in enumerate(PLANETS):
            direct = planet_longitude(jd, pid, offset)
            interp = float(eph.lon(p, np.array([jd]))[0])
            d = abs((direct - interp + 180.0) % 360.0 - 180.0)
            worst[p] = max(worst[p], d)
    print("max interpolation error (degrees):", {PLANETS[i][0]: round(worst[i], 5) for i in range(len(PLANETS))})
    return worst


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--skip-events", action="store_true")
    ap.add_argument("--skip-binary", action="store_true")
    args = ap.parse_args()
    setup()
    arrays = None
    if not args.skip_binary:
        arrays, _ = build_binary()
    else:
        with open(os.path.join(DATA, "ephemeris.bin"), "rb") as f:
            head = f.read(32)
            _, _, _, _, n, day_count, pc, _ = struct.unpack("<4sIdfIIB3x", head)
            arrays = []
            for _ in range(pc):
                arrays.append(np.frombuffer(f.read(n * 2), dtype="<u2"))
    eph = FastEph(arrays)
    validate_interpolation(eph, arrays)
    if not args.skip_events:
        build_event_tables(eph)
    build_places()


if __name__ == "__main__":
    main()
