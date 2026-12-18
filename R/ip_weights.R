#' Inverse probability weights for a binary treatment
#'
#' Computes \eqn{W = g(A) / f(A \mid L)} for each individual, where
#' \eqn{f(1 \mid L)} is the estimated probability of treatment given the
#' confounders and \eqn{f(0 \mid L) = 1 - f(1 \mid L)}.
#' With no `numerator`, \eqn{g(A) = 1} and the weights are the nonstabilized
#' weights \eqn{W^A}; with a numerator probability of treatment they are
#' stabilized weights \eqn{SW^A}.
#'
#' @param treatment Numeric vector of 0s and 1s.
#' @param p_denominator Estimated \eqn{\Pr[A = 1 \mid L]} for each individual,
#'   for example `fitted()` of a logistic regression.
#' @param p_numerator Optional numerator probabilities \eqn{\Pr[A = 1]} (one
#'   number) or \eqn{\Pr[A = 1 \mid V]} (one per individual).
#'   Any other length is an error.
#'
#' @returns A numeric vector of weights, one per individual.
#' @export
#'
#' @examples
#' ip_weights(c(1, 0), p_denominator = c(0.25, 0.25))
#' ip_weights(c(1, 0), p_denominator = c(0.25, 0.25), p_numerator = 0.5)
ip_weights <- function(treatment, p_denominator, p_numerator = NULL) {
  stopifnot(
    all(treatment %in% c(0, 1)),
    length(p_denominator) == length(treatment),
    all(p_denominator > 0 & p_denominator < 1),
    is.null(p_numerator) || length(p_numerator) %in% c(1, length(treatment)),
    is.null(p_numerator) || all(p_numerator > 0 & p_numerator < 1)
  )
  density_of_treatment <- function(p) ifelse(treatment == 1, p, 1 - p)
  numerator <- if (is.null(p_numerator)) 1 else density_of_treatment(p_numerator)
  numerator / density_of_treatment(p_denominator)
}
