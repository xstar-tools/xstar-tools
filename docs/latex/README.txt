xstar-tools standalone LaTeX User and Reference Manual
Version 0.6.91.5, 2026-12-31

This is the independent print source. It is not a Sphinx LaTeX build.
The manual was adapted from the supplied v0.6.91.5 documentation,
organized in seven print sections. The hands-on Python guide is retained;
the detailed Python API reference is automatically generated from Python
docstrings using Sphinx autodoc/autosummary and is available online:
    https://xstar-tools.readthedocs.io/en/latest/api/index.html
It is intentionally not duplicated in LaTeX.
The revised logo is supplied as EPS; four architecture diagrams are
vector EPS exports from the original SVG diagrams.

Build from the repository root:
    bash docs/build_print_pdf.sh
or from docs/sphinx/:
    make printpdf

The existing Sphinx HTML and optional Sphinx LaTeX/PDF commands remain
available. The Read the Docs hosted PDF uses the print script and the
hosted HTML continues through Sphinx.

The expanded parameter, physical-model and native-product chapters are
maintained as xstar_parameters.tex, physical_model.tex and xstar_products.tex
with matching authored Markdown pages in docs/cpp and docs/science.
Keep both editions synchronized when changing scientific or input semantics.

To edit: update user_guide.tex (metadata, style and chapter order),
the appropriate chapter(s), and EPS files. Keep the print version in
sync with the online docs and the source package's scientific status.
No Python package, external atomic data, Sphinx, Pandoc, or SVG
converter is required to compile the checked-in LaTeX source.

For manual compilation from this directory:
    latex -interaction=nonstopmode -halt-on-error user_guide.tex
    latex -interaction=nonstopmode -halt-on-error user_guide.tex
    latex -interaction=nonstopmode -halt-on-error user_guide.tex
    dvips -Ppdf -t letter -o user_guide.ps user_guide.dvi
    ps2pdf -dCompatibilityLevel=1.5 -dAutoRotatePages=/None user_guide.ps xstar-tools.pdf
