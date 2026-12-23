test_that("nhefs_sw_ac() returns one weight per uncensored individual", {
  skip_if_not_installed("causaldata")
  nhefs_all <- nhefs_data(uncensored = FALSE)
  w <- nhefs_sw_ac(nhefs_all)
  expect_length(w, sum(nhefs_all$cens == 0))
  expect_true(all(w > 0))
})

test_that("nhefs_sw_ac() is the product of SW^A and SW^C", {
  skip_if_not_installed("causaldata")
  nhefs_all <- nhefs_data(uncensored = FALSE)

  p_quit <- fitted(glm(
    nhefs_confounder_formula("qsmk"),
    family = binomial(), data = nhefs_all
  ))
  f_a <- mean(nhefs_all$qsmk)
  sw_a <- ifelse(nhefs_all$qsmk == 1, f_a / p_quit, (1 - f_a) / (1 - p_quit))

  nhefs_all$stayed <- 1 - nhefs_all$cens
  p_c_l <- fitted(glm(
    nhefs_confounder_formula("stayed", extra = "qsmk"),
    family = binomial(), data = nhefs_all
  ))
  p_c_a <- fitted(glm(stayed ~ qsmk, family = binomial(), data = nhefs_all))
  expected <- unname((sw_a * p_c_a / p_c_l)[nhefs_all$stayed == 1])

  expect_equal(nhefs_sw_ac(nhefs_all), expected)
})

test_that("nhefs_sw_ac() does not change the caller's data", {
  skip_if_not_installed("causaldata")
  nhefs_all <- nhefs_data(uncensored = FALSE)
  before <- names(nhefs_all)
  nhefs_sw_ac(nhefs_all)
  expect_identical(names(nhefs_all), before)
})

test_that("nhefs_sw_ac() needs the censoring indicator", {
  expect_error(nhefs_sw_ac(data.frame(qsmk = c(0, 1))))
})
