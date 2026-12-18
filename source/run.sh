#!/bin/bash
set -eu
export ROOT=$PWD
mkdir -p img print thumb
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
if test -n "${ZPLOT_EDDIES:-}"; then
  cp "$ZPLOT_EDDIES"/{anti,}cyclonic.csv.gz "$work/"
fi
for file in "$@"; do
  key=$(basename "$file" .R)
  echo "$key"
  cmd=("$ROOT/$file")
  if test "$key" = agulhas-ring; then export ZPLOT_RING_MOVIE=yes; fi
  if [[ "$key" =~ ^[me][0-9]+$ ]]; then
    cmd=("$ROOT/source/thumb.R" "$ROOT/$file")
  fi
  if test "$key" = peninsula; then
    cmd=(-e 'source(file.path(Sys.getenv("ROOT"), "code", "peninsula.R")); source(file.path(Sys.getenv("ROOT"), "source", "peninsula-proofs.R")); source(file.path(Sys.getenv("ROOT"), "source", "peninsula-scale.R"))')
  fi
  if (cd "$work" && Rscript --vanilla "${cmd[@]}"); then
    if test -f "$work/$key-thumb.png"; then mv "$work/$key-thumb.png" "thumb/$key.png"; fi
    mv "$work/$key.png" img/
    if test "$key" = agulhas-ring; then
      mv "$work/agulhas-ring.apng" img/
      unset ZPLOT_RING_MOVIE
    fi
    if test "$key" = earth-relief; then mv "$work"/earth-relief-panorama.png img/; fi
    if test "$key" = rift; then mv "$work"/rift-{A,B,C}.png img/; fi
    if test "$key" = peninsula; then mv "$work"/cape-{height,coast,city,plan,scale}.png img/; fi
    for extra in "$work"/lesson*.png; do
      if test -f "$extra"; then mv "$extra" img/; fi
    done
    for extra in "$work"/"$key"*.pdf "$work"/"$key"*.svg; do
      if test -f "$extra"; then mv "$extra" print/; fi
    done
    if test "$key" = hawaii-profile; then
      mv "$work"/hawaii-profile-{east,west}.png img/
    fi
    if test "$key" = marker-joins; then
      mv "$work"/marker-joins-85.png img/
    fi
    if test "$key" = howard; then
      mv "$work/howard.csv" code/
      mv "$work/howard-logs.png" img/
    fi
    if test "$key" = tybee; then mv "$work/tybee.csv" code/; fi
    if test "$key" = label-placement; then
      mv "$work"/label-placement*.csv code/
      mv "$work"/label-placement-85.png img/
    fi
  else
    echo "FAILED $key" >&2
    failed=1
  fi
done
exit "${failed:-0}"
