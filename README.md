# The Identification of Dynamic Structural Shocks

## Use the examples in RStudio

Install IdSS once from the RStudio Console:

```r
install.packages("remotes")
remotes::install_github("jrenne/IdSS@v0.3.2", upgrade = "never")
```

At the start of each session, run `library(IdSS)`.

## Rebuilding or editing the book

Open the source project in RStudio. Run in its Console:

```r
source("scripts/setup.R")
source("scripts/build.R")
```

The complete scientific review is recorded in
[SCIENTIFIC_REVIEW_2026_11_27.txt](SCIENTIFIC_REVIEW_2026_11_27.txt).
PDF builds also check the final LaTeX log.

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
