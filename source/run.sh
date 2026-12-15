#!/bin/bash
set -eu
export ROOT=$PWD
mkdir -p img print thumb
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
for file in "$@"; do
  key=$(basename "$file" .R)
  echo "$key"
  cmd=("$ROOT/$file")
  if [[ "$key" =~ ^[me][0-9]+$ ]]; then
    cmd=("$ROOT/source/thumb.R" "$ROOT/$file")
  fi
  if (cd "$work" && Rscript --vanilla "${cmd[@]}"); then
    if test -f "$work/$key-thumb.png"; then mv "$work/$key-thumb.png" "thumb/$key.png"; fi
    mv "$work/$key.png" img/
    if test -f "$work/$key.pdf"; then mv "$work/$key.pdf" print/; fi
  else
    echo "FAILED $key" >&2
    failed=1
  fi
done
exit "${failed:-0}"
