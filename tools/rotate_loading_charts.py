from pathlib import Path
from PIL import Image
import pypdfium2 as pdfium

root = Path(__file__).resolve().parent.parent
pdf = pdfium.PdfDocument(root / "docs/reference/RLE_Rossiya_R57_TR05.pdf")
out_dir = root / "docs/extracted/RLE_loading_pages"
for page_number in (705, 706):
    image = pdf[page_number - 1].render(scale=6.0).to_pil().convert("RGB")
    rotated = image.transpose(Image.Transpose.ROTATE_270)
    path = out_dir / f"{page_number}_rotated.png"
    rotated.save(path, format="PNG", optimize=True)
    print(page_number, rotated.size, path.stat().st_size)
