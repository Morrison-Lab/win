test_that("nonstabilized weights are 1 / f(A | L)", {
  expect_equal(
    ip_weights(c(1, 0, 1), p_denominator = c(0.25, 0.25, 0.8)),
    c(4, 4 / 3, 1.25)
  )
})

test_that("stabilized weights put g(A) in the numerator", {
  expect_equal(
    ip_weights(c(1, 0), p_denominator = c(0.25, 0.25), p_numerator = 0.5),
    c(2, 2 / 3)
  )
  expect_equal(
    ip_weights(c(1, 0), p_denominator = c(0.5, 0.5), p_numerator = c(0.2, 0.4)),
    c(0.4, 1.2)
  )
})

test_that("ip_weights rejects impossible input", {
  expect_error(ip_weights(c(2, 0), c(0.5, 0.5)), "treatment")
  expect_error(ip_weights(c(1, 0), c(1, 0.5)), "p_denominator")
  expect_error(ip_weights(c(1, 0), 0.5), "length")
  expect_error(
    ip_weights(c(1, 0, 1), c(0.5, 0.5, 0.5), p_numerator = c(0.2, 0.4)),
    "p_numerator"
  )
  expect_error(ip_weights(c(1, 0), c(0.5, 0.5), p_numerator = 1), "p_numerator")
})

test_that("nonstabilized weights average about 2 for a binary treatment", {
  set.seed(20261218)
  l <- rnorm(5000)
  p <- stats::plogis(l)
  a <- stats::rbinom(5000, 1, p)
  expect_equal(mean(ip_weights(a, p)), 2, tolerance = 0.1)
  expect_equal(mean(ip_weights(a, p, p_numerator = mean(a))), 1, tolerance = 0.05)
})
