"""Collect the illustrated package examples from the adjacent release checkout."""
import json,re,shutil,subprocess
from pathlib import Path
pkg=Path('../zplot')
src=pkg/'tools/review'
template=(pkg/'tools/tracker.template.html').read_text()
figures=json.loads(template.split('const figures = ')[1].split('];')[0]+']')
figures += [['linked-monochrome','Monochrome events','Linked thermal events in greyscale'],
            ['diagnostics','Linear models','Residuals, fitted values and leverage for the cars data']]
mapping={}
for script,keys in {
 'gallery09':'scenes distributions routes rain',
 'gallery':'earth ocean sequence atmosphere depth observations',
 'gallery05':'thermal-events terrain swath weather dunes',
 'gallery07':'linked-monochrome linked-scientific special diagnostics',
 'earth':'agulhas-bank victoria fiji',
 'aspect':'contours aspect','bands':'bands band-masks','land':'climate southern-africa',
 'layers':'layers frame','geology05':'geology'}.items():
    for k in keys.split(): mapping[k]=script
assert {f[0] for f in figures}=={p.stem for p in (pkg/'man/figures').glob('*.png')}
for key,title,alt in figures:
    name=mapping.get(key,key)
    code=(pkg/'tools/gallery.R' if name=='gallery' else src/(name+'.R')).read_text()
    code=code.replace('source("tools/review/map-data.R")',(src/'map-data.R').read_text())
    if key=='explorer':
        code=code.split('if (interactive())')[0]+(Path('source/explorer-actions.R')).read_text()
    code='dir.create("man/figures", recursive=TRUE, showWarnings=FALSE)\n'+code
    Path('code',name+'.R').write_text(code)
    shutil.copy(pkg/'man/figures'/f'{key}.png','img')
for name in ['eddy_tracks.py','linked-godas.R','recipes09.R','proofs09.R']:
    shutil.copy(src/name,'code')
Path('source/gallery.json').write_text(json.dumps([r+[mapping.get(r[0],r[0])] for r in figures],ensure_ascii=False,indent=2))
text=(pkg/'README.md').read_text()
text=text[text.index('## Start with R'):text.index('## Reproduce the gallery')]
text=re.sub(r'The \[comparison with other plotting libraries\].+','This section introduces the main additions in version 1.0.0. If you would like to know how **zplot** compares with other plotting packages, see the [design notes](design.html).',text)
text=text.split(' See the [five-current figure]')[0]+('\n\n## Climate classes and sites'+text.split('## Climate classes and sites')[1])
text=text.replace('tools/review/','code/').replace('tools/gallery.R','code/gallery.R').replace('man/figures/','img/')
text=text.replace('https://github.com/ajsmit/rzarr','https://ajsmit.github.io/rzarr-pages/')
text=text.replace('Install **sf** and **Shiny**, and run `source("code/explorer.R")` from the checkout.', 'Install **sf** and **Shiny**, run `source("code/explorer.R")` in your copy of the website repository, and then run `print(zstudio(example_session))`.')
text=text.replace('remotes::install_github("ajsmit/zplot", upgrade','remotes::install_github("ajsmit/zplot", ref = "v1.0.0", upgrade')
Path('source/guide.md').write_text(text)
subprocess.run(['Rscript','--vanilla','source/import.R'],check=True)
