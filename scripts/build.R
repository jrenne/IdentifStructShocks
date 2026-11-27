# Run from the course root: Rscript --vanilla scripts/build.R [all|html|pdf]
if (!file.exists("index.Rmd")) stop("Run from the course directory")
source("R/companion-packages.R")
use_companion_packages()
check_course_environment()
if (!rmarkdown::pandoc_available() && Sys.info()[["sysname"]] == "Darwin") {
  arch <- if (grepl("arm|aarch", Sys.info()[["machine"]])) "aarch64" else "x86_64"
  candidate <- file.path("/Applications/RStudio.app/Contents/Resources/app/quarto/bin/tools", arch)
  if (file.exists(file.path(candidate,"pandoc"))) Sys.setenv(RSTUDIO_PANDOC=candidate)
  rmarkdown::find_pandoc(cache=FALSE)
}
if (!rmarkdown::pandoc_available()) stop("Pandoc is required")
mode <- commandArgs(trailingOnly=TRUE)
if (!length(mode)) mode <- "all"
formats <- c(html="bookdown::gitbook", pdf="bookdown::pdf_book")
if (length(mode)!=1L || !mode %in% c("all",names(formats))) stop("Choose all, html, or pdf")
if (mode!="all") formats <- formats[mode]
for (format in formats) {
  render_course_format(format)
  if (format == "bookdown::pdf_book") {
    status <- system2(file.path(R.home("bin"),"Rscript"),
      c("--vanilla","scripts/check-pdf-layout.R","IdentifStructShocks.log"))
    if (status != 0L) stop("PDF layout checks failed")
  }
}
