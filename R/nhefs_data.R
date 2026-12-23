#' NHEFS data used in Part II of *What If*
#'
#' Returns the NHEFS smoking-cessation data from the
#' [causaldata](https://cran.r-project.org/package=causaldata) package
#' (`causaldata::nhefs`, 1,629 smokers), with a censoring indicator `cens`
#' (1 when weight in 1982, `wt82`, is missing) and the survival time
#' `survtime` used in Chapter 17: the month of death, counting January 1983
#' as month 1, or 120 for the smokers still alive at the end of follow-up in
#' December 1992.
#'
#' @param uncensored If `TRUE` (the default), keep only the 1,566 individuals
#'   whose 1982 weight was measured, the analysis set of Chapters 12-15.
#'
#' @returns A data frame.
#' @export
#'
#' @examples
#' nrow(nhefs_data())
#' nrow(nhefs_data(uncensored = FALSE))
nhefs_data <- function(uncensored = TRUE) {
  nhefs <- as.data.frame(causaldata::nhefs)
  nhefs$cens <- as.numeric(is.na(nhefs$wt82))
  nhefs$survtime <- ifelse(
    nhefs$death == 0,
    120,
    (nhefs$yrdth - 83) * 12 + nhefs$modth
  )
  if (uncensored) {
    nhefs <- nhefs[nhefs$cens == 0, ]
  }
  rownames(nhefs) <- NULL
  nhefs
}
