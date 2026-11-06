"""Read-only inspection of ACF coordinates and Plane Maker station schema."""
from pathlib import Path
import json
import re
from tools.audit_acf import read_properties, number, FT_TO_M

root = Path(__file__).resolve().parent.parent
props = read_properties(root / "ssj-100.acf")
body_z = {}
for key, value in props.items():
    match = re.fullmatch(r"_body/(\d+)/_geo_xyz/\d+,\d+,2", key)
    if match:
        body_z.setdefault(int(match.group(1)), set()).add(number(props, key))
body = [
    {"body": index, "z_min_m": min(values) * FT_TO_M, "z_max_m": max(values) * FT_TO_M}
    for index, values in sorted(body_z.items())
]
strings = set()
data = (root / "docs/reference/Plane Maker.exe").read_bytes()
for match in re.finditer(rb"[\x20-\x7e]{4,}", data):
    text = match.group().decode("ascii")
    if re.search(r"station|payload", text, re.I):
        strings.add(text)
report = {"body_longitudinal_extents": body, "plane_maker_strings": sorted(strings)}
out = root / "docs/analysis/acf_balance_inspection.json"
out.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
print(json.dumps(report, ensure_ascii=False, indent=2))
