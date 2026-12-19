"""Synchronise published examples with the neighbouring zplot checkout."""
import argparse
import json
import re
import subprocess
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("--commit", action="store_true", help="Pin an untagged development build to the package commit")
args = parser.parse_args()
config = Path("source/package.json")
old = json.loads(config.read_text())["version"]
version = re.search(r"^Version: (\S+)", Path("../zplot/DESCRIPTION").read_text(), re.M)[1]
if not re.fullmatch(r"\d+\.\d+\.0(?:\.\d{4,})?", version):
    raise SystemExit(f"Expected a minor or development version, found {version}")
installed = subprocess.check_output(
    ["Rscript", "--vanilla", "-e", 'cat(as.character(packageVersion("zplot")))'], text=True
)
if installed != version:
    raise SystemExit(f"Install zplot {version} first. Found {installed}.")
revision = "v" + version
if args.commit:
    revision = subprocess.check_output(["git", "-C", "../zplot", "rev-parse", "HEAD"], text=True).strip()
    installed_sha = subprocess.check_output(
        ["Rscript", "--vanilla", "-e", 'cat(packageDescription("zplot")$RemoteSha)'], text=True)
    if installed_sha != revision:
        raise SystemExit("Install the package from the selected GitHub commit first.")
# Stable links use /vX.Y.0 and stay pinned when the live examples move on.
pattern = re.compile(rf"(?<!/v)(?<![\d.]){re.escape(old)}(?!\d|\.\d)")
for name in ("README.md", "source/design.md", "source/strokes.md"):
    p = Path(name)
    p.write_text(pattern.sub(version, p.read_text()))
config.write_text(json.dumps(dict(version=version, revision=revision), indent=2)+"\n")
subprocess.run(["python3", "source/import.py"], check=True)
subprocess.run(["python3", "source/prepare.py"], check=True)
subprocess.run(["Rscript", "--vanilla", "source/format.R"], check=True)
minimum = json.loads(Path("source/script-versions.json").read_text())
for script in Path("code").glob("*.R"):
    if script.stem not in minimum:
        body = re.sub(r"^# zplot version [\d.]+\n", "", script.read_text())
        script.write_text(f"# zplot version {version}\n" + body)
