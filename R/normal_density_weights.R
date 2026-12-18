#' Stabilized weights for a continuous treatment
#'
#' Computes \eqn{SW^A = f(A) / f(A \mid L)} when both densities are taken to
#' be normal, with means and standard deviations from two linear regressions
#' of the treatment: one on the confounders (the denominator) and one with an
#' intercept only, or on effect modifiers (the numerator).
#'
#' @param denominator A fitted [stats::lm()] of the treatment on the
#'   confounders.
#' @param numerator A fitted [stats::lm()] of the treatment for the numerator.
#'
#' @returns A numeric vector of weights, one per observation in the fits.
#' @export
#'
#' @examples
#' set.seed(1)
#' l <- rnorm(50)
#' a <- l + rnorm(50)
#' summary(normal_density_weights(lm(a ~ l), lm(a ~ 1)))
normal_density_weights <- function(denominator, numerator) {
  treatment <- stats::model.response(stats::model.frame(denominator))
  stopifnot(identical(
    unname(treatment),
    unname(stats::model.response(stats::model.frame(numerator)))
  ))
  normal_density <- function(fit) {
    stats::dnorm(treatment, mean = stats::fitted(fit), sd = stats::sigma(fit))
  }
  normal_density(numerator) / normal_density(denominator)
}
