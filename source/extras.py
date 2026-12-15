"""Add release figures from the documented proof and gallery scripts."""
from pathlib import Path
import json,shutil,subprocess,sys
out=Path(sys.argv[1])
data=json.loads(Path('source/gallery.json').read_text())
extras=[
 ('cluster','Clustered traits','Standardised iris traits in hierarchical order','gallery09'),
 ('intervals','Irregular observations','Asymmetric intervals, steps, incomplete totals and event dates','gallery09'),
 ('joint','Joint distributions','Iris petal length and width with marginal histograms','gallery09'),
 ('keys','Colour limits','Nonlinear colour keys with upper and lower extensions','gallery09'),
 ('pairs','Pairs of measurements','Three iris measurements compared in pairs','gallery09'),
 ('recipes','Sample summaries','Bivariate density, frequency polygon, quantile intervals and binned observations','recipes09'),
 ('section','Model agreement','Simulated map and Hovmöller section with stippling','recipes09'),
 ('facets','Unused groups','Stable colours and an empty panel across three facets','recipes09'),
 ('linked-godas','A GODAS transect','NOAA GODAS temperature, station series, vertical profile and transect','linked-godas'),
 ('survey-proof','Coastal survey','Simulated stations and a buoy on the Agulhas Bank','proofs09'),
 ('structure-proof','Structural geology','Simulated faults, contacts and dip measurements','proofs09'),
 ('weather-proof','Weather chart','Simulated wind barbs and fronts over southern Africa','proofs09')]
for key,_,_,script in extras:
    target=Path('img',key+'.png')
    if key=='facets':
        subprocess.run(['rsvg-convert','-w','1350',out/'candidate/facets.svg','-o',target],check=True)
    elif script in ('linked-godas','proofs09'):
        f=out/('linked-godas.pdf' if script=='linked-godas' else 'proofs/'+key.split('-')[0].replace('structure','geology')+'-180.pdf')
        subprocess.run(['pdftoppm','-scale-to','1350','-png','-singlefile',f,target.with_suffix('')],check=True)
    else:
        shutil.copy(out/'candidate'/(key+'.png'),target)
Path('source/gallery.json').write_text(json.dumps(data[:41]+extras,ensure_ascii=False,indent=2)+'\n')
