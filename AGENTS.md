# Repository Guidelines

## Project Structure & Module Organization
- `main.typ` is the entrypoint; `template.typ`, `constants.typ`, `colors.typ`, and `definitions.typ` hold layout, spacing, and reusable helpers. `pages.typ` plus `pages/*.typ` contain the front/back-matter pages (abstracts, acknowledgments, acronyms, publications).
- `bibliography.bib` with CSL styles in `csl/`; update these instead of inlining citations.
- `res/` stores figures (SVG/PNG); `scripts/vis.py` regenerates example plots; `paper/` holds appended publications for the cumulative dissertation build; `defense/` contains defense-specific assets.
- `compile.sh` orchestrates the end-to-end PDF build/merge;

## Build, Test, and Development Commands
- `typst compile main.typ` — compile the template into `main.pdf`.
- `typst watch main.typ` — live rebuild while editing (avoid committing transient outputs).
- `./compile.sh` — full pipeline: compiles Typst, extracts TOC, scales PDFs in `paper/`, merges everything, and writes the final dissertation PDF (adjust the output filename if you rebrand). Requires Typst, `pdftk`, and `gs` on PATH.

## Coding Style & Naming Conventions
- Format Typst files with `typstyle` using 4-space indentation and a 100-column line width.
  Run `typstyle -i --indent-width 4 --line-width 100 main.typ pages/*.typ template.typ` before sending changes.
- Prefer semantic helpers in `definitions.typ`/`template.typ` over ad-hoc styling; keep headings numbered and labeled (`<sec:...>`).
- Filenames follow kebab-case for Typst pages (`abstract-en.typ`) and snake_case for Python.
- Python scripts: type hints where practical, small pure functions, and minimal side effects outside `if __name__ == "__main__":`.

## Testing Guidelines
- No automated test suite; a clean `typst compile main.typ` is the baseline check.
- If you change PDF post-processing or appendices, run `./compile.sh` to ensure `pdftk`/`gs` steps still succeed and bookmarks survive.
- For figure changes, rerun `python scripts/vis.py` and verify regenerated assets match expected sizes/labels.

## Commit & Pull Request Guidelines
- Existing history is terse; adopt descriptive, imperative summaries (e.g., `Tighten chapter header spacing`, `Add acronym list page`).
- In PRs, include: scope description, key files touched, commands run, and before/after notes or page numbers for visual changes. Link issues when available and call out new external dependencies.
- Avoid reintroducing personal data; keep placeholder names/institutions generic unless the template explicitly calls for user-provided values.
