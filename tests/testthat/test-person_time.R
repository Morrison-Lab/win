test_that("person_time() gives one row per interval started alive", {
  wide <- data.frame(t = c(2, 3), d = c(1, 0), x = c("a", "b"))
  long <- person_time(wide, time = "t", event = "d")
  expect_equal(nrow(long), 5)
  expect_equal(long$id, c(1, 1, 2, 2, 2))
  expect_equal(long$time, c(0, 1, 0, 1, 2))
  # The death is in the last interval of person 1; person 2 is censored.
  expect_equal(long$event, c(0, 1, 0, 0, 0))
  expect_equal(long$x, c("a", "a", "b", "b", "b"))
})

test_that("person_time() reproduces the NHEFS person-month data", {
  skip_if_not_installed("causaldata")
  nhefs_all <- nhefs_data(uncensored = FALSE)
  long <- person_time(nhefs_all, time = "survtime", event = "death")
  # What If (19 Aug 2026), Chapter 17, p. 230: 176,764 person-months,
  # and 318 deaths in all.
  expect_equal(nrow(long), 176764)
  expect_equal(sum(long$event), 318)
  expect_equal(sum(long$event), sum(nhefs_all$death))
})

test_that("person_time() rejects invalid survival times and events", {
  expect_error(person_time(data.frame(t = 0, d = 1), "t", "d"))
  expect_error(person_time(data.frame(t = 1.5, d = 1), "t", "d"))
  expect_error(person_time(data.frame(t = 2, d = 2), "t", "d"))
  expect_error(person_time(data.frame(t = 2), "t", "d"))
})
