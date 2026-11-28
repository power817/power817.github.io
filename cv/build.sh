#!/bin/bash
# Build the CV and the publication list from the LaTeX sources in this folder and write them
# to the homepage root as Sejin_Kim_CV.pdf and Sejin_Kim_Publications.pdf (linked from index.html).
# Committing and pushing stays a separate step (homepage skill).
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
SITE="$(dirname "$SRC")"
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
  cp "$OUT/$doc.pdf" "$SITE/$target.pdf"
  echo "$target.pdf: $(pdfinfo "$SITE/$target.pdf" 2>/dev/null | awk '/^Pages/{print $2}') pages"
done
