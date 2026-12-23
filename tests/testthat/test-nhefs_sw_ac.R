test_that("nhefs_sw_ac() returns one weight per uncensored individual", {
  skip_if_not_installed("causaldata")
  nhefs_all <- nhefs_data(uncensored = FALSE)
  w <- nhefs_sw_ac(nhefs_all)
  expect_length(w, sum(nhefs_all$cens == 0))
  expect_true(all(w > 0))
})

test_that("nhefs_sw_ac() reproduces the book's weights and estimate", {
  skip_if_not_installed("causaldata")
  w <- nhefs_sw_ac(nhefs_data(uncensored = FALSE))
  # What If (19 Aug 2026), Chapter 12, p. 174: the weights range from 0.35
  # to 4.09 with mean 1.00, and the weighted effect of quitting is 3.5 kg
  # (95% CI 2.5 to 4.5).
  expect_equal(round(range(w), 2), c(0.35, 4.09))
  expect_equal(round(mean(w), 2), 1.00)

  fit <- lm(wt82_71 ~ qsmk, data = nhefs_data(), weights = w)
  effect <- robust_ci(fit)
  effect <- effect[effect$term == "qsmk", ]
  expect_equal(round(effect$estimate, 1), 3.5)
  expect_equal(round(c(effect$lower, effect$upper), 1), c(2.5, 4.5))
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

test_that("nhefs_sw_ac() rejects missing columns and missing values", {
  expect_error(nhefs_sw_ac(data.frame(qsmk = c(0, 1))), "needed")
  skip_if_not_installed("causaldata")
  nhefs_all <- nhefs_data(uncensored = FALSE)
  nhefs_all$wt71[1] <- NA
  expect_error(nhefs_sw_ac(nhefs_all), "anyNA")
})
