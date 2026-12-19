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

# Check each detail independently of the measurements returned by zsave().
# Tick centres give the scale on paper. Extract the paths drawn by Cairo
# to check the short colour segments and the gap between fault strokes.
def profile_detail(side, low, high, expected_interval):
    from tempfile import TemporaryDirectory
    path = f"print/hawaii-profile-{side}.pdf"
    page, = ElementTree.fromstring(subprocess.check_output(
        ["pdftotext", "-bbox", path, "-"])).findall(".//{*}page")
    mm = 25.4 / 72
    assert abs(float(page.get("width")) * mm - 210) < mm
    assert abs(float(page.get("height")) * mm - 180) < mm
    ticks = {"x": {}, "y": {}}
    for word in page.findall(".//{*}word"):
        if not word.text.replace(".", "").isdigit():
            continue
        value = float(word.text)
        if float(word.get("yMin")) > 425 and low <= value <= high:
            axis = "x"
        elif float(word.get("yMin")) > 270 and float(word.get("xMax")) < 48 and value >= 1000:
            axis = "y"
            value /= 1000
        else:
            continue
        ticks[axis][value] = (float(word.get(axis+"Min")) + float(word.get(axis+"Max"))) / 2

    def scale(points):
        a, b = min(points), max(points)
        return abs(points[b] - points[a]) / (b - a)

    with TemporaryDirectory() as tmp:
        subprocess.run(["pdftocairo", "-svg", path, tmp+"/page.svg"], check=True)
        paths = ElementTree.parse(tmp+"/page.svg").findall(".//{*}path")
    # Labels near the frame shift inwards to stay clear of the next axis.
    # Match each label to its printed tick before measuring the two scales.
    marks = {"x": [], "y": []}
    for line in paths:
        d = line.get("d", "").split()
        if len(d) != 6 or d[0] != "M" or d[3] != "L":
            continue
        x, y, x2, y2 = map(float, (d[1], d[2], d[4], d[5]))
        if y > 265 and abs(float(line.get("stroke-width", 0)) * mm - .21) < .001:
            if x == x2 and 3 < abs(y2 - y) < 7:
                marks["x"].append(x)
            if y == y2 and 3 < abs(x2 - x) < 7:
                marks["y"].append(y)
    for axis, labels in ticks.items():
        for value, centre in labels.items():
            tick = min(marks[axis], key=lambda t: abs(t - centre))
            assert abs(tick - centre) < 2, (axis, value, centre, tick)
            labels[value] = tick
    ratio = scale(ticks["y"]) / scale(ticks["x"])
    assert abs(ratio - 5) < .01, ratio
    assert (min(ticks["x"]), max(ticks["x"])) == (low, high)
    intervals, faults = [], []
    for line in paths:
        width = float(line.get("stroke-width", 0)) * mm
        coords = line.get("d", "").split()
        if not width or len(coords) < 6 or coords[0] != "M" or coords[-3] != "L":
            continue
        x, y, end = float(coords[1]), float(coords[2]), float(coords[-2])
        if y < 265 or x < 0 or end > 595:
            continue
        if abs(width - 1.8) < .001:
            intervals.append((end - x) * mm)
        if abs(width - .32) < .001 and x == end:
            faults.append((x * mm, width))
    assert abs(min(intervals) - expected_interval) < .02, intervals
    print(side, "vertical exaggeration %.4f, shortest complete interval %.3f mm" %
          (ratio, min(intervals)))
    if side == "east":
        assert len(faults) == 6
        gap = min(b - a - (wa + wb) / 2 for (a, wa), (b, wb) in zip(faults, faults[1:]))
        assert abs(gap - 5.84) < .02, gap
        print("Closest fault strokes separated by %.3f mm" % gap)

profile_detail("east", 119, 130, 1.45)
profile_detail("west", 65, 73, 2.14)
