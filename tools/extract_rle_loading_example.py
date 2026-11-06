from pathlib import Path
from pypdf import PdfReader
import pypdfium2 as pdfium

root = Path(__file__).resolve().parent.parent
source = root / "docs/reference/RLE_Rossiya_R57_TR05.pdf"
out_dir = root / "docs/extracted/RLE_loading_pages"
out_dir.mkdir(parents=True, exist_ok=True)
reader = PdfReader(source)
pdf = pdfium.PdfDocument(source)
for page_number in (704, 705, 706):
    text = reader.pages[page_number - 1].extract_text() or ""
    text_path = out_dir / f"{page_number}.txt"
    text_path.write_text(text, encoding="utf-8")
    bitmap = pdf[page_number - 1].render(scale=3.0)
    image = bitmap.to_pil().convert("RGB")
    image_path = out_dir / f"{page_number}_high.png"
    image.save(image_path, format="PNG", optimize=True)
    print(page_number, len(text), image_path.stat().st_size)
