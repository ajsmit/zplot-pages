"""Validate files, navigation, downloads and course contents without a server."""
from collections import Counter
import csv
from hashlib import sha256
from html.parser import HTMLParser
from pathlib import Path
import json, re, struct
from urllib.parse import urlsplit,unquote
from zipfile import ZipFile

class Check(HTMLParser):
    def __init__(self, path):
        super().__init__()
        self.links=[]
        self.ids=set()
        self.feed(path.read_text())
    def handle_starttag(self, tag, attrs):
        row = dict(attrs)
        if tag=='img':
            assert row.get('alt') or row['src'].endswith("mark.svg"),row
        if 'id' in row:
            self.ids.add(row['id'])
        for k in ('src','href'):
            if k in row:
                self.links.append(row[k])

pages={f.resolve():Check(f) for f in Path('.').rglob('*.html') if 'source' not in f.parts}
package = json.loads(Path("source/package.json").read_text())
version = package["version"]
assert package["revision"] == "v" + version or re.fullmatch(r"[0-9a-f]{40}", package["revision"])
for path in pages:
    assert f"<footer><span>zplot {version} ·" in path.read_text(), path
for name in ("design.html", "guide.html", "tutorials/t03.html"):
    refs = re.findall(r'v\d+\.\d+\.\d+(?:\.\d+)?|[0-9a-f]{40}', Path(name).read_text())
    assert package["revision"] in refs, (name, refs)
    for line in Path(name).read_text().splitlines():
        if "ref =" in line and "upgrade" in line and "never" in line:
            assert package["revision"] in line, (name, line)
for name, expected in {
    "course": {f"t{i:02}.R" for i in range(1, 16)},
    "examples": {f"e{i:03}.R" for i in range(1, 101)},
    "atlas": {f"m{i:02}.R" for i in range(1, 11)} | {"posters.sh"},
    "gallery": {row[0]+".R" for row in json.loads(Path("source/gallery.json").read_text())}
               | {"eddy_tracks.py"},
}.items():
    with ZipFile(name + ".zip") as archive:
        assert sorted(archive.namelist()) == sorted(expected), name
statement = Path('source/statement.txt').read_text().strip()
assert statement and statement in Path('README.md').read_text()
for name in ('index.html', 'guide.html', 'design.html'):
    introduction = Path(name).read_text().split('</h1>', 1)[1].lstrip()
    assert introduction.startswith(f'<p class="lead">{statement}</p>'), name
errors=[]
for path,c in pages.items():
    for link in c.links:
        p=urlsplit(link)
        if p.scheme in ('https','http','mailto'): continue
        target=(path.parent/unquote(p.path)).resolve() if p.path else path
        if target.is_dir(): target=target/'index.html'
        if not target.is_file() or (p.fragment and (target not in pages or p.fragment not in pages[target].ids)):
            errors.append((path.name,link))
assert not errors,errors[:20]
for k,n in [('m',10),('t',15),('e',100)]:
    files=list(Path('img').glob(k+'[0-9]*.png'))
    assert len(files)==n
    hashes=Counter(sha256(f.read_bytes()).digest() for f in files)
    assert max(hashes.values())==1
    if k in ('e', 'm'):
        section = 'examples' if k == 'e' else 'atlas'
        links = pages[Path(section, 'index.html').resolve()].links
        previews = [Path('thumb', f.name) for f in files]
        assert {p.name for p in previews} == {p.name for p in Path('thumb').glob(k+'*.png')}
        assert len({sha256(p.read_bytes()).digest() for p in previews}) == n
        for full, small in zip(files, previews):
            assert '../'+str(small) in links
            assert full.read_bytes() != small.read_bytes()
            script = Path('code', full.stem + '.R').read_text()
            match = re.search(r'zsave\(fig, "' + re.escape(full.name) +
                              r'", (\d+), (\d+), dpi = (\d+)\)', script)
            assert match, full
            width, height, dpi = map(int, match.groups())
            assert width < (252 if k == 'm' else 168), full
            pixels = struct.unpack('>II', full.read_bytes()[16:24])
            assert all(abs(mm * dpi / 25.4 - px) < 1
                       for mm, px in zip((width, height), pixels)), full
            for png in (full, small):
                with png.open('rb') as stream:
                    assert stream.read(8) == bytes.fromhex('89504e470d0a1a0a'), png
            assert '../'+str(full) in pages[Path(section,full.stem+'.html').resolve()].links
for i, lesson in enumerate(json.loads(Path('source/lessons.json').read_text()), 1):
    if len(lesson) <= 13:
        continue
    script = Path(f'code/t{i:02}.R').read_text()
    links = pages[Path(f'tutorials/t{i:02}.html').resolve()].links
    seen = set()
    for section in lesson[13]:
        image = Path(f'img/lesson{i:02}-{section["key"]}.png')
        assert image.name in script and '../' + str(image) in links, image
        data = image.read_bytes()
        assert data[:8] == bytes.fromhex('89504e470d0a1a0a'), image
        pixels = struct.unpack('>II', data[16:24])
        assert all(abs(section[axis] * 215 / 25.4 - px) < 1
                   for axis, px in zip(('width', 'height'), pixels)), image
        seen.add(sha256(data).digest())
    assert len(seen) == len(lesson[13])
for archive in Path('.').glob('*.zip'):
    with ZipFile(archive) as z:
        assert z.testzip() is None
        for item in z.namelist():
            assert Path('source' if item.endswith('.sh') else 'code',item).read_bytes()==z.read(item)
exports = Path('source/exports.txt').read_text().splitlines()
minimum_version = json.loads(Path("source/script-versions.json").read_text())
for script in Path("code").glob("*.R"):
    expected = (f"# Requires zplot {minimum_version[script.stem]} or later" if script.stem in minimum_version
                else f"# zplot version {version}")
    assert script.read_text().splitlines()[0] == expected, script
    assert "zpanels(" not in script.read_text(), script
assert {p.stem for p in Path("reference").glob("*.html")} == set(exports) | {"index"}
with Path("data/functions.csv").open() as f:
    assert sorted(row["function"] for row in csv.DictReader(f)) == sorted(exports)
incoming = set()
for name in exports:
    page = Path("reference", name + ".html").read_text()
    assert f'href="{name}.html"' not in page and 'href="#see-also"' in page, name
    before, _, example = page.partition('<h3 id="examples">Examples</h3>')
    assert "language-R" in example, name
    related = before.partition('<h3 id="see-also">See also</h3>')[2]
    targets = set(re.findall(r'href="(z\w+)\.html"', related))
    assert name not in targets and len(targets) >= 4 and targets.issubset(exports), (name,targets)
    incoming.update(targets)
    assert "../img/reference/" in example or "class='output'" in example, name
assert incoming == set(exports), set(exports) - incoming
used = {Path(link).name for path, page in pages.items() if path.parent.name == "reference"
        for link in page.links if link.startswith("../img/reference/")}
assert used == {p.name for p in Path("img/reference").glob("*.png")}, "Check the worked figures"
assert all(any(link.endswith("strokes.html") for link in page.links)
           for page in pages.values())
samples=set()
for head in ('stealth','triangle','open','curved'):
    for weight in ('light','standard','heavy'):
        data=Path(f'img/stroke-{head}-{weight}.png').read_bytes()
        assert struct.unpack('>II', data[16:24]) == (1680, 440)
        samples.add(sha256(data).digest())
assert len(samples) == 12
workshop = Path("tutorials/cape-town.html")
text = workshop.read_text()
assert package["version"] in text and "{{" not in text
assert all(f"../img/cape-{k}.png" in text for k in ("height", "coast", "city", "plan", "scale"))
with ZipFile("data/cape-preparation.zip") as archive:
    assert archive.testzip() is None
    for filename in ("README.md", "snapshot.sha256", "rebuild.R"):
        assert archive.read(filename) == Path("data/prepare", filename).read_bytes()
assert all(f"../img/{k}.png" in text and f"../print/{k}.pdf" in text for k in ("cyclades", "reservoirs"))
assert len(pages) == 10 + len(exports) + len(json.loads(Path("source/gallery.json").read_text())) + 125
for k in ("tybee", "field-section", "machiasport", "howard", "isobaths", "formations", "seabed", "folds"):
    text = Path(f"gallery/{k}.html").read_text()
    for name in (f"print/{k}.pdf", f"code/{k}.R", f"img/{k}.png"):
        assert "../" + name in text and Path(name).is_file(), name
for k, files in {"howard": ["print/howard-logs.pdf","img/howard-logs.png","code/howard.csv",
                              "data/howard.tif","data/howard-build.R"],
                 "seabed": ["print/seabed-A4.pdf","data/hawaii-maps.zip"],
                 "isobaths": ["print/isobaths-A4.pdf","data/hawaii-maps.zip"]}.items():
    text = Path(f"gallery/{k}.html").read_text()
    assert all("../"+name in text and Path(name).is_file() for name in files)
assert sha256(Path("data/howard.tif").read_bytes()).hexdigest() in Path("code/howard.R").read_text()
with Path("code/howard.csv").open() as stream:
    fractures = list(csv.DictReader(stream))
assert Counter(row["hole"] for row in fractures) == {"C-501": 4, "C-114": 15}
assert all(row["inside"] == "TRUE" and float(row["offset"]) <= 12 for row in fractures)
with Path("code/tybee.csv").open() as stream:
    records = list(csv.DictReader(stream))
assert len(records) == 4070
assert {row["panel"] for row in records} == {"1", "2"}
assert len({(r["id"], r["panel"]) for r in records}) == len(records)
assert all(r["datum"] == "Mean low water" for r in records)
assert all(float(r["depth"]) == float(r["label"]) for r in records if r["status"] == "placed")
with ZipFile("data/hawaii-maps.zip") as archive:
    assert set(archive.namelist()) == {"depth.tif", "island.gpkg"}
    assert archive.testzip() is None
for k in ("hawaii-depth", "hawaii-geology", "hawaii-profile"):
    text = Path(f"gallery/{k}.html").read_text()
    assert all("../" + name in text for name in (f"print/{k}.pdf", f"code/{k}.R", f"img/{k}-detail.png",
               "data/hawaii-maps.zip", "data/hawaii-build.R"))
    assert sha256(Path("data/hawaii-maps.zip").read_bytes()).hexdigest() in Path(f"code/{k}.R").read_text()
assert sha256(Path("data/hawaii-height.tif").read_bytes()).hexdigest() in Path("code/hawaii-profile.R").read_text()
print(len(pages),'pages and',sum(len(c.links) for c in pages.values()),'links and asset references checked locally.')

for side in ("east", "west"):
    profile = Path("gallery/hawaii-profile.html").read_text()
    for path in (f"img/hawaii-profile-{side}.png", f"print/hawaii-profile-{side}.pdf"):
        assert "../" + path in profile and Path(path).is_file()
