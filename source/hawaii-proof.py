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
    for label, pos, count in (("E", "xMin", {"depth":5, "geology":7, "profile":9}[sheet]),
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
check("profile", 25000, 800000)

# Compare 100 km on the distance axis with 4 km on the elevation axis.
pdf = "print/hawaii-profile.pdf"
words = ElementTree.fromstring(subprocess.check_output(["pdftotext", "-bbox", pdf, "-"])).findall(".//{*}word")
def centre(label, axis):
    pos = "x" if axis == "x" else "y"
    matches = [w for w in words if w.text == label and
               (float(w.get("yMin")) > 1080 if axis == "x" else
                885 < float(w.get("yMin")) < 1050 and float(w.get("xMax")) < 80)]
    word, = matches
    return (float(word.get(pos+"Min")) + float(word.get(pos+"Max"))) / 2
horizontal = centre("200","x") - centre("100","x")
vertical = centre("0","y") - centre("4000","y")
ratio = (vertical/4) / (horizontal/100)
assert abs(ratio - 5) < 0.01, ratio
print("Measured vertical exaggeration %.4f" % ratio)
subprocess.run(["pdftoppm", "-r", "200", "-x", "65", "-y", "2390", "-W", "2210", "-H", "755",
                "-png", "-singlefile", pdf, "img/hawaii-profile-detail"], check=True)

# Render details directly from the same PDFs at twice the web display density.
for sheet, x, y in (("depth", 1080, 2290), ("geology", 1420, 1940)):
    subprocess.run([
        "pdftoppm", "-r", "480", "-x", str(2*x), "-y", str(2*y),
        "-W", "1940", "-H", "1310", "-png", "-singlefile",
        f"print/hawaii-{sheet}.pdf", f"img/hawaii-{sheet}-detail"
    ], check=True)
