#!/bin/bash
set -eu
root=$PWD
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp data/peninsula.zip "$work/"
(cd "$work" && Rscript --vanilla "$root/data/prepare/water.R")
mv "$work"/{reservoirs,cyclades}.png img/
mv "$work"/{reservoirs,cyclades}.pdf print/
