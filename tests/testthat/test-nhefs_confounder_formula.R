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
})
