from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

out = Path("cockpit_3d/generic/PFD")
green = (0, 255, 80, 255)
scale = 4

# Native tape: 3.5 px/kt. Keep the full ±35 kt travel plus the 20 px marker
# inside the clipping window, so the dot is never cut off near the tape edges.
img = Image.new("RGBA", (40, 266), (0, 0, 0, 0))
img.save(out / "green_dot_marker.png")

# The -1 overlay is the actual moving pointer, filled and fully opaque.
img = Image.new("RGBA", (20 * scale, 20 * scale), (0, 0, 0, 0))
d = ImageDraw.Draw(img)
d.ellipse((3 * scale, 3 * scale, 16 * scale, 16 * scale), fill=green)
d.ellipse((6 * scale, 6 * scale, 13 * scale, 13 * scale), fill=(0, 0, 0, 0))
img.resize((20, 20), Image.Resampling.LANCZOS).save(out / "green_dot_marker-1.png")

# S/F use the original SSJ geometry: a short horizontal line and a green
# letter on a 44 x 25 native-instrument tile. Render at 4x for clean edges.
for name, letter in (("s_speed_marker", "S"), ("f_speed_marker", "F")):
    base = Image.new("RGBA", (44, 270), (0, 0, 0, 0))
    base.save(out / f"{name}.png")

    img = Image.new("RGBA", (44 * scale, 25 * scale), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.line((10 * scale, 13 * scale, 22 * scale, 13 * scale), fill=green, width=2 * scale)
    font = ImageFont.truetype("DejaVuSans-Bold.ttf", 14 * scale)
    d.text((29 * scale, 13 * scale), letter, font=font, fill=green, anchor="mm")
    img.resize((44, 25), Image.Resampling.LANCZOS).save(out / f"{name}-1.png")
print("PFD speed markers created")

# Repeated red tiles extend the native overspeed indication throughout the
# visible tape. Each tile is positioned independently by speed_reference.lua.
img = Image.new("RGBA", (20, 20), (0, 0, 0, 0))
d = ImageDraw.Draw(img)
d.rectangle((12, 6, 18, 14), fill=(255, 45, 20, 255))
img.save(out / "overspeed_marker-1.png")
Image.new("RGBA", (20, 266), (0, 0, 0, 0)).save(out / "overspeed_marker.png")

# The low-speed red band uses the same native tape geometry, but its tiles
# run downward from the current configuration's VSR. No native-tape mask.
img.save(out / "stall_marker-1.png")
Image.new("RGBA", (20, 266), (0, 0, 0, 0)).save(out / "stall_marker.png")
