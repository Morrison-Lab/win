#' Model formula with the NHEFS confounders
#'
#' Builds a formula whose right-hand side holds the nine baseline confounders
#' that the book adjusts for in Part II: sex, race, education, recreational
#' exercise and daily activity as categories, and age, smoking intensity,
#' years of smoking and baseline weight with linear and quadratic terms.
#'
#' @param response Name of the response variable, a string.
#' @param extra Optional character vector of further right-hand-side terms,
#'   placed before the confounders (for example `"qsmk"`).
#'
#' @returns A formula.
#' @export
#'
#' @examples
#' nhefs_confounder_formula("qsmk")
nhefs_confounder_formula <- function(response, extra = character()) {
  terms <- c(
    extra,
    "sex", "race", "education", "exercise", "active",
    "age", "I(age^2)",
    "smokeintensity", "I(smokeintensity^2)",
    "smokeyrs", "I(smokeyrs^2)",
    "wt71", "I(wt71^2)"
  )
  stats::reformulate(terms, response = response)
}
