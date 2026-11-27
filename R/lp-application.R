# Diagnostics used by Chapter 8. Controls include an intercept and are dated t-1
# or earlier. A partial first-stage F must use the full regression's residual df.
proxy_diagnostics <- function(policy, proxy, controls, hac.lag) {
  restricted <- lm.fit(controls, policy)
  full <- lm.fit(cbind(controls, proxy), policy)
  stopifnot(full$rank == restricted$rank + 1L, full$df.residual > 0L)
  rss0 <- sum(restricted$residuals^2)
  rss1 <- sum(full$residuals^2)
  F <- (rss0 - rss1) / (rss1 / full$df.residual)

  # FWL gives the excluded-instrument coefficient and its HAC variance.
  zr <- lm.fit(controls, proxy)$residuals
  xr <- restricted$residuals
  b <- sum(zr * xr) / sum(zr^2)
  score <- zr * (xr - b * zr)
  V <- length(score) * as.numeric(IdSS::NW.LongRunVariance(score, hac.lag)) /
    sum(zr^2)^2
  list(F = F, F_HAC = b^2 / V, partial_R2 = (rss0 - rss1) / rss0,
    N = length(policy), residual_df = full$df.residual)
}

# One horizon of the unemployment response, for an inexpensive sensitivity table.
# This uses the same sample, controls and bandwidth as make.LPIV.irf().
lp_iv_unemployment_at <- function(data, p, h = 24L) {
  Y <- as.matrix(data[c("policy_rate", "unemployment", "inflation")])
  Z <- data$rr_shock
  T <- nrow(Y)
  dates <- seq.int(p + 1L, T - h)
  controls <- do.call(cbind, lapply(seq_len(p), function(j) Y[dates - j, ]))
  X <- cbind(1, Y[dates, 1], controls)
  instruments <- cbind(Z[dates], controls, 1)
  N <- nrow(X)
  q <- min(N - 1L, max(h + 1L, floor(4 * (N / 100)^(2 / 9))))
  fit <- IdSS::tsls(as.matrix(Y[dates + h, 2]), X, instruments, q)
  b <- unname(fit$b.iv[2])
  se <- sqrt(max(0, fit$covmat.b.iv[2, 2]))
  c(estimate = b, se = se, lower95 = b - qnorm(0.975) * se,
    upper95 = b + qnorm(0.975) * se)
}
