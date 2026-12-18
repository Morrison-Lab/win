test_that("nhefs_data has the book's analysis sets", {
  skip_if_not_installed("causaldata")
  expect_equal(nrow(nhefs_data()), 1566)
  expect_equal(nrow(nhefs_data(uncensored = FALSE)), 1629)
  expect_equal(sum(nhefs_data(uncensored = FALSE)$cens), 63)
  expect_equal(sum(nhefs_data()$qsmk), 403)
})
