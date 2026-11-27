# Frozen-data and independently calculated regression checks for Chapter 8.
source("R/companion-packages.R")
use_companion_packages()
source("R/lp-application.R")
utils::data("USmonetaryRR", package = "IdSS")
d <- USmonetaryRR
stopifnot(nrow(d) == 466L, !anyNA(d),
  identical(d$date, seq(as.Date("1969-03-01"), as.Date("2007-12-01"), by = "month")))
Y <- as.matrix(d[c("policy_rate", "unemployment", "inflation")])
p <- 12L
all_dates <- seq.int(p + 1L, nrow(Y))
W <- cbind(1, do.call(cbind, lapply(seq_len(p), function(j) Y[all_dates - j, ])))
relevance <- proxy_diagnostics(Y[all_dates, 1], d$rr_shock[all_dates], W, p)
stopifnot(abs(relevance$F - 101.76954) < 1e-4,
  abs(relevance$F_HAC - 69.77982) < 1e-4,
  relevance$residual_df == 416L)

point <- lp_iv_unemployment_at(d, p, h = 24L)
stopifnot(abs(point["estimate"] - 0.49542502) < 1e-7,
  abs(point["lower95"] - 0.1551499) < 1e-7,
  abs(point["upper95"] - 0.8357001) < 1e-7)
# Full regression equivalence: the independent FWL slope uses residualized data.
h <- 24L
dates <- seq.int(p + 1L, nrow(Y) - h)
W <- cbind(1, do.call(cbind, lapply(seq_len(p), function(j) Y[dates - j, ])))
x <- lm.fit(W, Y[dates, 1])$residuals
z <- lm.fit(W, d$rr_shock[dates])$residuals
y <- lm.fit(W, Y[dates + h, 2])$residuals
b <- sum(z * y) / sum(z * x)
score <- z * (y - b * x)
score <- score - mean(score)
N <- length(score)
q <- 25L
meat <- sum(score^2)
for (lag in seq_len(q)) meat <- meat + 2 * (1 - lag / (q + 1)) *
  sum(score[(lag + 1L):N] * score[seq_len(N - lag)])
stopifnot(abs(b - point["estimate"]) < 1e-9,
  abs(sqrt(meat) / abs(sum(z * x)) - point["se"]) < 1e-9)

# The later subperiod has a positive but imprecise response: do not suppress it.
later <- d[d$date >= as.Date("1985-01-01"), ]
sensitivity <- lp_iv_unemployment_at(later, p = 6L)
stopifnot(sensitivity["estimate"] > 0,
  sensitivity["lower95"] < 0, sensitivity["upper95"] > 0)

# The BRW example remains weak with the full-model degrees of freedom.
utils::data("USmonthly", package = "IdSS")
weak <- subset(USmonthly, DATES >= as.Date("1994-01-01") & DATES <= as.Date("2012-06-01"))
Y <- as.matrix(weak[c("GS1", "LIP", "LCPI", "EBP")])
Z <- as.matrix(weak["BRW"])
keep <- complete.cases(Y, Z)
stopifnot(all(diff(which(keep)) == 1L))
Y <- Y[keep, , drop = FALSE]
Z <- Z[keep, , drop = FALSE]
dates <- 5:nrow(Y)
W <- cbind(1, do.call(cbind, lapply(1:4, function(j)
  cbind(Y[dates - j, , drop = FALSE], Z[dates - j, , drop = FALSE]))))
weak_relevance <- proxy_diagnostics(Y[dates, 1], Z[dates, 1], W, 4)
stopifnot(weak_relevance$F < 1)
cat("PASS: RR calendar, correct partial/HAC first stage, independent LP-IV/HAC benchmark, sample sensitivity and weak BRW diagnostic.\n")
