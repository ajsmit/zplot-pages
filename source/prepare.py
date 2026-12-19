"""Expand shared data preparation into self-contained R scripts."""
import json, re, textwrap
from pathlib import Path

def comment(text):
    return textwrap.fill(text, 80, initial_indent='# ', subsequent_indent='# ')

version = json.loads(Path("source/package.json").read_text())["version"]
minimum_version = json.loads(Path("source/script-versions.json").read_text())

def version_header(key):
    if key in minimum_version:
        return f"# Requires zplot {minimum_version[key]} or later\n"
    return f"# zplot version {version}\n"

entries = []
for src in sorted(Path('source').glob('*.Rmd')):
    common = {}
    for chunk in re.split(r'^## ', src.read_text(), flags=re.M)[1:]:
        line, _, body = chunk.strip().partition('\n')
        if line.startswith('+'):
            common[line[1:]] = body
            continue
        key, group, title, note = line.split(' | ')
        body = re.sub(r'^@([\w-]+)$', lambda m: common[m[1]], body, flags=re.M)
        atlas = key.startswith('m')
        # Use physical dimensions for type size and dpi for image detail.
        # Dense panel grids need enough room for separate axes.
        sizes = {
            "m03": (162, 132, 250), "m04": (180, 124, 225),
            "m10": (188, 142, 216),
            "e034": (146, 108, 195), "e035": (133, 108, 210),
            "e039": (148, 138, 195), "e097": (134, 116, 210),
            "e089": (118, 113, 240), "e098": (130, 104, 215),
        }
        width, height, dpi = sizes.get(key, (168, 133, 242) if atlas else (124, 96, 225))
        code = f'# {title}\n{comment(note)}\nlibrary(zplot)\n{body}\n'
        code += f'\nzsave(fig, "{key}.png", {width}, {height}, dpi = {dpi})\n'
        if atlas:
            code += f'zsave(fig, "{key}.pdf", {width}, {height}, dpi = 600)\n'
        Path(f'code/{key}.R').write_text(version_header(key) + code)
        entries.append(dict(key=key, group=group, title=title, note=note))
assert len(set(e['key'] for e in entries)) == len(entries)
Path('source/index.json').write_text(json.dumps(entries,indent=2,ensure_ascii=False)+'\n')
for i, lesson in enumerate(json.loads(Path("source/lessons.json").read_text()), 1):
    key = f"t{i:02}"
    load = "" if "library(zplot)" in lesson[4] else "library(zplot)\n\n"
    code = f"# {lesson[0]}\n{load}# {lesson[2]}\n{lesson[4]}\n\n# {lesson[5]}\n{lesson[7]}\n"
    code += f'\nzsave(fig, "{key}.png", 176, 115, dpi = 180)\n\n{comment(lesson[9])}\n{lesson[10]}\n'
    if len(lesson) > 13:
        comparisons = key == "t03"
        if comparisons:
            code += '\n# Use zplot ' + version + ' for the comparisons below.\n'
            code += 'if (all(c("panels_at", "panels_index") %in% names(formals(zplot)))) {\n'
        for section in lesson[13]:
            name = f'lesson{i:02}-{section["key"]}.png'
            save = rf'zsave(\1, "{name}", {section["width"]}, {section["height"]}, dpi = 215)'
            body, count = re.subn(r'^print\((\w+)\)$', save, section['code'], flags=re.M)
            assert count == 1, name
            packages = section['packages']
            if packages:
                test = ' && '.join(f'requireNamespace("{p}", quietly = TRUE)' for p in packages)
                body = (f'if ({test}) {{\n' + textwrap.indent(body, '  ') +
                        '\n} else {\n  message("For ' + name + ' install ' + ', '.join(packages) + '.")\n}')
            section_code = '\n# ' + section['heading'] + '\n' + body + '\n'
            code += textwrap.indent(section_code, '  ') if comparisons else section_code
        if comparisons:
            code += '} else {\n  message("For the extra comparisons, use zplot ' + version + ' linked in Lesson 3.")\n}\n'
    Path(f"code/{key}.R").write_text(version_header(key) + code)

# Scenes now use the companion package. The gallery scripts are maintained in code/.
scene_call = re.compile(r"\b(?:zcamera|zfault|zflow3d|zlandscape|zmedium|zobjects|zpick|zrelief_key|zsurface|zterrain_grid|zvolume)\s*\(")
for path in Path("code").glob("*.R"):
    script = path.read_text()
    if scene_call.search(script) and "library(zplot3d)" not in script:
        assert "library(zplot)" in script, path
        path.write_text(script.replace("library(zplot)", "library(zplot)\nlibrary(zplot3d)", 1))
