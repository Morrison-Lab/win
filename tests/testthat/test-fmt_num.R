test_that("fmt_num keeps trailing zeros and drops negative zero", {
  expect_equal(fmt_num(c(2, 3.456, -1.04)), c("2.0", "3.5", "-1.0"))
  expect_equal(fmt_num(-0.04), "0.0")
  expect_equal(fmt_num(0.0027, digits = 3), "0.003")
})
