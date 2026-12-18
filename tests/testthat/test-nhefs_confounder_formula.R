test_that("nhefs_confounder_formula lists the nine confounders", {
  f <- nhefs_confounder_formula("qsmk", extra = "x")
  expect_equal(deparse(f[[2]]), "qsmk")
  rhs <- attr(stats::terms(f), "term.labels")
  expect_equal(rhs[1], "x")
  expect_setequal(
    all.vars(f[[3]]),
    c(
      "x", "sex", "race", "education", "exercise", "active",
      "age", "smokeintensity", "smokeyrs", "wt71"
    )
  )
  # Quadratic terms for the four continuous confounders.
  expect_true(all(
    c("I(age^2)", "I(smokeintensity^2)", "I(smokeyrs^2)", "I(wt71^2)") %in% rhs
  ))
  expect_length(rhs, 14)
})
