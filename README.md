# Typst PhD dissertation template

Start with the [sample thesis](main.pdf) or see the [cumulative dissertation](dissertation.pdf)
with four example papers inserted.

<p align="center">
  <img src="front-page-example.png" alt="Example dissertation title page" width="700">
</p>

## Quick start

Install [Typst](https://typst.app/open-source/) (tested with 0.15.1). The first build needs
internet access to download the packages imported from Typst Universe.

From the repository root, run `typst watch main.typ` for live previews or
`typst compile main.typ` for a single build. Both write `main.pdf`.

1. Set the title, author, institution, dates and logo in `project.with(...)` in [main.typ](main.typ).
2. Edit the degree and reviewers in `page-title` in [pages.typ](pages.typ).
3. Replace the sample chapters in `main.typ` and the front and back matter in [pages/](pages/).
4. Store figures in `res/` and references in `bibliography.bib`. The citation style lives in `csl/`.

For a **monograph**, remove everything after the `#bibliography(...)` call in `main.typ`.
Review [the publication summary](pages/publication-list-summary.typ) separately.
The ordinary Typst build is sufficient.

## University logo

The default [Torch logo](res/logos/torch.svg) uses outlined lettering and needs no extra fonts.
To use your university’s logo, save it in `res/logos/` and update the `logo` path in `main.typ`.

## Cumulative dissertation

Install Bash, PDFtk (`pdftk`) and Ghostscript (`gs`) in addition to Typst.

1. Put each paper PDF in [paper/](paper/). The bundled papers are third-party examples.
   Git ignores new PDFs by default. To track a paper you have permission to share,
   use `git add -f paper/filename.pdf`.
2. Add one `#publication-page(...)` per paper in [pages/publications.typ](pages/publications.typ)
   in the desired order. Set `pdf: "filename.pdf"` to the filename in `paper/`, including
   the extension. Use a simple filename without path separators, double quotes or `=`.
   A description can span several pages. You can also add sections between or after papers.
3. Run `./compile.sh`. Check the cover and paper order in `dissertation.pdf`.

The script reads the filenames from Typst and uses PDFtk to count each paper's pages.
It passes those counts to Typst for page numbering, scales the papers to A4 and inserts
each after the last page of its description. It adjusts bookmark destinations and checks
the final page count before replacing `main.pdf` and `dissertation.pdf`. Temporary files
are removed automatically. Rerun the script after replacing a paper.

A standalone `typst compile` or `typst watch` preview works without the paper PDFs and
numbers only the pages in the preview. Both example PDFs are tracked and will appear
as local changes after rebuilding.

## Layout files

- `template.typ` applies page settings, headers, numbering and front matter.
- `pages.typ` defines the individual page layouts.
- `definitions.typ`, `constants.typ` and `colors.typ` contain shared helpers, spacing and colors.
