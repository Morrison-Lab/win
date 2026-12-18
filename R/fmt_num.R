#' Format numbers for inline use in the notes
#'
#' Rounds to a fixed number of decimal places and keeps trailing zeros,
#' so `2` prints as `"2.0"` with one digit.
#'
#' @param x A numeric vector.
#' @param digits Number of decimal places.
#'
#' @returns A character vector.
#' @export
#'
#' @examples
#' fmt_num(c(2, 3.456, -1.04))
#' fmt_num(0.0027, digits = 3)
fmt_num <- function(x, digits = 1) {
  # Round first so that, for example, -0.04 prints as "0.0", not "-0.0".
  formatC(round(x, digits) + 0, format = "f", digits = digits)
}
