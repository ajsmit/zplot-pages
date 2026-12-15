"""Validate files, navigation, downloads and course contents without a server."""
from collections import Counter
from hashlib import sha256
from html.parser import HTMLParser
from pathlib import Path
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
for archive in Path('.').glob('*.zip'):
    with ZipFile(archive) as z:
        assert z.testzip() is None
        for item in z.namelist():
            assert Path('source' if item.endswith('.sh') else 'code',item).read_bytes()==z.read(item)
assert len(pages)==306
print(len(pages),'pages and',sum(len(c.links) for c in pages.values()),'links and asset references checked locally.')
