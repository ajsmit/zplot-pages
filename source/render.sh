#!/bin/bash
# Rebuild from the installed package. Keep the two eddy data files outside Git.
set -eu
: "${ZPLOT_EDDIES:?Set ZPLOT_EDDIES to the folder with both eddy CSV files}"
export ZPLOT_EDDIES
python3 source/release.py
Rscript --vanilla source/stroke-samples.R
bash source/run.sh code/e[0-9]*.R &
examples=$!
bash source/run.sh code/t[0-9]*.R code/m[0-9]*.R &
lessons=$!
gallery=()
while read -r key; do
  gallery+=("code/$key.R")
done < <(python3 -c 'import json; print(*(r[0] for r in json.load(open("source/gallery.json"))), sep="\n")')
bash source/run.sh "${gallery[@]}" &
proofs=$!
failed=0
for job in "$examples" "$lessons" "$proofs"; do
  wait "$job" || failed=1
done
if ((failed)); then exit 1; fi
python3 source/hawaii-proof.py
bash source/shore-proofs.sh
bash source/posters.sh
python3 source/build.py
python3 source/check.py
