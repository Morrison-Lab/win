test_that("a saturated model reproduces the stratum-weighted means", {
  # L confounds: treatment is rarer when L = 0 (2 of 8) than when L = 1
  # (9 of 12), and both L and A raise the outcome. The standardized means
  # differ from the crude group means.
  d <- data.frame(
    l = rep(c(0, 1), times = c(8, 12)),
    a = c(0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, rep(1, 9)),
    y = c(0, 0, 0, 0, 0, 1, 1, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1)
  )
  fit <- lm(y ~ a * l, data = d)
  means <- standardized_means(fit, d, treatment = "a")
  stratum_means <- tapply(d$y, list(d$l, d$a), mean)
  prevalence <- prop.table(table(d$l))
  by_hand <- c(
    sum(stratum_means[, "0"] * prevalence),
    sum(stratum_means[, "1"] * prevalence)
  )
  expect_equal(unname(means), by_hand)
  expect_named(means, c("0", "1"))
  crude <- tapply(d$y, d$a, mean)
  expect_false(isTRUE(all.equal(unname(means), unname(c(crude)))))
})

test_that("standardization uses the distribution in data, not the fit's", {
  d <- data.frame(l = c(0, 0, 1, 1), a = c(0, 1, 0, 1), y = c(1, 2, 5, 8))
  fit <- lm(y ~ a * l, data = d)
  # Standardize to a population in which everyone has L = 1.
  target <- data.frame(l = c(1, 1, 1), a = c(0, 0, 1))
  expect_equal(
    unname(standardized_means(fit, target, treatment = "a")),
    c(5, 8)
  )
})

test_that("standardized means average predictions with treatment set", {
  fit <- lm(mpg ~ am + wt, data = mtcars)
  means <- standardized_means(fit, mtcars, treatment = "am")
  expect_equal(unname(means[["1"]] - means[["0"]]), unname(coef(fit)[["am"]]))
  expect_equal(
    unname(means[["0"]]),
    mean(predict(fit, newdata = transform(mtcars, am = 0)))
  )
})

test_that("glm predictions are averaged on the response scale", {
  fit <- glm(am ~ vs + wt, family = binomial(), data = mtcars)
  means <- standardized_means(fit, mtcars, treatment = "vs")
  expect_true(all(means > 0 & means < 1))
})

test_that("standardized_means needs the treatment column", {
  fit <- lm(mpg ~ am, data = mtcars)
  expect_error(standardized_means(fit, mtcars, treatment = "qsmk"), "treatment")
})
