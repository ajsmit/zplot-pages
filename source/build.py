"""Build the website from the rendered examples and R help files."""
from pathlib import Path
import html, json, re, subprocess, zipfile

esc = html.escape
def load(name):
    return json.loads(Path('source', name+'.json').read_text())

entries = sorted(load('index'),key=lambda e:e['key'])
lessons = load('lessons')
library = load('gallery')
exports = Path('source/exports.txt').read_text().split()
groups = ['Beginners','Building analyses','Applied analyses']
nav = [('tutorials/','Tutorials'),('examples/','Examples'),('atlas/','Atlas'),('gallery/','Gallery'),('reference/','Reference'),('design.html','Design')]
def page(file,title,body,active=''):
    root = '../' * file.count('/')
    links = ''
    for url,label in nav:
        state = ' aria-current="page"' if active==label else ''
        links += f'<a href="{root}{url}index.html"{state}>{label}</a>' if url.endswith('/') else f'<a href="{root}{url}"{state}>{label}</a>'
    doc = f'''<!doctype html>
<html lang="en-GB"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>{esc(title)} · zplot</title><link rel="icon" href="{root}mark.svg" type="image/svg+xml">
<link rel="stylesheet" href="{root}style.css"><script defer src="{root}site.js"></script></head>
<body><header><nav aria-label="Main"><a class="logo" href="{root}index.html"><img src="{root}mark.svg" alt="">zplot</a>
<div class="links">{links}</div></nav></header>
<main>{body.replace('@root/',root)}</main>
<footer><span>zplot 1.0.0 · Albertus J. Smit</span><div class="row"><a href="{root}guide.html">Package guide</a>
<a href="{root}design.html#installation">Installation</a><a href="{root}design.html#sources">Data and credits</a>
<a href="https://github.com/ajsmit/zplot-pages">Website source</a></div></footer></body></html>'''
    Path(file).write_text(doc+'\n')

def search(items,placeholder):
    choices = ''.join(f'<option>{esc(g)}</option>' for g in dict.fromkeys(items))
    selector = f'<select aria-label="Filter by topic"><option value="">All topics</option>{choices}</select>' if choices else ''
    return f'''<div class="row search"><input type="search" placeholder="{placeholder}" aria-label="{placeholder}">{selector}<button>Clear</button><output aria-live="polite"></output></div>'''

def code(text):
    return '<pre><code>'+esc(text.strip())+'</code></pre>'
def picture(k,title,caption=''):
    if caption: caption=f'<figcaption>Figure 1: {esc(caption)}</figcaption>'
    return f'<figure><a href="@root/img/{k}.png"><img src="@root/img/{k}.png" alt="{esc(title)}"></a>{caption}</figure>'

def markdown(text):
    return subprocess.check_output(['pandoc','--from=gfm','--to=html5','--wrap=none','--syntax-highlighting=none'],input=text,text=True)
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

def scriptbox(k,script,alt,extra='',legacy=False):
    path='code/'+script+'.R'
    text=Path(path).read_text()
    deps=depends(text)
    req = 'You will also need '+esc(', '.join(deps))+'. ' if deps else ''
    tips = 'Some of these scripts produce several figures, so run the script in an empty directory.' if legacy else 'The script saves the figure in your working directory.'
    return picture(k,alt)+extra+f'''<div class="tools">{download(path)}{download('img/'+k+'.png','PNG')}</div>
<details id="code"><summary>Show R code</summary>{code(text)}</details>
<p class="fine">{req}{tips} See <a href="@root/design.html#installation">installation and optional packages</a>.</p>
<div class="row">{see(text)}</div>'''

# The course
tb=['04-data-in-R','06-graphics','04-data-in-R','14-tidier','08-brewing','04-data-in-R','07-faceting','09-mapping','10-mapping_style','08-brewing','09-mapping','06-graphics','07-faceting','04-data-in-R','10-mapping_style']
lesson_list=[(f't{i:02}',l[0]) for i,l in enumerate(lessons,1)]
outline=''
for i,(k,title) in enumerate(lesson_list):
    if i%5==0: outline+=f'<span class="tag">{groups[i//5]}</span>'
    outline+=f'<a href="@root/tutorials/{k}.html">{i+1:02} &nbsp; {esc(title)}</a>'
summary=intro('A practical course','Scientific graphics in 15 lessons','We begin with a matrix of elevations and end with a figure that is ready for a research paper. Each lesson starts with a scientific question and shows you the R code and the figure. I encourage you to do the exercise at the end before you look at the answer.')
summary+='<div class="tools"><a class="button primary" href="t01.html">Start lesson 1 →</a>'+download('course.zip','All lesson scripts')+'<a href="../design.html#installation">Get set up</a></div>'
for i,l in enumerate(lessons):
    k,title=lesson_list[i]
    lead,_,opening=l[1].partition('\n\n')
    if i%5==0: summary+=f'<h2>{groups[i//5]}</h2><div class="grid">'
    summary+=card(k,'tutorials',f'Lesson {i+1:02}',title,lead.split('?')[0]+'?' if '?' in lead else lead.split('. ')[0]+'.')
    if i%5==4: summary+='</div>'
    side=outline.replace(f'{k}.html"',f'{k}.html" aria-current="page"')
    deps=depends(Path('code',k+'.R').read_text())
    setup=f'<p class="fine">For this lesson you need zplot{(" and the optional packages "+", ".join(deps)) if len(deps)>1 else " and "+deps[0] if deps else ""}. <a href="../design.html#installation">Setup instructions</a></p>'
    content=f'''<div class="book"><aside>{side}</aside><article>
{intro(f'Lesson {i+1:02} of 15   /   '+groups[i//5],title,lead)}{markdown(opening)}{setup}
<h2>{esc(l[2])}</h2>{markdown(l[3])}{code('library(zplot)' + chr(10) + l[4])}
<h2>{esc(l[5])}</h2>{markdown(l[6])}{code(l[7]+chr(10)+'print(fig)')}
{picture(k,l[12],l[12])}{markdown(l[8])}
<div class="callout"><h3>Do this now</h3>{markdown(l[9])}
<details><summary>Compare your answer</summary>{code(l[10])}{markdown(l[11])}</details></div>
{download('code/'+k+'.R')}<h3>Further reading</h3><p><a href="https://tangledbank.netlify.app/BCB744/intro_r/{tb[i]}.html">Tangled Bank · {tb[i][3:].replace('-',' ').replace('_',' ')}</a></p>
<div class="row">{see(l[7]+l[4])}</div>{pager(lesson_list,i)}</article></div>'''
    page('tutorials/'+k+'.html',title,content,'Tutorials')
page('tutorials/index.html','Tutorials','<article>'+summary+'</article>','Tutorials')

meta={
 'examples':('100 worked examples','These examples are for when you have done the course, or already know some R and want to see how a particular figure is made. Search for a topic or a function, download the script, and then try it with your own data.'),
 'atlas':('An atlas of ten maps','Here we use zplot to make ten finished maps of the atmosphere, oceans and solid Earth. Select a map to see the full figure and the R script. You can also download a PDF for publication and an A2 poster.'),
 'gallery':('The original gallery','These are the 41 figures made during the development of zplot, together with additional examples and map proofs. You can see the script for every figure. Some scripts need additional packages or data that you have to download first.')}
for section,(title,note) in meta.items():
    if section=='gallery':
        rows=[(k,'Package gallery',t,n,s) for k,t,n,s in library]
    else:
        rows=[(e['key'],e['group'],e['title'],e['note'],e['key']) for e in entries if e['key'][0]==('m' if section=='atlas' else 'e')]
    items=[(r[0],r[2]) for r in rows]
    summary=intro('zplot   /   '+section,title,note)
    if section=='atlas':
        summary+='<p class="fine">Digital proofs. Independent print review is deferred.</p>'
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
        if k=='eddies':
            extra='''<p>You will need the two delayed-time all-satellite files from the <a href="https://doi.org/10.24400/527896/a01-2026.001">AVISO+ META4.0 atlas</a>. Install Python, NumPy and netCDF4, and then download the <a href="../code/eddy_tracks.py">track extraction script</a> and set ATLAS to the directory containing the two files.</p>'''+code('for kind in cyclonic anticyclonic; do\n  python3 eddy_tracks.py "$ATLAS" "$kind" > "$kind.csv.gz"\ndone\nRscript eddies.R .')
        if s=='proofs09':
            extra='<p>To reproduce these digital proofs, first download the Natural Earth land and coastline files with <code>zplot::zearth_data(10, layers=c("land","coast"), cache="cache", download=TRUE)</code>. Then install svglite and Ghostscript, and run <code>Rscript proofs09.R cache</code>.</p>'
        if s=='earth': extra='<p>To download the Natural Earth files, run <code>Rscript earth.R cache --download</code> with an internet connection.</p>'
        if s=='regrid': extra='<p>This example uses delayed processing in rzarr 3.1.2.9008. For a simpler example with a matrix, see <a href="../examples/e007.html">grid interpolation</a>.</p>'
        if s=='occurrence': extra='<p>Adapted from <a href="https://doi.org/10.5281/zenodo.4018314">Keith et al. (2020)</a>, <a href="https://creativecommons.org/licenses/by/4.0/">CC BY 4.0</a>. A block is marked when any input cell has mapped T7.4 occurrence. The other cells show climate classes.</p>'
        if s in ('land','occurrence'): extra+='<p>Climate classes from <a href="https://doi.org/10.1038/s41597-023-02549-6">Beck et al. (2023)</a>. Allow space for the global rasters.</p>'
        content='<div class="paper wide">'+intro(tag,t,n.rstrip('.')+'.')+scriptbox(k,s,t+'. '+n,extra,section=='gallery')+pager(items,i)+'</div>'
        page(section+'/'+k+'.html',t,content,section.title())
    page(section+'/index.html',title,summary+'</div>',section.title())

# One page per exported name, including functions documented together.
aliases={}
for path in Path('source/manual').glob('*.html'):
    body=path.read_text().split('<main>')[1].split('</main>')[0]
    if '<h3>Usage</h3>' not in body: continue
    title=re.search('<h2>(.*?)</h2>',body,re.S)[1]
    content=body.split('</h2>',1)[1].split('<hr>')[0]
    usage=html.unescape(re.sub('<.*?>','',body.split('<h3>Usage</h3>')[1].split('</pre>')[0]))
    for name in re.findall(r'^(z\w+)\(',usage,re.M):
        if name in exports: aliases[name]=(title,content)
assert set(aliases)==set(exports),set(exports)-set(aliases)
ref=intro('Reference   /   1.0.0','R functions','Use these pages when you know the name of a function and want to check its arguments, default settings or the object that it returns. The package guide explains how the functions work together, with longer examples.')
ref+='<a class="button" href="../guide.html">Open the package guide →</a>'+search([],'Search all 120 functions')
for name in exports:
    title,content=aliases[name]
    related=''
    for e in entries:
        key=e['key']
        if name in functions(Path(f'code/{key}.R').read_text()):
            sub='atlas' if key.startswith('m') else 'examples'
            related+=f'<li><a href="../{sub}/{key}.html">{esc(e["title"])}</a></li>'
    if related: related='<h3>Worked examples</h3><ul>'+related+'</ul>'
    page(f'reference/{name}.html',name+'()',f'<article class="paper reference"><a class="tag" href="index.html">← Reference</a><h1>{name}()</h1><p class="lead">{title}</p>{content}{related}</article>','Reference')
    ref+=f'<a class="refrow" data-search="{esc((name+" "+title).lower())}" href="{name}.html"><code>{name}()</code><span>{title}</span></a>'
page('reference/index.html','Reference',ref,'Reference')
guide=markdown(Path('source/guide.md').read_text())
toc=''.join(f'<li><a href="#{target}">{name}</a></li>' for target,name in re.findall('<h2 id="(.*?)">(.*?)</h2>',guide))
guide=guide.replace('<img ','<img loading="lazy" ')
page('guide.html','Package guide','<article class="paper"><h1>Package guide</h1><details class="toc"><summary>Go to a section</summary><ul>'+toc+'</ul></details>'+guide+'</article>','Reference')
page('design.html','Design and engineering','<article class="paper">'+markdown(Path('source/design.md').read_text())+'</article>','Design')
home='''<section class="hero"><div>
<span class="tag">R package &nbsp; / &nbsp; Version 1.0.0</span>
<h1>Scientific figures<br><i>from arrays</i></h1>
<p class="lead">With zplot you can follow an ocean front through time, map a mountain or compare field surveys. It draws directly from R arrays, NetCDF files and Zarr stores.</p>
<div class="row"><a class="button primary" href="tutorials/t01.html">Start the course →</a><a class="button" href="examples/index.html">Explore 100 examples</a></div></div>
<a class="hero-art" href="atlas/m02.html"><div class="crop"><img src="thumb/m02.png" alt="Detail of the depth bands surrounding Cuba and Hispaniola"></div><div class="heading"><span><span class="badge">Atlas &nbsp; 02</span> &nbsp; The margins of the Caribbean</span><b>↗</b></div></a>
</section><section class="block"><div class="heading"><h2>Learn with field data</h2><a href="tutorials/index.html">All 15 lessons →</a></div><div class="grid">'''
for n in [1,7,12]:
    home+=card(f't{n:02}','tutorials',f'Lesson {n:02}',lessons[n-1][0])
home+='''</div></section><section class="block"><div class="heading"><h2>From the atlas</h2><a href="atlas/index.html">All ten maps →</a></div><div class="grid">'''
for e in [entries[100],entries[103],entries[108]]:
    home+=card(e['key'],'atlas',e['group'],e['title'])
home+='''</div></section><section class="full"><span class="tag">Working in R</span><h2>Keep the coordinates with the data</h2>
<p class="lead">To draw a useful figure, we must know where each measurement was made and in which units. Read how zplot keeps this information with the data, and when ggplot2 or Matplotlib may be a better choice.</p>
<div class="row"><a class="button primary" href="design.html">Why zplot?</a><a href="design.html#installation">Installation</a><a href="guide.html">Package guide</a></div></section>'''
page('index.html','Scientific figures from arrays',home)

for name,files in [('course',[k+'.R' for k,t in lesson_list]),
                   ('examples',[e['key']+'.R' for e in entries[:100]]),
                   ('atlas',[e['key']+'.R' for e in entries[100:]]+['posters.sh']),
                   ('gallery',sorted(set(e[3]+'.R' for e in library)|{'eddy_tracks.py','linked-godas.R','recipes09.R','proofs09.R'}))]:
    with zipfile.ZipFile(name+'.zip','w',zipfile.ZIP_DEFLATED) as bundle:
        for f in files:
            bundle.write(Path('code' if f!='posters.sh' else 'source', f),f)
print('Rendered',len(lessons),'tutorials,',len(entries),'new figures,',len(library),'gallery examples and',len(exports),'function pages.')
