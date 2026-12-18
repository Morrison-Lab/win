#' Estimates with robust (sandwich) confidence intervals
#'
#' Wald confidence intervals that use the robust ("sandwich") variance
#' estimator without small-sample correction (`HC0`), the variance that GEE
#' software reports with an independence working correlation.
#' For an IP weighted fit these intervals are conservative.
#'
#' @param fit A fitted [stats::lm()] or [stats::glm()].
#' @param contrasts Optional matrix with one row per linear combination of
#'   the coefficients to estimate (columns in the order of `coef(fit)`);
#'   by default each coefficient is reported.
#'   Rows without names are reported as `contrast1`, `contrast2`, and so on.
#' @param level Confidence level.
#' @param transform Function applied to the estimate and the limits, for
#'   example [exp()] for an odds ratio.
#'
#' @returns A data frame with columns `term`, `estimate`, `lower` and `upper`.
#' @export
#'
#' @examples
#' fit <- lm(mpg ~ wt, data = mtcars)
#' robust_ci(fit)
#' robust_ci(fit, contrasts = rbind(`wt = 3` = c(1, 3)))
robust_ci <- function(fit, contrasts = NULL, level = 0.95, transform = identity) {
  beta <- stats::coef(fit)
  if (is.null(contrasts)) {
    contrasts <- diag(length(beta))
    rownames(contrasts) <- names(beta)
  }
  stopifnot(ncol(contrasts) == length(beta))
  if (is.null(rownames(contrasts))) {
    rownames(contrasts) <- paste0("contrast", seq_len(nrow(contrasts)))
  }
  vcov_robust <- sandwich::vcovHC(fit, type = "HC0")
  estimate <- drop(contrasts %*% beta)
  se <- sqrt(diag(contrasts %*% vcov_robust %*% t(contrasts)))
  z <- stats::qnorm(1 - (1 - level) / 2)
  data.frame(
    term = rownames(contrasts),
    estimate = transform(estimate),
    lower = transform(estimate - z * se),
    upper = transform(estimate + z * se),
    row.names = NULL
  )
}
