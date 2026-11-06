"""Extract nearby static strings to identify the documented ACF payload schema."""
from pathlib import Path
import re

root = Path(__file__).resolve().parent.parent
data = (root / "docs/reference/Plane Maker.exe").read_bytes()
needles = (b"number stations", b"long station CG", b"Un-Labeled Station", b"m_station", b"station max")
lines = []
for needle in needles:
    for found in re.finditer(re.escape(needle), data):
        lines.append(f"=== {needle.decode()} at {found.start()} ===")
        start = max(0, found.start() - 5000)
        end = min(len(data), found.end() + 5000)
        for match in re.finditer(rb"[\x20-\x7e]{3,}", data[start:end]):
            text = match.group().decode("ascii")
            if len(text) <= 250:
                lines.append(f"{start + match.start()}: {text}")
out = root / "docs/analysis/plane_maker_station_context.txt"
out.write_text("\n".join(lines), encoding="utf-8")
print(f"Wrote {len(lines)} lines to {out}")
