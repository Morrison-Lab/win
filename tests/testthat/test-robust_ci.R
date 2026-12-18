test_that("robust_ci matches the HC0 sandwich by hand", {
  fit <- lm(mpg ~ wt, data = mtcars)
  x <- model.matrix(fit)
  e <- residuals(fit)
  bread <- solve(crossprod(x))
  meat <- crossprod(x * e)
  se <- sqrt(diag(bread %*% meat %*% bread))
  ci <- robust_ci(fit)
  expect_equal(ci$estimate, unname(coef(fit)))
  expect_equal(ci$upper - ci$estimate, unname(qnorm(0.975) * se))
})

test_that("robust_ci estimates linear combinations and transforms", {
  fit <- lm(mpg ~ wt, data = mtcars)
  ci <- robust_ci(fit, contrasts = rbind(at3 = c(1, 3)))
  expect_equal(ci$term, "at3")
  expect_equal(ci$estimate, unname(sum(coef(fit) * c(1, 3))))
  expect_equal(robust_ci(fit, transform = exp)$estimate, unname(exp(coef(fit))))
})

test_that("robust_ci matches the weighted HC0 sandwich by hand", {
  w <- seq(0.5, 2, length.out = nrow(mtcars))
  fit <- lm(mpg ~ wt, data = mtcars, weights = w)
  x <- model.matrix(fit)
  e <- residuals(fit)
  bread <- solve(crossprod(x, w * x))
  meat <- crossprod(x * (w * e))
  se <- sqrt(diag(bread %*% meat %*% bread))
  ci <- robust_ci(fit)
  expect_equal(ci$upper - ci$estimate, unname(qnorm(0.975) * se))
  expect_equal(robust_ci(fit, transform = exp)$lower, exp(ci$lower))
})

test_that("robust_ci names unnamed contrasts", {
  fit <- lm(mpg ~ wt, data = mtcars)
  ci <- robust_ci(fit, contrasts = rbind(c(1, 3), c(0, 1)))
  expect_equal(ci$term, c("contrast1", "contrast2"))
})
