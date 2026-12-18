spec <- 'dag {
  L [pos="0,1"]; A [pos="1,0"]; Y [pos="2,0"]
  L -> A; L -> Y; A -> Y
}'

point_data <- function(plot) {
  built <- ggplot2::ggplot_build(plot)
  layer <- which(vapply(
    plot$layers,
    function(l) inherits(l$geom, "GeomDagPoint") || inherits(l$geom, "GeomPoint"),
    logical(1)
  ))[[1]]
  # The point layer has one row per node; match rows to names by position.
  nodes <- unique(plot$data[c("name", "x", "y")])
  merge(nodes, built$data[[layer]][c("x", "y", "shape", "colour")])
}

test_that("draw_dag accepts a string or a dagitty object", {
  from_string <- draw_dag(spec)
  from_dagitty <- draw_dag(dagitty::dagitty(spec))
  expect_s3_class(from_string, "ggplot")
  expect_equal(from_string$data$name, from_dagitty$data$name)
})

test_that("draw_dag rejects other input", {
  expect_error(draw_dag(1), "dagitty")
})

test_that("by default every node is a steelblue circle", {
  pts <- point_data(draw_dag(spec))
  expect_setequal(unique(pts$shape), 16)
  expect_setequal(unique(pts$colour), "steelblue")
})

test_that("conditioned and unmeasured accept several nodes", {
  pts <- point_data(draw_dag(spec, conditioned = c("L", "A"), unmeasured = c("L", "Y")))
  expect_setequal(pts$name[pts$shape == 15], c("L", "A"))
  expect_setequal(pts$name[pts$colour == "gray60"], c("L", "Y"))
})

test_that("conditioned nodes are squares and unmeasured nodes are gray", {
  pts <- unique(point_data(draw_dag(spec, conditioned = "L", unmeasured = "Y")))
  shape_of <- function(node) unique(pts$shape[pts$name == node])
  colour_of <- function(node) unique(pts$colour[pts$name == node])

  expect_equal(shape_of("L"), 15)
  expect_equal(shape_of("A"), 16)
  expect_equal(colour_of("Y"), "gray60")
  expect_equal(colour_of("A"), "steelblue")
})

test_that("title is passed through", {
  expect_equal(draw_dag(spec, title = "Figure X")$labels$title, "Figure X")
})
