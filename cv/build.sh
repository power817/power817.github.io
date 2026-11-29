#!/bin/bash
# Build the CV and the publication list from the LaTeX sources in this folder and write them
# here as Sejin_Kim_CV.pdf and Sejin_Kim_Publications.pdf (linked from index.html as cv/...).
# Committing and pushing stays a separate step (homepage skill).
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
PDFLATEX=/usr/local/texlive/2026/bin/universal-darwin/pdflatex
OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT

cd "$SRC"
for pair in Curriculum_Vitae:Sejin_Kim_CV Publication_List:Sejin_Kim_Publications; do
  doc=${pair%%:*}; target=${pair##*:}
  for pass in 1 2; do
    if ! "$PDFLATEX" -interaction=nonstopmode -halt-on-error -output-directory="$OUT" "$doc.tex" >"$OUT/$doc.stdout" 2>&1; then
      tail -30 "$OUT/$doc.stdout"; exit 1
    fi
  done
  grep -E 'Overfull|LaTeX Warning|Package .* Warning' "$OUT/$doc.log" || true
  cp "$OUT/$doc.pdf" "$SRC/$target.pdf"
  echo "$target.pdf: $(pdfinfo "$SRC/$target.pdf" 2>/dev/null | awk '/^Pages/{print $2}') pages"
done
