# Agent instructions for `win`

This file holds what is specific to `win`.
The lab's general rules for every agent and repository live in
[Morrison-Lab/ai-config](https://github.com/Morrison-Lab/ai-config)
([AGENTS.md](https://github.com/Morrison-Lab/ai-config/blob/main/AGENTS.md)):
workflow (issues, branches, PRs, review, merging), verifying your own work,
reading CI logs before diagnosing a failure, and the writing and coding style rules.
Prose follows [*Principles of Scientific Writing*](https://morrison-lab.github.io/psw/),
and R code follows the [UCD-SERG lab manual](https://ucd-serg.github.io/lab-manual/)
(tidyverse style).
Follow those alongside this file.
Where they differ, the more specific rule here wins.

## What `win` is

`win` holds lecture notes that follow Hernán MA and Robins JM,
*Causal Inference: What If*, one chapter file per book chapter
(`chapters/NN-*.qmd`).
It is both:

- a **Quarto website**, published at <https://morrison-lab.github.io/win/>
  from [Morrison-Lab/win](https://github.com/Morrison-Lab/win), and
- an **R package** (`DESCRIPTION`, `NAMESPACE`, `R/`), installable with
  `devtools::install_github("Morrison-Lab/win")`.
  `.Rbuildignore` keeps the website files out of the package build.

The book is "All rights reserved" and `win` is public:
write the notes in our own words, quote at most a short attributed line,
and never paste the book's text, figures or tables.
`.github/scripts/fetch-whatif-book.sh` downloads the book into the gitignored
`inst/book/` for local reference only.

## Setup

1. Clone with the submodule, or run `git submodule update --init --recursive`
   after cloning: the LaTeX macros come from the `latex-macros` submodule
   ([Morrison-Lab/macros](https://github.com/Morrison-Lab/macros)).
2. Install R at the version in `renv.lock` (currently 4.6.0), from CRAN,
   not from the distribution's own repositories, which lag behind.
3. Install Quarto (<https://quarto.org/docs/get-started/>) and TinyTeX
   (`quarto install tinytex --no-prompt`); the PDF handouts need TinyTeX.
4. Run `renv::restore()` in R to install the locked packages.

`.github/workflows/copilot-setup-steps.yml` does the same for the Copilot coding agent.

## Output formats

Each page renders to four formats from the same source.
The project-level formats are in `_quarto-website.yml`,
and each page's front matter names the non-HTML output files:

```yaml
format:
  html: default
  revealjs:
    output-file: 01-introduction-slides.html
  pdf:
    output-file: 01-introduction-handout.pdf
  docx:
    output-file: 01-introduction.docx
```

| Format | File in `_site/chapters/` |
|--------|---------------------------|
| HTML page | `01-introduction.html` |
| RevealJS slides | `01-introduction-slides.html` |
| PDF handout | `01-introduction-handout.pdf` |
| Word document | `01-introduction.docx` |

A new chapter needs this front matter, an entry in the navbar's **Chapters** menu
in `_quarto-website.yml`, and the macros include
(`{{< include ../latex-macros/macros.qmd >}}`) after its front matter.

`_quarto-revealjs.yml` and `_quarto-handout.yml` are alternative profiles that
render only slides (`QUARTO_PROFILE=revealjs`, into `_slides/`) or only PDFs
(`QUARTO_PROFILE=handout`, into `_handouts/`).

## Before you commit

- Render what you changed, in every format, and check the output exists in `_site/`:
  `quarto render chapters/NN-name.qmd`.
  Run a full `quarto render` after a change to `_quarto*.yml`, `_extensions/`, `styles.css`,
  `references.bib` or the macros,
  and after renaming or removing a crossref id or heading anchor,
  since other chapters may link to it.
  CI renders too, but it is the last check, not the first.
- Render `--to docx` when you add or restructure divs or callouts:
  the DOCX build is the one that aborts on a crossref div nested in a callout.
- Lint changed R code with `lintr` and the repository's `.lintr.R`.
- Spell-check with `spelling::spell_check_files()`;
  add real words to `inst/WORDLIST`, kept in alphabetical order.
- Use semantic line breaks (below); CI checks every added line.

## Writing the notes

### Semantic line breaks

Write prose with one sentence, or one major clause, per source line.
A single newline renders as a space, so the output does not change,
and diffs show exactly which sentence changed.

```markdown
This is the first sentence of the paragraph.
Long sentences may be split at a natural clause boundary,
for example after a comma or conjunction.
```

Leave a blank line before every bulleted list, or it may not render as a list.

### Section headings follow the book

Number each section as the book does and give its pages,
so readers can find the matching text:

```markdown
## 12.3 Stabilized IP Weights (pp. 167-169)
```

`.github/scripts/check-book-sync.py` compares these headings with the book's
table of contents (titles, numbers and pages) using the text that
`fetch-whatif-book.sh` extracts.

### Slides and speaker notes

- Put a slide break (`---`) right after each `##` heading,
  and after a `###` heading that introduces substantial content,
  so the heading does not share a crowded slide with its content.
- Put detail that would clutter a slide in a `.notes` div:
  it becomes speaker notes in RevealJS and ordinary text in HTML, PDF and Word.
- Keep content shared between formats.
  Use `.content-visible when-format="..."` only when content truly makes sense
  in one format alone.

### Definitions, results and examples go in crossref divs

Put definitions, theorems and other results, proofs, examples and exercises
in Quarto crossref divs (`#def-`, `#thm-`, `#lem-`, `#cor-`, `#prp-`, `#exm-`,
`#exr-`, `#sol-`, `#rem-`, `#alg-`, and `.proof`), defined before first use,
with a concrete example after each definition.

```markdown
::: {#def-consistency}
## Consistency

...
:::

See @def-consistency.
```

- One term per `#def-` div.
- Ids must be unique across the whole site
  (`check-duplicate-crossref-ids.yml`).
- A term defined in an earlier chapter is linked, not defined again
  (`check-duplicate-definitions.yml`).
  A real variant gets a `<!-- local-definition-ok: how it differs -->` marker.
- Never nest a crossref div inside a callout.
- `@` cross-references inside math do not resolve.
  Cite them in the prose after the display.
- Write `Algorithm [-@alg-x]` to get "Algorithm 1".
  A bare `@alg-x` renders the abbreviation `alg.` before the number.

### Fine Points and Technical Points

Render the book's Fine Point and Technical Point boxes as callouts titled with the book's numbering,
written in our own words:

```markdown
::: {.callout-note title="Fine Point 17.1: Competing Events"}
...
:::
```

Never leave a reference to a Fine Point or Technical Point that has no callout in the file.

### Math

Write math with the lab's shared macros from the `latex-macros` submodule
(see the `use-math-macros` skill in ai-config) rather than raw LaTeX,
and show each derivation step on its own line.
A macro that is missing belongs in
[Morrison-Lab/macros](https://github.com/Morrison-Lab/macros), not in a page.

### Citations

Cite with BibTeX keys from `references.bib` and page locators,
e.g. `[@hernan2020causal, p. 8]`.
Never invent a citation, URL or page number.
Check page numbers against the PDF.

### R code

Set a seed for anything random, use ggplot2 for figures,
and size figures so they also work on slides and in print.

Code that more than one chapter needs belongs in the package (`R/`, with tests in `tests/testthat/`),
not in a chapter's setup chunk.
A chapter loads it with `pkgload::load_all(rprojroot::find_package_root_file(), quiet = TRUE)`.
Part II's analyses read the NHEFS data with `nhefs_data()`
(from the CRAN package causaldata, never a committed copy),
and every estimate or count computed from the data comes from inline R
(`fmt_num()` for estimates), never typed by hand.
Put the analysis code in a `.notes` div, folded (`code-fold: true` with a `code-summary`),
so it stays off the slides.
Guard each qualitative claim about a computed result
(such as "the two estimates agree") with `stopifnot()` in the chunk that computes it.
Draw every causal diagram with `draw_dag()` (`R/draw_dag.R`),
which marks conditioned nodes as squares and unmeasured nodes in gray.
`freeze: auto` re-runs a chapter only when its own source changes,
so after changing a function in `R/`, delete `_freeze/` (or the chapters' entries in it) before rendering locally.

## CI

Every workflow except `lint-changed-files.yaml`, `check-spelling.yaml`,
`check-duplicate-crossref-ids.yml` and `copilot-setup-steps.yml`
calls a reusable workflow from [Morrison-Lab/gha](https://github.com/Morrison-Lab/gha) at `@v3`.
Main's ruleset requires `Spellcheck` and `build-deploy` to pass,
and every review thread to be resolved, before a PR merges.

- `quarto-publish.yml` renders `main` and publishes it to the `gh-pages` branch,
  keeping the `pr-preview/` subtree.
- `preview.yml` builds a PR preview, and `preview-deploy.yml` publishes it
  under `pr-preview/pr-<N>/` and links it on the PR.
  The preview marks chapters that differ from the published site.
  The `no-preview-highlights` label turns the text highlighting off,
  and `preview:pdf` and `preview:revealjs` labels add those formats.
- The `check-*` workflows cover links, line breaks, non-standard characters,
  duplicate crossref ids and definitions, the dependency graph, junk files,
  and the permissions of gha callers.
- `check-figures-and-exercises.yml` reports, without failing,
  examples and visualizations with no figure, figures with no alt text,
  and exercises that break the lab's exercise rules ([#158](https://github.com/Morrison-Lab/win/issues/158)).
- `claude.yml` and `claude-code-review.yml` run the Claude agent and PR review.

### `MACROS_REPO_PAT_WIN`

This secret grants write access to
[Morrison-Lab/macros](https://github.com/Morrison-Lab/macros),
the upstream of the `latex-macros` submodule.
Use it to push a branch there and open a pull request;
never use it to merge into `main`, which is a maintainer's decision.

```yaml
- name: Push changes to macros submodule
  env:
    MACROS_REPO_PAT: ${{ secrets.MACROS_REPO_PAT_WIN }}
  run: |
    git -C latex-macros remote set-url origin \
      https://x-access-token:${MACROS_REPO_PAT}@github.com/Morrison-Lab/macros.git
    git -C latex-macros push origin HEAD:<branch-name>
```
