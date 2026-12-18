#' Draw a causal directed acyclic graph
#'
#' Draws a causal DAG in the style the notes use for every diagram:
#' filled circles with white labels, nodes that the analysis conditions on
#' drawn as squares (the box that the book uses for conditioning), and
#' unmeasured nodes drawn in gray.
#'
#' @param dag A [dagitty::dagitty()] object, or a character string that
#'   [dagitty::dagitty()] can parse, such as `'dag { A -> Y }'`.
#'   Give node positions in the specification (`A [pos="0,0"]`) to fix the
#'   layout; otherwise ggdag chooses one.
#' @param conditioned Names of the nodes drawn as squares.
#' @param unmeasured Names of the nodes drawn in gray.
#' @param title Optional plot title, for example when two diagrams sit side
#'   by side.
#'
#' @returns A [ggplot2::ggplot()] object.
#' @export
#'
#' @examples
#' confounded <- 'dag { L [pos="0,1"] A [pos="1,0"] Y [pos="2,0"] L -> A L -> Y A -> Y }'
#' draw_dag(confounded, conditioned = "L")
draw_dag <- function(dag,
                     conditioned = character(),
                     unmeasured = character(),
                     title = NULL) {
  if (is.character(dag)) {
    dag <- dagitty::dagitty(dag)
  }
  stopifnot(inherits(dag, "dagitty"))

  ggdag::ggdag(dag, node = FALSE, text = FALSE, stylized = TRUE) +
    ggdag::theme_dag() +
    ggdag::geom_dag_point(
      # `.data` comes from rlang through NAMESPACE (R/win-package.R);
      # lintr sees that import only when the package is installed.
      # nolint start: object_usage_linter.
      ggplot2::aes(
        shape = .data$name %in% conditioned,
        color = .data$name %in% unmeasured
      ),
      # nolint end
      size = 14
    ) +
    ggplot2::scale_shape_manual(
      values = c("FALSE" = 16, "TRUE" = 15),
      guide = "none"
    ) +
    ggplot2::scale_color_manual(
      values = c("FALSE" = "steelblue", "TRUE" = "gray60"),
      guide = "none"
    ) +
    ggdag::geom_dag_text(color = "white", size = 4) +
    # Pad the panel so the outermost nodes are not clipped at its edges.
    ggplot2::scale_x_continuous(expand = ggplot2::expansion(add = 0.25)) +
    ggplot2::scale_y_continuous(expand = ggplot2::expansion(add = 0.25)) +
    ggplot2::labs(title = title)
}
