# Reproducible course environment — November 2026

The complete scientific review and correction record is in
[SCIENTIFIC_REVIEW_2026_11_27.txt](SCIENTIFIC_REVIEW_2026_11_27.txt).
Run `Rscript --vanilla scripts/check-science.R` for the independent numerical
identity checks. PDF builds also reject LaTeX warnings and layout defects.

Companion package: **IdSS 0.3.2**, supplied as a source archive in
`packages/`, with a SHA-256 manifest. The course does not install a moving
GitHub branch or use an unrelated globally installed copy.

Use R 4.5.1. From the complete course source directory:

```sh
Rscript --vanilla scripts/setup.R
Rscript --vanilla scripts/build.R all
```

Setup restores the CRAN versions in `renv.lock` into `renv/library/`; it then
installs the checked companion archive into `.course-library/`. Both are
ignored by Git. CRAN restoration requires internet; subsequent course builds
use the installed dependencies and packaged data without live data downloads.
Use `html` or `pdf` instead of `all` for a single format. Pandoc is required;
PDF also needs XeLaTeX. On macOS the build discovers RStudio's bundled Pandoc.
Each format runs in a fresh R session. Existing global packages are unchanged.

The companion package's `DATA-SOURCES.md` and `COPYRIGHTS` notices record
source-specific data terms; the book's own licence does not override them.
An archive checksum mismatch is an error, never a request to fetch newer data.

Maintainers can explicitly select a newly reviewed source archive with
`Rscript --vanilla scripts/update-companion.R /path/to/package_version.tar.gz`.
Then run `scripts/check-companion.R` and rebuild both formats. This maintenance
step updates the SHA-256 manifest; normal course builds never update it.

Older installation/migration notes below are retained as historical context;
the commands above supersede instructions to use GitHub HEAD or AEC_SOURCE_DIR.

---

[![Build Status](https://travis-ci.com/rstudio/bookdown-demo.svg?branch=master)](https://travis-ci.com/rstudio/bookdown-demo)

This is a minimal example of a book based on R Markdown and **bookdown** (https://github.com/rstudio/bookdown). Please see the page "[Get Started](https://bookdown.org/yihui/bookdown/get-started.html)" at https://bookdown.org/yihui/bookdown/ for how to compile this example into HTML. You may generate a copy of the book in `bookdown::pdf_book` format by calling `bookdown::render_book('index.Rmd', 'bookdown::pdf_book')`. More detailed instructions are available here https://bookdown.org/yihui/bookdown/build-the-book.html.

You can find the preview of this example at https://bookdown.org/yihui/bookdown-demo/.
