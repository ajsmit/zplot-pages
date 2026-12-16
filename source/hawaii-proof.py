"""Check A3 dimensions and marginal grid spacing in the exported PDFs with Poppler."""
import subprocess
from xml.etree import ElementTree

def check(sheet, grid_metres, scale):
    path = f"print/hawaii-{sheet}.pdf"
    data = subprocess.check_output(["pdftotext", "-bbox", path, "-"])
    page, = ElementTree.fromstring(data).findall(".//{*}page")
    mm = 25.4 / 72
    for axis, expected in (("width", 297), ("height", 420)):
        # Cairo rounds the PDF page size down to whole points.
        assert abs(float(page.get(axis)) * mm - expected) < mm
    words = page.findall(".//{*}word")
    spacing = 1000 * grid_metres / scale
    for label, pos, count in (("E", "xMin", 5 if sheet=="depth" else 7),
                              ("N", "yMin", 7 if sheet=="depth" else 8)):
        # Only inspect the top and left margins. Spaced names include isolated E and N.
        ticks = sorted(float(w.get(pos)) * mm for w in words
                       if w.text == label and (90 < float(w.get("yMin")) < 120
                       if label == "E" else float(w.get("xMin")) < 30))
        assert len(ticks) == count
        errors = [abs(b - a - spacing) for a, b in zip(ticks, ticks[1:])]
        print(sheet, label, len(ticks), "ticks, greatest error %.4f mm" % max(errors))
        assert max(errors) < 0.1

check("depth", 50000, 1000000)
check("geology", 25000, 600000)

# Render details directly from the same PDFs at twice the web display density.
for sheet, x, y in (("depth", 1080, 2290), ("geology", 1420, 1940)):
    subprocess.run([
        "pdftoppm", "-r", "480", "-x", str(2*x), "-y", str(2*y),
        "-W", "1940", "-H", "1310", "-png", "-singlefile",
        f"print/hawaii-{sheet}.pdf", f"img/hawaii-{sheet}-detail"
    ], check=True)
