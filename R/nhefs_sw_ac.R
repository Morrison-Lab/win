#' Stabilized IP weights for treatment and censoring in NHEFS
#'
#' Computes the weights \eqn{SW^{A,C} = SW^A \times SW^C} that Chapter 12 of
#' *What If* uses to adjust for confounding and for selection bias from
#' censoring, with smoking cessation `qsmk` as the treatment:
#'
#' - \eqn{SW^A = f(A) / f(A \mid L)}, where \eqn{f(A \mid L)} comes from a
#'   logistic model with the confounders of [nhefs_confounder_formula()] and
#'   \eqn{f(A)} is the overall proportion of quitters;
#' - \eqn{SW^C = \Pr[C = 0 \mid A] / \Pr[C = 0 \mid L, A]}, from two logistic
#'   models for remaining uncensored.
#'
#' All models are fitted to every smoker, censored or not.
#'
#' @param data_all The NHEFS data including censored individuals, as returned
#'   by `nhefs_data(uncensored = FALSE)`; it needs the columns `qsmk` and
#'   `cens` and the confounders.
#'
#' @returns A numeric vector of weights for the uncensored rows of `data_all`
#'   (`cens == 0`), in their order.
#' @export
#'
#' @examples
#' \donttest{
#' w <- nhefs_sw_ac(nhefs_data(uncensored = FALSE))
#' summary(w)
#' }
nhefs_sw_ac <- function(data_all) {
  stopifnot(
    all(c("qsmk", "cens") %in% names(data_all)),
    all(data_all$cens %in% c(0, 1))
  )
  p_quit <- stats::fitted(stats::glm(
    nhefs_confounder_formula("qsmk"),
    family = stats::binomial(),
    data = data_all
  ))
  sw_a <- ip_weights(
    data_all$qsmk,
    p_denominator = p_quit,
    p_numerator = mean(data_all$qsmk)
  )

  data_all$uncensored <- 1 - data_all$cens
  p_unc_given_l <- stats::fitted(stats::glm(
    nhefs_confounder_formula("uncensored", extra = "qsmk"),
    family = stats::binomial(),
    data = data_all
  ))
  p_unc_given_a <- stats::fitted(stats::glm(
    uncensored ~ qsmk,
    family = stats::binomial(),
    data = data_all
  ))
  sw_c <- p_unc_given_a / p_unc_given_l

  unname((sw_a * sw_c)[data_all$uncensored == 1])
}
