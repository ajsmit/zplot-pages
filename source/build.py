"""Build the website from the rendered examples and R help files."""
from pathlib import Path
import csv, html, json, re, subprocess, zipfile

esc = html.escape
def load(name):
    return json.loads(Path('source', name+'.json').read_text())

entries = sorted(load('index'),key=lambda e:e['key'])
lessons = load('lessons')
library = load('gallery')
package = load('package')
statement = esc(Path('source/statement.txt').read_text().strip())
statement_html = f'<p class="lead">{statement}</p>'
exports = Path('source/exports.txt').read_text().split()
groups = ['Make and compare plots','Select and check observations','Apply and publish']
nav = [('tutorials/','Tutorials'),('examples/','Examples'),('atlas/','Atlas'),('gallery/','Gallery'),('reference/','Reference'),('design.html','Design')]
def page(file,title,body,active=''):
    root = '../' * file.count('/')
    links = ''
    for url,label in nav:
        state = ' aria-current="page"' if active==label else ''
        links += f'<a href="{root}{url}index.html"{state}>{label}</a>' if url.endswith('/') else f'<a href="{root}{url}"{state}>{label}</a>'
    description = f'<meta name="description" content="{statement}">\n' if file == 'index.html' else ''
    doc = f'''<!doctype html>
<html lang="en-GB"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
{description}<title>{esc(title)} · zplot</title><link rel="icon" href="{root}mark.svg" type="image/svg+xml">
<link rel="stylesheet" href="{root}style.css"><script defer src="{root}site.js"></script></head>
<body><header><nav aria-label="Main"><a class="logo" href="{root}index.html"><img src="{root}mark.svg" alt="">zplot</a>
<div class="links">{links}</div></nav></header>
<main>{body.replace('@root/',root)}</main>
<footer><span>zplot {package["version"]} · Albertus J. Smit</span><div class="row"><a href="{root}guide.html">Package guide</a>
<a href="{root}strokes.html">Stroke settings</a><a href="{root}design.html#installation">Installation</a><a href="{root}design.html#sources">Data and credits</a>
<a href="https://github.com/ajsmit/zplot-pages">Website source</a></div></footer></body></html>'''
    Path(file).write_text(doc+'\n')

def search(items,placeholder):
    choices = ''.join(f'<option>{esc(g)}</option>' for g in dict.fromkeys(items))
    selector = f'<select aria-label="Filter by topic"><option value="">All topics</option>{choices}</select>' if choices else ''
    return f'''<div class="row search"><input type="search" placeholder="{placeholder}" aria-label="{placeholder}">{selector}<button>Clear</button><output aria-live="polite"></output></div>'''

def code(text,language='r'):
    return markdown(f'```{language}\n{text.strip()}\n```')
def picture(k,title,caption='',number=1):
    if caption: caption=f'<figcaption>Figure {number}: {esc(caption)}</figcaption>'
    return f'<figure><a href="@root/img/{k}.png"><img src="@root/img/{k}.png" alt="{esc(title)}"></a>{caption}</figure>'

def markdown(text):
    body=subprocess.check_output(['pandoc','--from=gfm','--to=html5','--wrap=none'],input=text,text=True)
    # Keep the syntax classes and remove the line anchors, which repeat on a page.
    return re.sub(r'<a href="#cb[^>]*></a>|(?<=<span) id="cb[^"]*"|(?<=<div class="sourceCode") id="cb[^"]*"','',body)
def download(name,text="Download R script"):
    return f'<a class="button" href="@root/{name}" download>{text} ↓</a>'

def pager(items,i):
    def link(j,left):
        if not 0<=j<len(items): return '<span></span>'
        k,t=items[j]
        return f'<a href="{k}.html">'+('← ' if left else '')+esc(t)+('' if left else ' →')+'</a>'
    return '<div class="pager">'+link(i-1,True)+link(i+1,False)+'</div>'

def intro(k,title,note):
    return f'<span class="tag">{esc(k)}</span><h1>{esc(title)}</h1><p class="lead">{esc(note)}</p>'

def functions(text):
    return sorted(set(re.findall(r'\b(z[a-z_]+)\s*\(',text)) & set(exports))

def depends(text):
    packages=sorted(set(re.findall(r'\b(\w+)::|\blibrary\((\w+)\)',text)))
    return sorted({a or b for a,b in packages if (a or b) not in ('stats','tools','datasets','zplot','utils','grDevices')})

def see(text):
    return ' &nbsp; '.join(f'<a href="@root/reference/{fn}.html"><code>{fn}()</code></a>' for fn in functions(text))

def card(key,section,tag,title,note='',words='',group=''):
    folder = 'thumb' if section in ('atlas', 'examples') else 'img'
    data = esc(' '.join([key,tag,title,note,words]).lower())
    note = f'<p>{esc(note)}</p>' if note else ''
    return f'''<a class="card" data-search="{data}" data-group="{esc(group)}" href="@root/{section}/{key}.html">
<img src="@root/{folder}/{key}.png" loading="lazy" alt="{esc(title)}"><span class="tag">{esc(tag)}</span><strong>{esc(title)}</strong>{note}</a>'''

def scriptbox(k,script,alt,extra=''):
    path='code/'+script+'.R'
    text=Path(path).read_text()
    deps=depends(text)
    if k == 'latex-maths': deps.append('latex2exp')
    req = 'You will also need '+esc(', '.join(deps))+'. ' if deps else ''
    if text.startswith("# Requires zplot "):
        req = esc(text.splitlines()[0][2:]) + '. See the <a href="@root/design.html#installation">installation instructions</a>. ' + req
    return picture(k,alt)+extra+f'''<div class="tools">{download(path)}{download('img/'+k+'.png','PNG')}</div>
<details id="code"><summary>Show R code</summary>{code(text)}</details>
<p class="fine">{req}The script saves the figure in your working directory. See <a href="@root/design.html#installation">installation and optional packages</a>.</p>
<div class="row">{see(text)}</div>'''

# The Cape Town lesson uses the same source blocks as the gallery download.
def cape_lesson():
    script = Path('code/peninsula.R').read_text()
    starts = {
        'input': '# zplot version', 'grid': 'r <- zmap_data(', 'relief': 'levels <- seq(',
        'coast': '# Coastal tints', 'network': '# Draw tracks', 'symbols': '# Use the source coordinates',
        'names': '# Place names', 'landmarks': '# OpenStreetMap landmarks',
        'detail': '# A larger scale', 'sheet': '# Compose the printed sheet',
        'export': '# Export both',
    }
    offsets = [script.index(start) for start in starts.values()] + [len(script)]
    assert offsets == sorted(offsets) and offsets[0] == 0
    blocks = {k: script[a:b] for k, a, b in zip(starts, offsets, offsets[1:])}
    blocks['proofs'] = Path('source/peninsula-proofs.R').read_text()
    blocks['scale'] = Path('source/peninsula-scale.R').read_text()
    blocks['rebuild'] = Path('data/prepare/rebuild.R').read_text()
    lesson = Path('source/cape-town.md').read_text()
    assert sorted(re.findall(r'{{code:(\w+)}}', lesson)) == sorted(blocks)
    for k, source in blocks.items():
        snippet = '```r\n' + source.strip() + '\n```'
        if k == 'rebuild':
            snippet = '<details>\n<summary>Show the complete R reconstruction</summary>\n\n' + snippet + '\n\n</details>'
        if k == 'names':
            snippet = '<details>\n<summary>Show the regional name placements</summary>\n\n' + snippet + '\n\n</details>'
        lesson = lesson.replace('{{code:'+k+'}}', snippet)
    body = markdown(lesson)
    figures = re.findall(r'<p>{{figure:([\w-]+)\|(.+?)}}</p>', body)
    assert len(figures) == 9, figures
    for n,(k,caption) in enumerate(figures, 1):
        body = body.replace('<p>{{figure:'+k+'|'+caption+'}}</p>', picture(k, html.unescape(caption), html.unescape(caption), n))
    headings = re.findall('<h2 id="([^"]+)">([^<]+)</h2>', body)
    assert len(headings) >= 12 and '{{' not in body
    side = '<span class="tag">Cape Town</span>' + ''.join(f'<a href="#{key}">{heading}</a>' for key,heading in headings)
    title = 'Map Cape Town and Table Mountain'
    lead = 'How do we show the relief of a mountain and the streets at its foot on one A3 sheet? Start with a grid of elevations, add the transport network and draw a larger plan of the City Bowl.'
    tools = '<div class="tools">'+download('code/peninsula.R')+download('data/peninsula.zip','Map data')+download('print/peninsula.pdf','A3 print')+download('data/cape-preparation.zip','Rebuild in R')+'</div>'
    text = '<div class="book"><aside>'+side+'</aside><article>'+intro('Cartography   /   zplot '+package['version'], title, lead)
    text += tools + body + tools + '<div class="row">'+see(script)+'</div></article></div>'
    page('tutorials/cape-town.html', title, text, 'Tutorials')

cape_lesson()

# The course
tb=['04-data-in-R','06-graphics','04-data-in-R','14-tidier','08-brewing','04-data-in-R','07-faceting','09-mapping','10-mapping_style','08-brewing','09-mapping','06-graphics','07-faceting','04-data-in-R','10-mapping_style']
lesson_list=[(f't{i:02}',l[0]) for i,l in enumerate(lessons,1)]
outline=''
for i,(k,title) in enumerate(lesson_list):
    if i%5==0: outline+=f'<span class="tag">{groups[i//5]}</span>'
    outline+=f'<a href="@root/tutorials/{k}.html">{i+1:02} &nbsp; {esc(title)}</a>'
summary=intro('A practical course','Scientific graphics in 15 lessons','Start with a complete plot from zplot(). Use zlabels() to explain the quantities, zmark() to locate observations and zfigure() to compare panels. Follow a measurement through a map, a section and a time series before saving a figure for a paper.')
summary+='<div class="tools"><a class="button primary" href="t01.html">Start lesson 1 →</a>'+download('course.zip','All lesson scripts')+'<a href="../design.html#installation">Get set up</a></div>'
study = [
    ("Give the field coordinates and label the result", "zplot zlabels zaxes zisolines"),
    ("Draw observations in order and compare the two panels", "zmark zfigure"),
    ("Select a station, mark a date and compare records", "znear zdescribe ztarget zgroups zreference"),
    ("Describe the survey grid and its reference system", "zmesh zdeclare"),
    ("Compare intervals and convert measurements", "zbands zconvert"),
    ("Inspect dimensions before selecting a section", "zinspect"),
    ("Project the temperature field", "zmap"),
    ("Draw a base map, add features and place names", "zbasemap zcartography zlayer znames"),
    ("Sample a transect or show a terrain profile", "ztransect zprofile"),
    ("Compare distributions and show uncertainty", "zdistribution zribbon"),
    ("Draw the velocity components", "zvectors"),
    ("Define depth and estimate the temperature gradient", "zcoord zfit"),
    ("Write a quantity with mathematical units", "zlabel"),
    ("Arrange complete views and add a profile as an inset", "zlayout zinset"),
    ("Choose a style, check the printed dimensions and save", "zstyles zstyle zformat zoutput zproof zsave"),
]
with Path("data/functions.csv").open() as stream:
    core = {row["function"] for row in csv.DictReader(stream) if row["tier"] == "core"}
assigned = [fn for _, names in study for fn in names.split()]
assert len(study) == len(lessons) and len(assigned) == len(set(assigned)) and set(assigned) == core
summary += f'<details id="core"><summary>Find a worked example for each of the {len(core)} core functions</summary>'
summary += '<p>Choose a lesson by the question you want to answer. Each function link opens a worked example. Explore the related techniques as you need them for your data.</p>'
for number, (aim, names) in enumerate(study, 1):
    script = Path(f"code/t{number:02}.R").read_text()
    missing = set(names.split()) - set(functions(script))
    assert not missing, (number, missing)
    summary += f'<p><a href="t{number:02}.html">{number:02} · {esc(aim)}</a><br>' + see(" ".join(fn+"()" for fn in names.split())) + '</p>'
summary += '</details>'
summary += '<div class="callout"><h3><a href="cape-town.html">Cartography workshop · Cape Town and Table Mountain</a></h3><p>Work from a grid of elevations to an A3 sheet with labelled contours, railways and a street plan. Includes the R script and data.</p></div>'
for i,l in enumerate(lessons):
    k,title=lesson_list[i]
    lead,_,opening=l[1].partition('\n\n')
    if i%5==0: summary+=f'<h2>{groups[i//5]}</h2><div class="grid">'
    summary+=card(k,'tutorials',f'Lesson {i+1:02}',title,lead.split('?')[0]+'?' if '?' in lead else lead.split('. ')[0]+'.')
    if i%5==4: summary+='</div>'
    side=outline.replace(f'{k}.html"',f'{k}.html" aria-current="page"')
    deps=depends(Path('code',k+'.R').read_text())
    setup=f'<p class="fine">For this lesson you need zplot{(" and the optional packages "+", ".join(deps)) if len(deps)>1 else " and "+deps[0] if deps else ""}. <a href="../design.html#installation">Setup instructions</a></p>'
    sections = l[13] if len(l) > 13 else []
    extra = ''
    if k == "t03":
        setup = (f'<p class="fine"><a href="../design.html#installation">Install zplot {package["version"]}</a> to run the full lesson. '
                 'Jump to <a href="#comparisons">choosing panels</a> or <a href="#meridian">the OSTIA time series</a>.</p>')
        extra = '<h2 id="comparisons">Compare stations, maps and profiles</h2>'
        extra += markdown('''How would you choose stations to measure the speed of the patch? We can keep the same dates for each station and draw all the records with one call to `zplot()`.

| What do you want to draw? | Argument in `zplot()` |
| --- | --- |
| One map for day 6 | `at = list(time = 6)` |
| One map for the sixth position in the time dimension | `index = list(time = 6)` |
| One map for every selected day | `at = list(time = list(3, 6, 9))` |
| One map for each selected position in the array | `index = list(time = c(3, 6, 9))` |
| The interval from day 3 to day 9, including both days | `at = list(time = c(3, 9))` with a station selection |
| One panel per northing with a line for each easting | `at = list(y = list(8, 10), x = c(10, 12)), group = "x"` |
| One record for each pair of coordinates | `locations = sites` |
| All the station records on common axes | `locations = sites, layout = "overlay"` |

Use `zfigure()` to arrange plots you made separately, as we did with the map and the time series above.

Run the examples in order with the array `a` and coordinates `xy` from above. For the [Angola–Benguela front](#meridian), you can start with `library(zplot)` and the **rzarr** package. The two locator maps also need **sf** and **maps**.''')
        extra += f'<details><summary>Install zplot {package["version"]} for these comparisons</summary>'
        extra += markdown("With access to the private repository, run the following code in a fresh R session. The [setup instructions](../design.html#installation) explain how to install **remotes** and **Rcpp**.")
        extra += code(f'''remotes::install_github(
  "ajsmit/zplot", ref = "{package["revision"]}", upgrade = "never"
)
library(zplot)
stopifnot("zlabels" %in% getNamespaceExports("zplot"))''')
        extra += '</details><details><summary>Choose a comparison</summary><ul>'
        extra += ''.join(f'<li><a href="#{s["key"]}">{esc(s["heading"])}</a></li>' for s in sections)
        extra += '</ul></details>'
    if sections and k != "t03":
        extra += "<h2>Try a related question</h2><p>These examples use the objects you created above. You can continue to the next lesson after the main exercise.</p>"
    for number, section in enumerate(sections, 2):
        extra += f'<h2 id="{section["key"]}">{esc(section["heading"])}</h2>'
        extra += markdown(section['lead']) + code(section['code'])
        extra += picture(f'lesson{i+1:02}-{section["key"]}', section['caption'], section['caption'], number)
        extra += markdown(section['after'])
    aim, names = study[i]
    related_help = see(" ".join(fn+"()" for fn in names.split()))
    other = set(functions(Path("code", k+".R").read_text())) - set(names.split())
    other_help = see(" ".join(fn+"()" for fn in other))
    plot_steps = ""
    for j, (heading, explanation, body) in enumerate(l[7], 1):
        if j == len(l[7]) and "zsave(" not in body:
            body += "\nprint(fig)"
        plot_steps += f'<h3 id="step-{j}">{j}. {esc(heading)}</h3>' + markdown(explanation) + code(body)
    content=f'''<div class="book"><aside>{side}</aside><article>
{intro(f'Lesson {i+1:02} of 15   /   '+groups[i//5],title,lead)}{markdown(opening)}{setup}
<h2>{esc(l[2])}</h2><p class="fine">Data preparation in R</p>{markdown(l[3])}{code(l[4] if 'library(zplot)' in l[4] else 'library(zplot)' + chr(10) + l[4])}
<h2>{esc(l[5])}</h2>{markdown(l[6])}{plot_steps}
{picture(k,l[12],l[12])}{markdown(l[8])}
<div class="callout"><h3>Check your result</h3>{markdown(l[9])}
<details><summary>Compare your answer</summary>{code(l[10])}{markdown(l[11])}</details></div>
<h3>Related examples in the core reference</h3><p>{esc(aim)}</p><div class="row">{related_help}</div>
{extra}{download('code/'+k+'.R')}<h3>Further reading</h3><p><a href="https://tangledbank.netlify.app/BCB744/intro_r/{tb[i]}.html">Tangled Bank · {tb[i][3:].replace('-',' ').replace('_',' ')}</a></p>
<div class="row">{other_help}</div>{pager(lesson_list,i)}</article></div>'''
    page('tutorials/'+k+'.html',title,content,'Tutorials')
page('tutorials/index.html','Tutorials','<article>'+summary+'</article>','Tutorials')

meta={
 'examples':('100 worked examples','These examples are for when you have done the course, or already know some R and want to see how a particular figure is made. Search for a topic or a function, download the script, and then try it with your own data.'),
 'atlas':('An atlas of ten maps','Here we use zplot to make ten finished maps of the atmosphere, oceans and solid Earth. Select a map to see the full figure and the R script. You can also download a PDF for publication and an A2 poster.'),
 'gallery':('The original gallery','These are the 41 figures made during the development of zplot, together with additional examples and map proofs. Every figure has its own short R script, with comments that explain each step. Some scripts need additional packages, and some download public data during the first run.')}
for section,(title,note) in meta.items():
    if section=='gallery':
        rows=[(k,'Package gallery',t,n,k) for k,t,n in library]
    else:
        rows=[(e['key'],e['group'],e['title'],e['note'],e['key']) for e in entries if e['key'][0]==('m' if section=='atlas' else 'e')]
    items=[(r[0],r[2]) for r in rows]
    summary=intro('zplot   /   '+section,title,note)
    if section=='atlas':
        summary+='<p class="fine">Digital proofs. Independent print review is deferred.</p>'
    if section=='gallery':
        summary+='<p><a href="../strokes.html">Try the arrowheads and stroke weights</a></p>'
    summary+=download(section+'.zip',{'atlas':'All atlas scripts','gallery':'All gallery scripts','examples':'All 100 scripts'}[section])
    summary+=search([r[1] for r in rows] if section!='gallery' else [],'Find a figure or R function')
    summary+=f'<div class="grid {section}">'
    for i,(k,g,t,n,s) in enumerate(rows):
        text=Path('code',s+'.R').read_text()
        tag=(k[1:]+'   /   '+g) if section!='gallery' else 'Gallery   /   '+str(i+1).zfill(2)
        summary+=card(k,section,tag,t,n if section=='atlas' else '',' '.join(functions(text))+' '+n,g)
        extra=''
        if section=='atlas':
            extra='<div class="tools">'+download('print/'+k+'.pdf','Publication PDF')+download('print/'+k+'-A2.pdf','A2 poster PDF')+'</div><p class="fine">The first time that you run the script, it may download public data files. <a href="../design.html#sources">Data and projection notes</a></p>'
        if k == 'earth-relief':
            links = download('print/earth-relief.pdf','A3 poster PDF') + download('img/earth-relief-panorama.png','Panorama PNG (6000 × 2340)')
            extra += '<div class="tools">'+links+'</div>'+markdown(Path('source/earth-relief.md').read_text())
        if k == 'projections':
            extra += markdown(Path('source/projections.md').read_text())
        if k in ('type-ticks','cape-relief','peninsula','landmarks','boundaries','arrow-shapes','connections'):
            extra += '<div class="tools">'+download('print/'+k+'.pdf','Publication PDF')+'</div>'
        if k in ('latex-maths','texture-fills','marker-joins'):
            anchor = {'latex-maths':'latex-maths', 'texture-fills':'patterned-fills',
                      'marker-joins':'join-lines-to-symbols'}[k]
            extra += '<p>See the <a href="../strokes.html#'+anchor+'">settings and examples</a>.</p>'
            extra += '<div class="tools">'+download('print/'+k+'.pdf','Publication PDF')+download('print/'+k+'.svg','SVG')+'</div>'
        if k in ('bezier-links','math-labels'):
            extra += '<div class="tools">'+download('print/'+k+'.pdf','Publication PDF')+download('print/'+k+'.svg','SVG')+'</div>'
            anchor = 'symbol-boundaries-and-bezier-paths' if k == 'bezier-links' else 'scientific-labels-and-units'
            extra += '<p><a href="../strokes.html#'+anchor+'">Read how to choose the settings for this figure</a>.</p>'
        if k == 'marker-joins':
            extra += '<h2>Single column at 85 mm</h2>'
            extra += picture('marker-joins-85','Open circles and hatched diamonds on the two temperature curves, with a gap of 0.35 mm at each outline')
            extra += '<div class="tools">'+download('print/marker-joins-85.pdf','85 mm PDF')+download('print/marker-joins-85.svg','85 mm SVG')+download('img/marker-joins-85.png','85 mm PNG')+'</div>'
        if k in ('arrow-shapes','connections'):
            extra += '<p><a href="../strokes.html#mark-direction-along-a-path">Place direction marks along paths</a> or choose a default arrowhead with <a href="../reference/zstrokes.html">zstrokes()</a>.</p>'
        if k in ('type-ticks','stroke-profiles'):
            extra += '<p><a href="../strokes.html#set-personal-defaults">Set personal defaults for new panels</a></p>'
        if k == 'type-ticks':
            extra += '<p><a href="../guide.html#fonts-and-tick-marks">Set the font and tick direction in your R profile</a> or use <a href="../reference/zstrokes.html">zstrokes()</a> for one figure.</p>'
        if k == 'label-placement':
            extra += '<div class="tools">'+download('print/'+k+'.pdf','Publication PDF')+download('code/'+k+'.csv','Label report (CSV)')+'</div>'
            extra += '<p>The wind and pressure fields are simulated. The <a href="../reference/zsave.html">export report</a> records the labels drawn at 180 mm and the reason for each omission. The script uses town positions from <code>maps</code> and downloads the coastline from <a href="https://www.naturalearthdata.com/">Natural Earth</a>.</p>'
            extra += '<h2>Will the labels fit in one column?</h2>'
            extra += '<p>Run the full script below, then export the same figure at 85 mm. The type stays the same size on paper. Look for Akureyri on the north coast and compare the isobars that still have room for a label.</p>'
            extra += code('narrow <- zsave(fig, "label-placement-85.png", 85, 104, dpi = 144,\n                label_report = TRUE)\nsubset(narrow, status == "skipped", select = c(type, label, reason))')
            extra += '<p>Compare the <a href="../img/label-placement-85.png">85 mm map</a> and its <a href="../code/label-placement-85.csv">label report</a> with the 180 mm version above. Both PNG files were drawn on macOS. Font metrics vary across systems, so check the report for the file you plan to publish.</p>'
        if k == 'boundaries':
            extra += '<p>Use <a href="../reference/zcartography.html">zcartography()</a> to set the spacing in degrees or metres. The first run downloads and caches the 1:10 million layers from <a href="https://www.naturalearthdata.com/">Natural Earth</a>.</p>'
        if k == 'channel':
            links = download('print/channel.pdf','A3 relief map') + download('data/channel.tif','2 km grid') + download('data/channel-grid.R','Prepare the grid')
            extra += '<div class="tools">'+links+'</div>'+markdown(Path('source/channel.md').read_text())
        currents = ['agulhas-ring','agulhas-paths','agulhas-coverage','agulhas-spread','agulhas-rotation','cape-slip']
        if k in currents:
            links = download('print/'+k+'.pdf','A3 study')
            if k == 'agulhas-ring':
                links += download('img/agulhas-ring.apng','Animation')
                extra += '<p><button id="ring-film" type="button" aria-pressed="false">Play 60 days</button> &nbsp; Four days per frame · 6 June to 5 August 1999</p>'
            if k != 'agulhas-rotation':
                archive = 'sections' if k=='cape-slip' else 'agulhas'
                links += download('data/'+archive+'.zip','Data and credits') + download('data/africa-relief.tif','Elevation grid')
            extra += '<div class="tools">'+links+'</div>'
            extra += '<p>Cape studies   /   '+' · '.join('<strong>'+str(i)+'</strong>' if a==k else '<a href="'+a+'.html">'+str(i)+'</a>' for i,a in enumerate(currents,1))+'</p>'
            extra += markdown(Path('source/'+k+'.md').read_text())
            if k != 'agulhas-rotation':
                extra += '<p>Relief comes from <a href="https://doi.org/10.25921/fd45-gt74">NOAA ETOPO 2022</a>. The archive contains preparation notes and source credits.</p>'
        volumes = ['benguela-volume','oxygen-lens','fault-block','a10-heat']
        if k in volumes:
            archive = 'sections' if k=='fault-block' else 'benguela'
            links = download('print/'+k+'.pdf','A3 study') + download('data/'+archive+'.zip','Data and credits') + download('data/africa-relief.tif','Elevation grid')
            extra += '<div class="tools">'+links+'</div>'
            extra += '<p>African volumes   /   '+' · '.join('<strong>'+str(i)+'</strong>' if a==k else '<a href="'+a+'.html">'+str(i)+'</a>' for i,a in enumerate(volumes,1))+'</p>'
            extra += markdown(Path('source/'+k+'.md').read_text())
            extra += '<p>Use <code>zplot3d::zmedium()</code> for translucent volumes, <a href="../reference/zslice.html">zslice()</a> for survey sections and <code>zplot3d::zfault()</code> for prescribed displacements. These examples use terra, digest and sf. Relief comes from <a href="https://doi.org/10.25921/fd45-gt74">NOAA ETOPO 2022</a>.</p>'
        sections = ['afar-fold', 'rift-dip', 'cape-speed', 'a10-section', 'a10-nutrients', 'benguela-water', 'nyasa-light', 'sofala', 'atlas-light', 'equator-cut']
        if k in sections:
            links = download('print/'+k+'.pdf','A3 study')
            if k=='nyasa-light':
                links += download('data/nyasa.zip','Lake grid and credits')
            else:
                links += download('data/channel.tif' if k=='sofala' else 'data/africa-relief.tif','Elevation grid')
            if k in sections[:5] or k=='equator-cut':
                links += download('data/sections.zip','Model and cruise data')
            extra += '<div class="tools">'+links+'</div>'
            extra += '<p>African sections &nbsp; ' + ' &nbsp; / &nbsp; '.join('<strong>'+str(i)+'</strong>' if a==k else '<a href="'+a+'.html">'+str(i)+'</a>' for i,a in enumerate(sections,1))+'</p>'
            extra += markdown(Path('source/'+k+'.md').read_text())
            extra += '<p>Use <a href="../reference/zplate.html">zplate()</a> for the layout, <a href="../reference/zslice.html">zslice()</a> for volume sections and <code>zplot3d::zlandscape()</code> for relief. The examples use terra and digest. Referenced lines require sf.</p>'
            if k != 'nyasa-light':
                extra += '<p>Relief from <a href="https://doi.org/10.25921/fd45-gt74">NOAA ETOPO 2022</a> in Equal Earth centred on 17°E. Measure elevations on the source grid.</p>'
        rift_series = ['rift-valley','afar-light','nyasa','rift-depths','afar-crust']
        if k in rift_series:
            links = download('print/'+k+'.pdf','A3 sheet')
            if k not in ('nyasa','afar-crust'):
                links += download('data/africa-relief.tif','Elevation grid') + download('data/africa-relief.R','Prepare elevations')
            if k != 'afar-light':
                links += download('data/'+('nyasa' if k=='nyasa' else 'rift-fields')+'.zip','Source data and credits')
            extra += '<div class="tools">'+links+'</div>'
            extra += '<p>East African Rift &nbsp; ' + ' &nbsp; / &nbsp; '.join('<strong>'+str(i)+'</strong>' if a==k else '<a href="'+a+'.html">'+str(i)+'</a>' for i,a in enumerate(rift_series,1))+'</p>'
            extra += markdown(Path('source/'+k+'.md').read_text())
        relief_series = ['karoo','atlas-scales','savanna','malagasy','ridge-light','crossing']
        if k in relief_series:
            links = download('print/'+k+'.pdf','A3 relief map') + download('data/africa-relief.tif','Elevation grid') + download('data/africa-relief.R','Prepare elevations')
            if k in ('karoo','malagasy'):
                links += download('data/rock-units.tif','Geological units') + download('data/rock-units.R','Prepare geology')
            if k == 'malagasy':
                links += download('data/africa-land.tif','Land elevations')
            extra += '<div class="tools">'+links+'</div>'
            extra += '<p>African relief studies &nbsp; ' + ' &nbsp; / &nbsp; '.join('<strong>'+str(i)+'</strong>' if a==k else '<a href="'+a+'.html">'+str(i)+'</a>' for i,a in enumerate(relief_series,1))+'</p>'
            extra += markdown(Path('source/'+k+'.md').read_text())
            extra += '<p>All six views use <a href="https://doi.org/10.25921/fd45-gt74">NOAA ETOPO 2022</a> on a 3 km Equal Earth grid centred on 17°E. Heights refer to EGM2008. Use the grid for measurements. The oblique views exaggerate height and the lighting alters the printed colours.</p>'
        if k == 'rift':
            links = download('print/rift.pdf','A3 relief map') + download('data/africa-relief.tif','Elevation grid') + download('data/africa-relief.R','Prepare the grid')
            extra += '<div class="tools">'+links+'</div>'+Path('source/rift-slider.html').read_text()+markdown(Path('source/rift.md').read_text())
        if k == 'africa':
            links = download('print/africa.pdf','A3 land and sea') + download('print/africa-land.pdf','A3 land with cast shadows') + download('data/africa-land.tif','Land grid') + download('data/africa-relief.tif','Elevation grid') + download('data/africa-relief.R','Prepare the grid')
            extra += '<div class="tools">'+links+'</div>'+markdown(Path('source/africa.md').read_text())
        if k in ('howard', 'isobaths', 'formations', 'seabed', 'folds'):
            links = download('print/'+k+'.pdf','Publication PDF')
            if k == 'howard':
                links += download('print/howard-logs.pdf','Enlarged logs')+download('code/howard.csv','Projected observations')
                links += download('data/howard.tif','Elevation grid')+download('data/howard-build.R','Prepare the grid')
            if k in ('isobaths', 'seabed'):
                links += download('print/'+k+'-A4.pdf','A4 PDF')+download('data/hawaii-maps.zip','Prepared data')+download('data/hawaii-build.R','Prepare the data')
            extra += '<div class="tools">'+links+'</div>'+markdown(Path('source', k+'.md').read_text())
        if k in ('tybee', 'field-section', 'machiasport'):
            extra += '<div class="tools">'+download('print/'+k+'.pdf','Publication PDF')+'</div>'
            extra += markdown(Path('source', k+'.md').read_text())
        if k in ('hawaii-depth', 'hawaii-geology', 'hawaii-profile'):
            extra += '<div class="tools">'+download('print/'+k+'.pdf','A3 print PDF')+download('data/hawaii-maps.zip','Prepared data')+download('data/hawaii-build.R','Prepare the data in R')+'</div>'
            if k == 'hawaii-profile':
                extra += '<div class="tools">'+download('data/hawaii-height.tif','Elevation grid')+download('data/hawaii-height.R','Prepare the grid in R')+'</div>'
            extra += markdown(Path('source', k+'.md').read_text())
        if k == 'peninsula':
            extra += '<p><a href="../tutorials/cape-town.html">Follow the complete cartography workshop</a> from the elevation grid to the printed sheet.</p>'
            extra += '<p>Print the PDF at actual size on A3 paper. The marginal numbers give grid coordinates in kilometres. Pale bands follow distance from the shore and convey no water depths. Railways show track locations, irrespective of service.</p>'
            extra += '<p><a href="../data/peninsula.zip">Download the elevation grid and street data</a> or run the script with <strong>sf</strong>, <strong>terra</strong> and <strong>digest</strong>. See the <a href="../gallery/landmarks.html">symbol sheet</a> for the available landmarks.</p>'
            extra += '<p>Vector data © <a href="https://www.openstreetmap.org/copyright">OpenStreetMap contributors</a> via <a href="https://download.bbbike.org/osm/bbbike/CapeTown/">BBBike</a>. The derived GeoPackage is available under the <a href="https://opendatacommons.org/licenses/odbl/1-0/">Open Database Licence</a>. Global terrain data courtesy of the US Geological Survey via <a href="https://registry.opendata.aws/terrain-tiles/">Mapzen Terrain Tiles</a>.</p>'
        if k == 'cape-relief':
            extra += '<p>North is at the top. The <a href="../reference/zrelief.html">contour labels</a> follow the smoothed elevation contours. The script downloads one <a href="https://registry.opendata.aws/terrain-tiles/">Mapzen terrain tile</a> and requires the R packages <strong>png</strong> and <strong>digest</strong>. Global terrain data courtesy of the U.S. Geological Survey.</p>'
        if k == 'stroke-profiles':
            extra += '<p>The arrows in this <a href="../print/arrow-comparison.pdf">comparison with PGF/TikZ</a> have shaft widths of 0.15, 0.32 and 0.60 mm from top to bottom. A second <a href="../print/stroke-details.pdf">vector comparison of line caps and joins</a> shows both packages drawing the same corners and arrow tails with a 1 mm stroke.</p>'
        if k=='eddies':
            extra='''<p>You will need the two delayed-time all-satellite files from the <a href="https://doi.org/10.24400/527896/a01-2026.001">AVISO+ META4.0 atlas</a>. Install Python, NumPy and netCDF4, and then download the <a href="../code/eddy_tracks.py">track extraction script</a> set ATLAS to the directory containing the two files, and run these commands in the directory with the R script.</p>'''+code('for kind in cyclonic anticyclonic; do\n  python3 eddy_tracks.py "$ATLAS" "$kind" > "$kind.csv.gz"\ndone\nRscript eddies.R','bash')
        if s=='regrid': extra='<p>This example uses delayed processing in rzarr 3.1.2.9008. For a simpler example with a matrix, see <a href="../examples/e007.html">grid interpolation</a>.</p>'
        if s=='occurrence': extra='<p>Adapted from <a href="https://doi.org/10.5281/zenodo.4018314">Keith et al. (2020)</a>, <a href="https://creativecommons.org/licenses/by/4.0/">CC BY 4.0</a>. A block is marked when any input cell has mapped T7.4 occurrence. The other cells show climate classes.</p>'
        if s in ('climate','southern-africa','occurrence'): extra+='<p>Climate classes from <a href="https://doi.org/10.1038/s41597-023-02549-6">Beck et al. (2023)</a>. Allow space for the global rasters.</p>'
        content='<div class="paper wide">'+intro(tag,t,n.rstrip('.')+'.')+scriptbox(k,s,t+'. '+n,extra)+pager(items,i)+'</div>'
        page(section+'/'+k+'.html',t,content,section.title())
    page(section+'/index.html',title,summary+'</div>',section.title())

# One page per exported name, including functions documented together.
aliases={}
for path in Path('source/manual').glob('*.html'):
    body=path.read_text().split('<main>')[1].split('</main>')[0]
    if '<h3>Usage</h3>' not in body: continue
    title=re.search('<h2>(.*?)</h2>',body,re.S)[1]
    content=body.split('</h2>',1)[1].split('<hr>')[0]
    # Show each example with the figures and printed output that source/worked.R collected.
    worked=Path('source/worked')/path.name
    if worked.exists(): content=re.sub(r'(<h3>Examples</h3>).*?</pre>',lambda m:m[1]+'\n\n'+worked.read_text(),content,flags=re.S)
    usage=html.unescape(re.sub('<.*?>','',body.split('<h3>Usage</h3>')[1].split('</pre>')[0]))
    names = [fn for fn in re.findall(r'^(z\w+)\(',usage,re.M) if fn in exports]
    for name in names:
        aliases[name] = (title, content, names)
assert set(aliases)==set(exports),set(exports)-set(aliases)
ref=intro('Reference   /   '+package['version'],'R functions','Check the arguments and defaults for each zplot function. Worked examples show the R code alongside the resulting figures and printed values. The package guide explains how the functions work together, with longer examples.')
ref+='<p>See <a href="zformat.html">page and slide sizes</a>, <a href="zproof.html">figure proofs</a>, <a href="zstyles.html">drawing styles</a>, <a href="zoutput.html">output settings</a>, <a href="ztex.html">LaTeX maths</a>, <a href="ztexture.html">patterned fills</a> and <a href="../gallery/marker-joins.html">symbol joins</a>.</p>'
ref+='<a class="button" href="../tutorials/index.html#core">Core functions by lesson</a> <a class="button" href="../guide.html">Open the package guide →</a>'+search([],f'Search all {len(exports)} functions')
for path in Path("reference").glob("z*.html"):
    if path.stem not in exports:
        path.unlink()
for name in exports:
    title,content,names=aliases[name]
    content = content.replace(f'<a href="{name}.html">{name}()</a>', f'{name}()')
    # Preserve the explanations and function links in the R help.
    siblings = ' · '.join(f'<a href="{fn}.html"><code>{fn}()</code></a>' for fn in names if fn != name)
    shared = f'<p>Documented together with {siblings}</p>' if siblings else ''
    content = content.replace('<h3>See Also</h3>', '<h3 id="see-also">See also</h3>' + shared)
    jumps = []
    for heading in ('Usage', 'Arguments', 'See also', 'Examples'):
        anchor = heading.lower().replace(' ', '-')
        content = content.replace(f'<h3>{heading}</h3>', f'<h3 id="{anchor}">{heading}</h3>', 1)
        if f'id="{anchor}"' in content:
            jumps.append(f'<a href="#{anchor}">{heading}</a>')
    shortcuts = '<div class="row fine">' + ''.join(jumps) + '</div>'
    related = ""
    for n, lesson in enumerate(lessons, 1):
        for j, (heading, _, body) in enumerate(lesson[7], 1):
            if name in functions(body):
                related += f'<li><a href="../tutorials/t{n:02}.html#step-{j}">Lesson {n} · {esc(heading)}</a></li>'
                break
        for section in lesson[13] if len(lesson) > 13 else []:
            if name in functions(section["code"]):
                related += f'<li><a href="../tutorials/t{n:02}.html#{section["key"]}">Lesson {n} · {esc(section["heading"])}</a></li>'
                break
    for e in entries:
        key=e['key']
        if name in functions(Path(f'code/{key}.R').read_text()):
            sub='atlas' if key.startswith('m') else 'examples'
            related+=f'<li><a href="../{sub}/{key}.html">{esc(e["title"])}</a></li>'
    if name == 'zplot':
        content += '<h3>Plot and summarise a saved object</h3>' + Path('source/worked/zplot-methods.html').read_text()
    if name == 'zmark' and 'Point marks in a pipe' in content:
        related += '<li><a href="../tutorials/t02.html#panel-colours">Choose a point colour for each transect in Lesson 2</a></li>'
    if name == 'zmark' and 'Point marks in a pipe' not in content:
        content += markdown(Path('source/zmark-points.md').read_text())
    if name in ('zmark', 'zstrokes', 'zdraw'):
        related += '<li><a href="../gallery/bezier-links.html">Join symbols with Bézier paths</a></li>'
    if name in ('zstrokes','zgroups','zstyle'):
        related += '<li><a href="../gallery/marker-joins.html">Join lines to symbol outlines at two print widths</a></li>'
    if name in ('ztex','zlabel','zaxes','zclasses','zfigure','zgroups','zmark','znames'):
        related += '<li><a href="../gallery/latex-maths.html">Write LaTeX maths in a tidal graph</a></li>'
    if name in ('ztexture','zdistribution','zgroups','zmark'):
        related += '<li><a href="../gallery/texture-fills.html">Compare patterned symbols, bars and boxes</a></li>'
    if name in ('zlabel', 'zmark', 'zaxes', 'zfigure', 'zlabels'):
        related += '<li><a href="../gallery/math-labels.html">Set scientific labels and units</a></li>'
    if name in ('zmark', 'zstrokes', 'zstyle', 'zroute', 'zstream', 'zvectors', 'zfigure'):
        related += '<li><a href="../strokes.html">Try arrowheads, direction marks and stroke weights</a></li>'
    if name in ('zmark', 'zstrokes', 'zroute', 'zstream', 'zvectors'):
        related += '<li><a href="../gallery/arrow-shapes.html">Compare four arrowhead shapes</a></li>'
    if name in ('zmark', 'zstrokes', 'zdraw', 'zcompose'):
        related += '<li><a href="../gallery/connections.html">Draw a fish track, an acoustic signal and a coiled lead</a></li>'
    if name in ('zsave', 'znames', 'zbarbs', 'zrelief', 'zlayer'):
        related += '<li><a href="../gallery/label-placement.html">Inspect label placement on a weather map of Iceland</a></li>'
    if name in ('zcartography', 'zmap', 'zrotate', 'zframe'):
        related += '<li><a href="../gallery/boundaries.html">Draw geographic and metric grids along the Cape coast</a></li>'
    if name in ('zlayout', 'zfigure', 'zinset'):
        related += '<li><a href="../gallery/aligned.html">Align two global maps with a depth section</a></li>'
    if name in ('zstrokes', 'zstyle', 'zmark', 'zfigure', 'zplot', 'zbasemap', 'zvectors'):
        related += '<li><a href="../gallery/stroke-profiles.html">Compare stroke weights on a series and a map</a></li>'
    if name == 'zplot':
        content = '<p class="callout"><a href="../guide.html#reuse-plot-settings">Reuse plot settings with named R lists</a></p>' + content
        related += f'<li><a href="../tutorials/t03.html#comparisons">Compare station records and profiles in Lesson 3 ({package["version"]})</a></li>'
    if related: related='<h3>Worked examples</h3><ul>'+related+'</ul>'
    page(f'reference/{name}.html',name+'()',f'<article class="paper reference"><a class="tag" href="index.html">← Reference</a><h1>{name}()</h1><p class="lead">{title}</p>{shortcuts}{content}{related}</article>','Reference')
    ref+=f'<a class="refrow" data-search="{esc((name+" "+title).lower())}" href="{name}.html"><code>{name}()</code><span>{title}</span></a>'
page('reference/index.html','Reference',ref,'Reference')
# The sample is usable with the default settings even without JavaScript.
sample_script=esc(Path('code/stroke-sample.R').read_text())
sample=f"""<section id="stroke-sample" aria-label="Arrowhead and weight comparison">
<div class="row" hidden>
<label>Arrowhead <select id="stroke-head"><option>stealth</option><option>triangle</option><option>open</option><option selected>curved</option></select></label>
<label>Weight <select id="stroke-weight"><option>light</option><option selected>standard</option><option>heavy</option></select></label>
</div>
<figure><img width="1680" height="440" src="img/stroke-curved-standard.png" alt="Straight and curved paths with curved arrowheads at standard weight">
<figcaption><code><output for="stroke-weight stroke-head">zstrokes("standard", head = "curved")</output></code></figcaption></figure>
<details><summary>Show R code for this sample</summary><pre><code>{sample_script}</code></pre></details>
<div class="tools">{download('code/stroke-sample.R','Download sample R script')}<a href="#set-personal-defaults">Set personal defaults</a></div>
</section><script src="strokes.js" defer></script>"""
with Path("source/stroke-widths.tsv").open() as stream:
    rows=list(csv.reader(stream, delimiter='\t'))
widths='<table><thead><tr><th>Setting</th>'+''.join(f'<th>{w.title()} (mm)</th>' for w in rows[0][1:])+'</tr></thead><tbody>'
for role,*values in rows[1:]:
    widths+=f'<tr><th scope="row"><code>{role}</code></th>'+''.join(f'<td>{value}</td>' for value in values)+'</tr>'
widths+='</tbody></table>'
strokes=markdown(Path('source/strokes.md').read_text()).replace('<img ', '<img loading="lazy" ')
strokes=strokes.replace('id="symbol-boundaries-and-bézier-paths"', 'id="symbol-boundaries-and-bezier-paths"')
strokes=strokes.replace('<!-- sample -->',sample).replace('<!-- widths -->',widths)
sections=['Arrowheads','Direction along a path','Bézier paths','Waves and coils','Stroke weights','Scientific labels','LaTeX maths','Patterned fills','Symbol joins','Personal defaults']
targets=re.findall('<h2 id="(.*?)">',strokes)
assert len(targets)==len(sections)
jump=''.join(f'<a href="#{target}">{name}</a>' for target,name in zip(targets,sections))
title='Strokes, arrows and symbols'
page('strokes.html',title, f"""<article class="paper stroke-guide">
<a class="tag" href="guide.html">← Package guide</a><h1>{title}</h1>
<div class="row fine" aria-label="Sections">{jump}</div>
{strokes}</article>""")
guide=markdown(Path('source/guide.md').read_text())
guide=guide.replace('<h3 id="fonts-and-tick-marks">','<p><a href="strokes.html">Compare arrowheads and stroke weights, then copy the R code for your selection.</a></p><h3 id="fonts-and-tick-marks">')
toc=''.join(f'<li><a href="#{target}">{name}</a></li>' for target,name in re.findall('<h2 id="(.*?)">(.*?)</h2>',guide))
guide=guide.replace('<img ','<img loading="lazy" ')
page('guide.html','Package guide','<article class="paper"><h1>Package guide</h1>'+statement_html+'<details class="toc"><summary>Go to a section</summary><ul>'+toc+'</ul></details>'+guide+'</article>','Reference')
page('design.html','Design and engineering','<article class="paper">'+markdown(Path('source/design.md').read_text().replace('@revision',package['revision'])).replace('</h1>', '</h1>'+statement_html, 1)+'</article>','Design')
home=f'''<section class="hero"><div>
<span class="tag">R package &nbsp; / &nbsp; {'Development' if package['version'].count('.') == 3 else 'Version'} {package["version"]}</span>
<h1>Scientific figures<br><i>from arrays</i></h1>
{statement_html}
<div class="row"><a class="button primary" href="tutorials/t01.html">Start the course →</a><a class="button" href="examples/index.html">Explore 100 examples</a></div></div>
<a class="hero-art" href="atlas/m02.html"><div class="crop"><img src="thumb/m02.png" alt="Detail of the depth bands surrounding Cuba and Hispaniola"></div><div class="heading"><span><span class="badge">Atlas &nbsp; 02</span> &nbsp; The margins of the Caribbean</span><b>↗</b></div></a>
</section><section class="block"><div class="heading"><h2>Examples for {package["version"]}</h2><a href="guide.html#publication-widths">Print settings →</a></div><div class="grid">'''
for k,t,n in library[:3]:
    home+=card(k,'gallery','Worked example',t,n)
home+='''</div></section><section class="block"><div class="heading"><h2>Learn with field data</h2><a href="tutorials/index.html">All 15 lessons →</a></div><div class="grid">'''
for n in [1,7,12]:
    home+=card(f't{n:02}','tutorials',f'Lesson {n:02}',lessons[n-1][0])
home+='''</div></section><section class="block"><div class="heading"><h2>From the atlas</h2><a href="atlas/index.html">All ten maps →</a></div><div class="grid">'''
for e in [entries[100],entries[103],entries[108]]:
    home+=card(e['key'],'atlas',e['group'],e['title'])
home+='''</div></section><section class="full"><span class="tag">Working in R</span><h2>Keep the coordinates with the data</h2>
<p class="lead">Draw a map and a station record from the same R array, NetCDF file or Zarr store. See how zplot uses coordinates and units, and when ggplot2 or Matplotlib may suit your analysis.</p>
<div class="row"><a class="button primary" href="design.html">Why zplot?</a><a href="design.html#installation">Installation</a><a href="guide.html">Package guide</a><a href="strokes.html">Strokes, arrows and symbols</a></div></section>'''
page('index.html','Scientific figures from arrays',home)

for name,files in [('course',[k+'.R' for k,t in lesson_list]),
                   ('examples',[e['key']+'.R' for e in entries[:100]]),
                   ('atlas',[e['key']+'.R' for e in entries[100:]]+['posters.sh']),
                   ('gallery',[e[0]+'.R' for e in library]+['eddy_tracks.py'])]:
    with zipfile.ZipFile(name+'.zip','w',zipfile.ZIP_DEFLATED) as bundle:
        for f in files:
            bundle.write(Path('code' if f!='posters.sh' else 'source', f),f)
print('Rendered',len(lessons),'tutorials,',len(entries),'new figures,',len(library),'gallery examples and',len(exports),'function pages.')
