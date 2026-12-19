#' Standardized means from a fitted outcome model
#'
#' Estimates the standardized mean outcome at each treatment level by the
#' parametric g-formula: set the treatment to that level for every row of
#' `data`, predict the outcome from `fit`, and average the predictions.
#' Averaging over the rows of `data` standardizes to their empirical
#' distribution of the other covariates.
#'
#' @param fit A fitted model with a [stats::predict()] method, such as
#'   [stats::lm()] or [stats::glm()].
#' @param data Data frame whose covariate distribution to standardize to.
#' @param treatment Name of the treatment column in `data`.
#' @param levels Treatment levels at which to standardize.
#' @param type Passed to [stats::predict()]; use `"response"` for a
#'   [stats::glm()] so that probabilities, not log odds, are averaged.
#'
#' @returns A numeric vector of standardized means, named by treatment level.
#' @export
#'
#' @examples
#' fit <- lm(mpg ~ am + wt, data = mtcars)
#' standardized_means(fit, mtcars, treatment = "am")
standardized_means <- function(fit, data, treatment, levels = c(0, 1),
                               type = "response") {
  stopifnot(treatment %in% names(data))
  means <- vapply(levels, function(level) {
    counterfactual <- data
    counterfactual[[treatment]] <- level
    mean(stats::predict(fit, newdata = counterfactual, type = type))
  }, numeric(1))
  stats::setNames(means, levels)
}
