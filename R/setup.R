source("R/companion-packages.R")
use_companion_packages()

knitr::opts_hooks$set(course_seed = function(options) {
  if (isTRUE(options$course_seed)) {
    chars <- utf8ToInt(options$label)
    set.seed(1000L + sum(chars * seq_along(chars)))
  }
  options
})
knitr::opts_chunk$set(course_seed = TRUE, error = FALSE)
options(width=65,digits=5)

# Figure conventions used throughout the course. Captions belong to Bookdown;
# plot regions contain only axis labels, legends, and lettered panel headings.
panel_title <- function(letter, title) {
  paste0("(", letter, ") ", title)
}

course_greys <- c("black", "grey45", "grey70", "grey85")

# Figures fit the text width even inside a framed example.
knitr::opts_chunk$set(out.width = "95%")

# Multipage statistical tables use existing knitr support and compact spacing.
statistical_table <- function(x, ...) {
  if (!knitr::is_latex_output()) return(knitr::kable(x, ...))
  table <- knitr::kable(x, ..., format = "latex", booktabs = TRUE,
                        longtable = TRUE)
  lines <- strsplit(as.character(table), "\n", fixed = TRUE)[[1]]
  top <- match("\\toprule", lines)
  middle <- match("\\midrule", lines)
  stopifnot(!is.na(top), !is.na(middle))
  # The first header includes the caption; continuation pages repeat columns.
  lines <- c(lines[seq_len(middle)], "\\endfirsthead",
    lines[seq.int(top, middle)], "\\endhead", lines[-seq_len(middle)])
  knitr::asis_output(paste0("\\begingroup\n\\small\n",
    "\\setlength{\\tabcolsep}{3pt}\n", paste(lines, collapse = "\n"),
    "\n\\endgroup\n"))
}
