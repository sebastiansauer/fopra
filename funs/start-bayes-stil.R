# Zusätze für die aus "Start:Bayes!" übernommenen Kapitel (076, 077).
# Der Diagrammstil selbst (Farben, Theme, Automatik) steht nur in _common.R.
# _common.R registriert auch eine Tabellenausgabe (knit_print); hier soll die von
# Quarto (df-print: paged) gelten, daher danach wiederherstellen.
local({
  tabellen <- utils::getS3method("knit_print", "data.frame", optional = TRUE,
                                 envir = asNamespace("knitr"))
  source("_common.R", local = globalenv())
  if (!is.null(tabellen))
    registerS3method("knit_print", "data.frame", tabellen, envir = asNamespace("knitr"))
})

# Quizfragen: Ein exams2forms()-Chunk wird sonst nur nach seinem eigenen Code
# gecacht, nicht nach dem Inhalt der eingebundenen Aufgaben in exr/ -- eine
# geaenderte Aufgabe (z. B. nach sync_start_bayes.R in der Aufgabensammlung)
# kaeme weiter alt aus dem Cache. Daher geht ein Hash ueber alle exr/*/*.Rmd in
# den Cache-Schluessel jedes Chunks ein, der exams2forms() aufruft.
exr_files_hash <- local({
  files <- sort(Sys.glob("exr/*/*.Rmd"))
  tmp <- tempfile(); on.exit(unlink(tmp))
  writeLines(unname(tools::md5sum(files)), tmp)
  unname(tools::md5sum(tmp))
})
local({
  bisher <- knitr::opts_hooks$get("label")
  knitr::opts_hooks$set(label = function(options) {
    options <- bisher(options)
    if (grepl("\\bexams2forms\\s*\\(", paste(options$code, collapse = "\n"))) {
      options$cache.extra <- list(options$cache.extra, exr_files_hash)
    }
    options
  })
})

options(
  dplyr.print_min = 6,
  dplyr.print_max = 6,
  pillar.max_footer_lines = 2,
  pillar.min_chars = 15,
  stringr.view_n = 6,
  # Temporarily deactivate cli output for quarto
  cli.num_colors = 0,
  cli.hyperlink = FALSE,
  pillar.bold = TRUE,
  digits = 2,
  width = 77 # 80 - 3 for #> comment
)

if (knitr:::is_latex_output()) {

  # add font for plots in PDF output:

  showtext::showtext_auto(TRUE)  # use "showtext" automatically

  # Sucht eine Schriftart ueber die systemweite Fontregistrierung (funktioniert
  # plattformunabhaengig auf macOS/Linux/Windows), statt einen festen Pfad
  # anzunehmen -- Schriftpfade unterscheiden sich je nach Betriebssystem und
  # Rechner. Ist die Schrift auf der aktuellen Maschine nicht installiert,
  # wird registrierung uebersprungen (mit Hinweis), statt mit einem Fehler
  # abzubrechen.
  add_system_font <- function(sysfonts_name, family) {
    hit <- systemfonts::system_fonts()
    hit <- hit[tolower(hit$family) == tolower(family) &
                 tolower(hit$style) %in% c("regular", "normal"), ]
    if (nrow(hit) == 0) {
      hit <- systemfonts::system_fonts()
      hit <- hit[tolower(hit$family) == tolower(family), ]
    }
    if (nrow(hit) == 0) {
      message("Schrift '", family, "' nicht gefunden -- ",
              "ueberspringe font_add() fuer '", sysfonts_name, "'.")
      return(invisible(NULL))
    }
    sysfonts::font_add(sysfonts_name, regular = hit$path[1])
  }

  add_system_font("Lato Regular", "Lato")
  add_system_font("Lato", "Lato")
  add_system_font("Font Awesome", "FontAwesome")
  add_system_font("Roboto Regular", "Roboto")

  }
