#!/usr/bin/env bash
# Build the checked-in, independent LaTeX manual using EPS natively.
set -euo pipefail
DOCS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT="${1:-$DOCS/_build/print/xstar-tools.pdf}"
case "$OUTPUT" in /*) ;; *) OUTPUT="$PWD/$OUTPUT" ;; esac
for tool in latex dvips ps2pdf; do
    command -v "$tool" >/dev/null || { echo "Missing required command: $tool" >&2; exit 1; }
done
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
cp -R "$DOCS/latex/user_guide.tex" "$DOCS/latex/chapters" "$DOCS/latex/figures" "$WORK/"
cd "$WORK"
# Three passes settle longtable widths, references and the contents.
for pass in 1 2 3; do
    latex -interaction=nonstopmode -halt-on-error -file-line-error user_guide.tex
done
if grep -Eq 'There were undefined references|There were undefined citations' user_guide.log; then
    echo "Unresolved references remain in the print manual." >&2
    exit 1
fi
dvips -Ppdf -t letter -o user_guide.ps user_guide.dvi
ps2pdf -dCompatibilityLevel=1.5 -dAutoRotatePages=/None user_guide.ps user_guide.pdf
mkdir -p "$(dirname "$OUTPUT")"
cp user_guide.pdf "$OUTPUT"
printf 'Standalone print PDF: %s\n' "$OUTPUT"
