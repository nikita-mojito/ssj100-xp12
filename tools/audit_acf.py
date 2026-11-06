"""Read-only geometry and mass audit for the text-exported X-Plane ACF.

Coordinates in this ACF are feet (X lateral, Y vertical, Z longitudinal).
Only reads the supplied ACF. Results are geometric measurements, not an
X-Plane flight-model validation.
"""
from __future__ import annotations

import argparse
import json
import math
import re
from collections import defaultdict
from pathlib import Path

FT_TO_M = 0.3048
LB_TO_KG = 0.45359237


def read_properties(path: Path) -> dict[str, str]:
    props = {}
    with path.open("r", encoding="utf-8-sig") as stream:
        for number, line in enumerate(stream, 1):
            if not line.startswith("P "):
                continue
            parts = line.rstrip("\r\n").split(" ", 2)
            if len(parts) != 3:
                raise ValueError(f"Unsupported property at line {number}")
            props[parts[1]] = parts[2]
    return props


def number(props: dict[str, str], key: str, default: float = 0.0) -> float:
    try:
        return float(props.get(key, default))
    except ValueError:
        return default


def rib(props: dict[str, str], surface: int, index: int) -> dict[str, list[float]]:
    points = []
    for point in (0, 10):
        points.append([
            number(props, f"_wing/{surface}/_geo_xyz/{index},{point},{axis}") * FT_TO_M
            for axis in range(3)
        ])
    return {"le": points[0], "te": points[1]}


def surface_geometry(props: dict[str, str], surface: int) -> dict:
    ribs = []
    for index in range(20):
        current = rib(props, surface, index)
        if ribs and all(
            math.dist(current[edge], ribs[-1]["source"][edge]) < 1e-6
            for edge in ("le", "te")
        ):
            continue
        chords = [math.dist(current["le"], current["te"])]
        if any(chord < 1e-5 for chord in chords):
            continue
        current["source"] = current.copy()
        current["source_rib"] = index
        current["chord_xz"] = math.hypot(
            current["te"][0] - current["le"][0],
            current["te"][2] - current["le"][2],
        )
        current["chord_yz"] = math.hypot(
            current["te"][1] - current["le"][1],
            current["te"][2] - current["le"][2],
        )
        ribs.append(current)

    segments = []
    totals = defaultdict(float)
    for left, right in zip(ribs, ribs[1:]):
        segment = {"from_rib": left["source_rib"], "to_rib": right["source_rib"]}
        for plane, lateral, chord_axis in (("xz", 0, 2), ("yz", 1, 2)):
            a, b = left, right
            # The projected chord is used for the reference-area measurement.
            c0 = math.hypot(a["te"][0] - a["le"][0], a["te"][1] - a["le"][1]) if plane == "yz" else left[f"chord_{plane}"]
            c1 = math.hypot(b["te"][0] - b["le"][0], b["te"][1] - b["le"][1]) if plane == "yz" else right[f"chord_{plane}"]
            dy = right["le"][lateral] - left["le"][lateral]
            area = (c0 + c1) * 0.5 * dy
            mac = (c0 * c0 + c0 * c1 + c1 * c1) / (3.0 * (c0 + c1)) if c0 + c1 > 1e-9 else 0.0
            le0, le1 = a["le"][2], b["le"][2]
            le_mac = (le0 * (2 * c0 + c1) + le1 * (c0 + 2 * c1)) / (3 * (c0 + c1)) if c0 + c1 > 1e-9 else 0.0
            key = f"area_{plane}_m2"
            segment[key] = area
            totals[key] += area
            totals[f"abs_area_{plane}_m2"] += abs(area)
            totals[f"mac_{plane}_integral"] += area * mac
            totals[f"le_mac_{plane}_integral"] += area * le_mac
        segments.append(segment)

    for plane in ("xz", "yz"):
        area = totals[f"area_{plane}_m2"]
        if abs(area) > 1e-9:
            totals[f"mac_{plane}_m"] = totals[f"mac_{plane}_integral"] / area
            totals[f"le_mac_{plane}_m"] = totals[f"le_mac_{plane}_integral"] / area
        totals.pop(f"mac_{plane}_integral", None)
        totals.pop(f"le_mac_{plane}_integral", None)
    for rib_index, current in enumerate(ribs):
        current.pop("source", None)
    all_points = [point for current in ribs for point in (current["le"], current["te"])]
    extents = {
        "xyz_min_m": [min(p[axis] for p in all_points) for axis in range(3)] if all_points else [],
        "xyz_max_m": [max(p[axis] for p in all_points) for axis in range(3)] if all_points else [],
    }
    return {
        "surface": surface,
        "root_chord_ft": number(props, f"_wing/{surface}/_Croot"),
        "tip_chord_ft": number(props, f"_wing/{surface}/_Ctip"),
        "dihedral_deg": number(props, f"_wing/{surface}/_dihed_design"),
        "sweep_design_deg": number(props, f"_wing/{surface}/_sweep_design"),
        "airfoils": [props.get(f"_wing/{surface}/_afl_file_{i}") for i in (1, 2, 3)],
        "ribs": ribs,
        "segments": segments,
        **totals,
        **extents,
    }


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("acf", nargs="?", default="ssj-100.acf", type=Path)
    parser.add_argument("--output", type=Path, default=Path("docs/analysis/physics_audit.json"))
    args = parser.parse_args()
    props = read_properties(args.acf)
    masses = {
        key.removeprefix("acf/"): {
            "lb": number(props, key),
            "kg": number(props, key) * LB_TO_KG,
        }
        for key in ("acf/_m_empty", "acf/_m_max", "acf/_m_fuel_max_tot")
    }
    tanks = []
    for i in range(9):
        ratio = number(props, f"acf/_tank_rat/{i}")
        tanks.append({
            "index": i,
            "name": props.get(f"acf/_tank_name/{i}"),
            "ratio": ratio,
            "capacity_kg": ratio * masses["_m_fuel_max_tot"]["kg"],
            "empty_xyz_m": [number(props, f"acf/_tank_xyz/{i},{axis}") * FT_TO_M for axis in range(3)],
            "full_xyz_m": [number(props, f"acf/_tank_xyz_full/{i},{axis}") * FT_TO_M for axis in range(3)],
        })
    surfaces = [surface_geometry(props, i) for i in range(20)]
    station_keys = {key: value for key, value in props.items() if re.search(r"station|payload|_fixed_", key, re.I)}
    report = {
        "source_acf": str(args.acf.resolve()),
        "units": {"length": "m", "mass": "kg", "angles": "degrees"},
        "method": "Piecewise-linear ribs; projected planform areas and area-weighted MAC. Coincident and zero-chord ribs excluded.",
        "masses": masses,
        "cg_raw": {key: number(props, f"acf/_{key}") for key in ("cgZ", "cgZ_fwd", "cgZ_aft", "cg_in_mac")},
        "payload_station_properties": station_keys,
        "fuel_tanks": tanks,
        "surfaces": surfaces,
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"ACF: {args.acf}")
    for name, mass in masses.items():
        print(f"{name}: {mass['kg']:.2f} kg ({mass['lb']:.2f} lb)")
    print("CG raw:", report["cg_raw"])
    print("Payload station properties:", len(station_keys))
    print("Fuel capacity sum:", sum(tank["capacity_kg"] for tank in tanks), "kg")
    print("\nID | area XZ m2 | area YZ m2 | X min/max m | Z min/max m | ribs")
    for surface in surfaces:
        if not surface["ribs"]:
            print(f"{surface['surface']:2d} | no non-zero geometry")
            continue
        print(
            f"{surface['surface']:2d} | {surface.get('abs_area_xz_m2', 0):10.3f} | "
            f"{surface.get('abs_area_yz_m2', 0):10.3f} | "
            f"{surface['xyz_min_m'][0]:8.3f}/{surface['xyz_max_m'][0]:8.3f} | "
            f"{surface['xyz_min_m'][2]:8.3f}/{surface['xyz_max_m'][2]:8.3f} | "
            f"{[rib['source_rib'] for rib in surface['ribs']]}"
        )
    print(f"\nJSON: {args.output.resolve()}")


if __name__ == "__main__":
    main()
