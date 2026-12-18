test_that("normal density weights are f(A) / f(A | L) for normal models", {
  set.seed(1)
  l <- rnorm(40)
  a <- l + rnorm(40)
  den <- lm(a ~ l)
  num <- lm(a ~ 1)
  by_hand <- dnorm(a, fitted(num), sigma(num)) / dnorm(a, fitted(den), sigma(den))
  expect_equal(normal_density_weights(den, num), unname(by_hand), ignore_attr = TRUE)
})

test_that("identical numerator and denominator models give weights of 1", {
  a <- c(2, 4, 7, 1, 6)
  expect_equal(normal_density_weights(lm(a ~ 1), lm(a ~ 1)), rep(1, 5), ignore_attr = TRUE)
})

test_that("normal density weights need the same treatment in both fits", {
  l <- 1:10
  expect_error(normal_density_weights(lm(l ~ 1), lm(rev(l) ~ 1)), "identical")
})
