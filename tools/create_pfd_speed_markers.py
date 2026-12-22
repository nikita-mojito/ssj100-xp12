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
img.resize((20, 20), Image.Resampling.LANCZOS).save(out / "green_dot_marker-1.png")

font = ImageFont.truetype("DejaVuSans-Bold.ttf", 17 * scale)
for filename, letter in (("s_speed_marker.png", "S"), ("f_speed_marker.png", "F")):
    img = Image.new("RGBA", (32 * scale, 20 * scale), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.line((1 * scale, 10 * scale, 13 * scale, 10 * scale), fill=green, width=2 * scale)
    d.text((23 * scale, 10 * scale), letter, font=font, fill=green, anchor="mm")
    img.resize((32, 20), Image.Resampling.LANCZOS).save(out / filename)
print("PFD speed markers created")
