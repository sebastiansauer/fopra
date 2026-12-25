# DAG im Buchstil zeichnen (statt plot(dagitty) mit blassen Pfeilen oder
# ggdag() mit schwarzen Knoten): blaue Knoten, dunkle Schrift, kräftige Pfeile.
#
# knoten: Tabelle mit name, x, y; optional "kontrolliert" (TRUE = grauer Knoten,
#         für Variablen, auf die bedingt wird)
# kanten: Tabelle mit von, nach; optional "label", "art" (Linientyp) und
#         "pfeil" (FALSE = Verbindung ohne Pfeilspitze, z. B. Scheinkorrelation)
# Eine Spalte "bild" in beiden Tabellen erzeugt Teilbilder.
# wort = TRUE: Namen als Kästen (Wörter); FALSE: Kreise (einzelne Buchstaben)
dag_blau <- "#80B9D9"  # "blue" mit 50 % Deckkraft auf Weiß, wie in gg_simple_dag()

zeichne_dag <- function(knoten, kanten, groesse = 5, kuerzen = 0.2, wort = TRUE,
                        ncol = 2) {
  if (!"label" %in% names(kanten)) kanten$label <- ""
  if (!"art" %in% names(kanten)) kanten$art <- "solid"
  if (!"pfeil" %in% names(kanten)) kanten$pfeil <- TRUE
  if (!"kontrolliert" %in% names(knoten)) knoten$kontrolliert <- FALSE
  knoten$fuellung <- ifelse(knoten$kontrolliert, gitterfarbe, dag_blau)
  schluessel <- intersect("bild", names(knoten))
  orte <- knoten[c("name", "x", "y", schluessel)]

  e <- kanten |>
    dplyr::left_join(orte, by = c(von = "name", schluessel)) |>
    dplyr::left_join(orte, by = c(nach = "name", schluessel), suffix = c("", "2")) |>
    dplyr::mutate(dx = x2 - x, dy = y2 - y,
                  xa = x + kuerzen * dx, xe = x2 - kuerzen * dx,
                  ya = y + kuerzen * dy, ye = y2 - kuerzen * dy)

  kante <- function(daten, spitze) {
    ggplot2::geom_segment(
      data = daten,
      ggplot2::aes(x = xa, y = ya, xend = xe, yend = ye, linetype = I(art)),
      arrow = spitze, linewidth = 0.6, color = fast_schwarz)
  }
  spitze <- grid::arrow(length = grid::unit(0.3, "cm"), type = "closed")

  p <- ggplot2::ggplot(knoten, ggplot2::aes(x, y)) +
    kante(e[e$pfeil, ], spitze) +
    kante(e[!e$pfeil, ], NULL) +
    ggplot2::geom_text(data = e,
                       ggplot2::aes(x = (xa + xe) / 2, y = (ya + ye) / 2 + 0.1, label = label),
                       size = groesse, fontface = "bold", color = fast_schwarz) +
    ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = 0.2)) +
    ggplot2::coord_cartesian(clip = "off") +
    theme_leer() +
    ggplot2::theme(strip.text = ggplot2::element_text(face = "bold",
                                                      margin = ggplot2::margin(b = 8)),
                   panel.spacing = grid::unit(1.5, "lines"))

  p <- if (wort) {
    p + ggplot2::geom_label(ggplot2::aes(label = name, fill = I(fuellung)),
                            color = fast_schwarz, size = groesse, fontface = "bold",
                            linewidth = 0, label.padding = grid::unit(0.4, "lines")) +
      ggplot2::scale_x_continuous(expand = ggplot2::expansion(mult = 0.3))
  } else {
    p + ggplot2::geom_point(ggplot2::aes(color = I(fuellung)), size = 10) +
      ggplot2::geom_text(ggplot2::aes(label = name), size = groesse, fontface = "bold",
                         color = fast_schwarz) +
      ggplot2::scale_x_continuous(expand = ggplot2::expansion(mult = 0.1))
  }
  if (length(schluessel)) p <- p + ggplot2::facet_wrap(~bild, ncol = ncol)
  p
}
