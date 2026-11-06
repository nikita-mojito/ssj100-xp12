"""Numerical checks for the provisional 108-seat RRJ-95B balance model.

Documented: B structural limits, RLE index formula, cargo/zone indices, AFM CG.
Provisional: 87Y example OEW applied to the 108-seat simulator configuration,
108-seat zone capacities, proportional zone/cabin loading, aggregate tank arms.
This test does not run X-Plane or validate its native CG readback.
"""
from pathlib import Path
import json
import math

LB_PER_KG = 1.0 / 0.45359237
FT_PER_M = 1.0 / 0.3048
OEW_KG = 30723.0
EMPTY_CG_MAC = 14.0
MAC_M = 3.063
DATUM_M = 15.24
PAX_MASS_KG = 95.0
PAX_CAPACITIES = [15, 25, 25, 25, 18]
PAX_ARMS_M = [-6.25, -2.50, 1.25, 3.75, 20.0 / 3.0]
HOLD_CAPACITIES_KG = [1945.0, 2255.0]
SECTION_CAPACITIES_KG = [590.0, 580.0, 775.0, 580.0, 775.0, 440.0, 460.0]
SECTION_X_M = [7.54, 9.44, 11.24, 18.49, 20.24, 22.04, 23.24]
HOLD_X_M = [
    sum(m * x for m, x in zip(SECTION_CAPACITIES_KG[:3], SECTION_X_M[:3])) / 1945.0,
    sum(m * x for m, x in zip(SECTION_CAPACITIES_KG[3:], SECTION_X_M[3:])) / 2255.0,
]
HOLD_ARMS_M = [x - DATUM_M for x in HOLD_X_M]
FULL_FUEL_KG = [4419.0, 2796.0, 2796.0, 1158.0, 1158.0]
USABLE_FUEL_KG = 12292.0
TANK_RATIOS = [m / sum(FULL_FUEL_KG) for m in FULL_FUEL_KG]
TANK_ARMS_M = [-0.50, -0.40, -0.40, 0.20, 0.20]
MTOW_KG, MTW_KG, MZFW_KG, MLW_KG = 45880.0, 46055.0, 40000.0, 41000.0
FWD_POINTS = [(27400, 14.30), (27830, 11.97), (41000, 12.0), (46055, 12.0)]
AFT_POINTS = [(27400, 17.30), (29400, 29.10), (30150, 33.40), (32600, 35.0),
              (36730, 35.0), (37500, 36.05), (41000, 36.0), (42184, 35.95),
              (43700, 34.35), (45880, 32.10), (46055, 32.0)]
ZFW_AFT_POINTS = [(27400, 17.30), (29400, 29.10), (35830, 30.96),
                  (39150, 32.58), (40000, 31.70)]


def interpolate(points, mass):
    if mass < points[0][0] or mass > points[-1][0]:
        return None
    for (m0, v0), (m1, v1) in zip(points, points[1:]):
        if m0 <= mass <= m1:
            return v0 + (v1 - v0) * (mass - m0) / (m1 - m0)
    raise AssertionError("unreachable")


def cg_from_index(mass, index):
    return (55.8 + 100000.0 * (index - 30.0) / mass) / MAC_M


def allocate_passengers(count):
    raw = [count * cap / 108.0 for cap in PAX_CAPACITIES]
    result = [math.floor(v) for v in raw]
    remainder = count - sum(result)
    order = sorted(range(5), key=lambda i: (-(raw[i] - result[i]), i))
    for i in order[:remainder]:
        result[i] += 1
    assert sum(result) == count
    assert all(0 <= n <= cap for n, cap in zip(result, PAX_CAPACITIES))
    return result


def balance(pax_count, cargo_kg, fuel_kg):
    counts = allocate_passengers(pax_count)
    pax_mass = [n * PAX_MASS_KG for n in counts]
    cargo = [cargo_kg * HOLD_CAPACITIES_KG[0] / 4200.0,
             cargo_kg * HOLD_CAPACITIES_KG[1] / 4200.0]
    payload = sum(pax_mass) + sum(cargo)
    empty_index = OEW_KG * (MAC_M * EMPTY_CG_MAC - 55.8) / 100000.0 + 30.0
    payload_index = sum(m * arm / 1000.0 for m, arm in zip(pax_mass, PAX_ARMS_M))
    payload_index += sum(m * arm / 1000.0 for m, arm in zip(cargo, HOLD_ARMS_M))
    tank_arm = sum(r * arm for r, arm in zip(TANK_RATIOS, TANK_ARMS_M))
    fuel_index = fuel_kg * tank_arm / 1000.0
    zfw = OEW_KG + payload
    ramp = zfw + fuel_kg
    return {
        "pax_counts": counts, "payload_kg": payload, "zfw_kg": zfw,
        "ramp_kg": ramp, "zfw_cg_mac": cg_from_index(zfw, empty_index + payload_index),
        "ramp_cg_mac": cg_from_index(ramp, empty_index + payload_index + fuel_index),
        "within_limits": (
            payload <= 12245.0 and zfw <= MZFW_KG and fuel_kg <= USABLE_FUEL_KG
            and ramp <= MTW_KG
            and interpolate(FWD_POINTS, zfw) <= cg_from_index(zfw, empty_index + payload_index) <= interpolate(ZFW_AFT_POINTS, zfw)
            and interpolate(FWD_POINTS, ramp) <= cg_from_index(ramp, empty_index + payload_index + fuel_index) <= interpolate(AFT_POINTS, ramp)
        ),
    }


def close(actual, expected, tolerance, label):
    assert abs(actual - expected) <= tolerance, (label, actual, expected, tolerance)


def main():
    close(sum(TANK_RATIOS), 1.0, 1e-12, "tank ratio sum")
    close(sum(PAX_CAPACITIES), 108, 0, "seat count")
    close(cg_from_index(30723.0, 26.1), 14.0, 0.10, "RLE OEW example; chart indices are rounded")
    # RLE PDF 705: 57 occupants, 1,400 kg baggage in documented sections.
    pax_counts = [12, 10, 10, 10, 15]
    pax_index = sum(n * 80.0 * arm / 1000.0 for n, arm in zip(pax_counts, PAX_ARMS_M))
    cargo_masses = [0, 0, 400, 300, 300, 200, 200]
    cargo_index = sum(m * (x - DATUM_M) / 1000.0 for m, x in zip(cargo_masses, SECTION_X_M))
    empty_index = OEW_KG * (MAC_M * EMPTY_CG_MAC - 55.8) / 100000.0 + 30.0
    close(cg_from_index(36683.0, empty_index + pax_index + cargo_index), 21.7, 0.15, "RLE ZFW example")
    for count in range(109):
        balance(count, 0.0, 0.0)
    assert not balance(108, 0.0, 0.0)["within_limits"], "95 kg/pax must trigger MZFW with provisional OEW"
    assert balance(80, 1000.0, 5000.0)["within_limits"]
    assert not balance(50, 4200.0, 13000.0)["within_limits"]
    assert not balance(50, 4200.0, 8000.0)["within_limits"], "overweight case must be rejected"
    report = {
        "conversions": {
            "oew_lb": OEW_KG * LB_PER_KG, "mtow_lb": MTOW_KG * LB_PER_KG,
            "usable_fuel_lb": USABLE_FUEL_KG * LB_PER_KG,
            "pax_station_max_lb": [n * PAX_MASS_KG * LB_PER_KG for n in PAX_CAPACITIES],
            "hold_station_max_lb": [m * LB_PER_KG for m in HOLD_CAPACITIES_KG],
        },
        "station_z_ft": [(x - DATUM_M) * FT_PER_M for x in [v + DATUM_M for v in PAX_ARMS_M] + HOLD_X_M],
        "hold_x_m": HOLD_X_M, "tank_ratios": TANK_RATIOS,
        "tank_usable_capacity_kg": [USABLE_FUEL_KG * r for r in TANK_RATIOS],
        "tank_z_ft": [arm * FT_PER_M for arm in TANK_ARMS_M],
        "full_fuel_native_index": USABLE_FUEL_KG * sum(r * a for r, a in zip(TANK_RATIOS, TANK_ARMS_M)) / 1000.0,
        "rle_reference_reconstruction": {"payload_index": pax_index + cargo_index, "documented": 7.8},
        "example_80_pax": balance(80, 1000.0, 5000.0),
        "full_108_pax_at_95kg": balance(108, 0.0, 0.0),
        "verification_scope": "Python model only; native X-Plane readback and flight behavior remain unverified.",
    }
    out = Path(__file__).resolve().parent.parent / "docs/analysis/balance_test_results.json"
    out.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(report, ensure_ascii=False, indent=2))
    print("All numerical balance checks passed.")


if __name__ == "__main__":
    main()
