#' Expand survival data to one row per person-interval
#'
#' Turns data with one row per person, a discrete survival time and an event
#' indicator into the long ("person-time") format of Chapter 17 of
#' *What If*: one row for each interval \eqn{k = 0, 1, \ldots, T - 1} that
#' the person starts alive, with an indicator `event` that is 1 only in the
#' interval in which the person dies.
#'
#' @param data A data frame with one row per person.
#' @param time Name of the column holding the survival time, a positive whole
#'   number of intervals (for example months).
#' @param event Name of the column that is 1 when the survival time is a
#'   death and 0 when it is censored.
#'
#' @returns `data` with each row repeated once per interval, an `id` column
#'   (the person's row number in `data`), the interval `time` (starting at 0)
#'   and the `event` indicator. Any existing columns named `id`, `time` or
#'   `event` are replaced.
#' @export
#'
#' @examples
#' person_time(data.frame(t = c(2, 3), d = c(1, 0)), time = "t", event = "d")
person_time <- function(data, time, event) {
  survival_time <- data[[time]]
  died <- data[[event]]
  stopifnot(
    !is.null(survival_time),
    !is.null(died),
    all(survival_time >= 1),
    all(survival_time == round(survival_time)),
    all(died %in% c(0, 1))
  )
  rows <- rep(seq_len(nrow(data)), survival_time)
  long <- data[rows, , drop = FALSE]
  long$id <- rows
  long$time <- sequence(survival_time) - 1
  long$event <- as.numeric(died[rows] == 1 & long$time == survival_time[rows] - 1)
  rownames(long) <- NULL
  long
}
