# Run after the PDF build; inspect the complete final TeX log.
args <- commandArgs(trailingOnly = TRUE)
log <- if (length(args)) args[1] else "IdentifStructShocks.log"
if (!file.exists(log)) stop("Missing TeX log: rebuild the PDF first")
lines <- readLines(log, warn = FALSE)
problems <- grep("Warning|Overfull|Underfull|Missing character:", lines, value = TRUE)
if (length(problems)) {
  writeLines(problems)
  stop("LaTeX layout diagnostics remain; inspect ", log)
}
cat("PASS: final TeX log contains no warnings or overfull/underfull boxes.\n")
