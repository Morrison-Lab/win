test_that("a saturated model reproduces the stratum-weighted means", {
  # Two strata of L with prevalences 0.4 and 0.6 and stratum risks
  # 1/4 and 2/3, whatever the treatment: the standardized risk is 0.5.
  d <- data.frame(
    l = rep(c(0, 1), times = c(8, 12)),
    a = c(rep(c(0, 1), each = 4), rep(c(0, 1), each = 6)),
    y = c(1, 0, 0, 0, 1, 0, 0, 0, 1, 1, 1, 1, 0, 0, 1, 1, 1, 1, 0, 0)
  )
  fit <- lm(y ~ a * l, data = d)
  means <- standardized_means(fit, d, treatment = "a")
  expect_equal(unname(means), c(0.5, 0.5))
  expect_named(means, c("0", "1"))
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
