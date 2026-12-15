#!/bin/bash
set -eu
folder=.
if test -d print; then folder=print; fi
for f in "$folder"/m??.pdf; do
  pdfjam --quiet --paper a2paper --landscape --scale 0.95 "$f" --outfile "${f%.pdf}-A2.pdf"
done
