#!/bin/bash
set -eu
export ROOT=$PWD
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
for file in "$@"; do
  key=$(basename "$file" .R)
  echo "$key"
  if (cd "$work" && Rscript --vanilla "$ROOT/$file"); then
    mv "$work/$key.png" img/
    if test -f "$work/$key.pdf"; then mv "$work/$key.pdf" print/; fi
  else
    echo "FAILED $key" >&2
    failed=1
  fi
done
exit "${failed:-0}"
