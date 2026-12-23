"""Create the F/CTL ground-only stabilizer takeoff band."""
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parents[1] / "cockpit_3d/generic/ECAM"
SIZE = (20, 64)
CENTER_Y = 32
PIXELS_PER_DEGREE = 25.0 / 12.0


def y_for_degrees(degrees: float) -> float:
    return CENTER_Y + degrees * PIXELS_PER_DEGREE


def make_band(lit: bool) -> None:
    image = Image.new("RGBA", SIZE, (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    color = (0, 255, 100, 255) if lit else (0, 125, 55, 255)
    # RLE 2.27.40 p.15: takeoff band from -6.0 to 0 degrees, right of scale.
    draw.rectangle((10, round(y_for_degrees(-6.0)), 13, round(y_for_degrees(0.0))), fill=color)
    image.save(OUT / ("FCTL_stab_takeoff_band-1.png" if lit else "FCTL_stab_takeoff_band.png"))


if __name__ == "__main__":
    make_band(False)
    make_band(True)
