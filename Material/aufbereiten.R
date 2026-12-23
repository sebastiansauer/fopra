# Bereitet den SoSci-Export der Beispielstudie "Handy und Konzentration" auf.
# Kapitel: "Daten aufbereiten: vom Export zum sauberen Datensatz"
# Die Rohdatei wird nur gelesen, nie verändert.
# Immer von oben bis unten laufen lassen, am besten in einer neuen R-Sitzung.

# ---- pfade ----
library(tidyverse)

probe <- TRUE  # TRUE: simulierte Daten, FALSE: echte Daten

if (probe) {
  datei_roh    <- "daten-simuliert.csv"
  datei_sauber <- "daten-simuliert-sauber.rds"
} else {
  datei_roh    <- "../studie-rohdaten/sosci-export.csv"
  datei_sauber <- "../studie-rohdaten/daten-sauber.rds"
}

# ---- einlesen ----
export <- read_csv(datei_roh)

# ---- export-pruefen ----
dim(export)                         # Zeilen und Spalten
export |> count(ZG01, FINISHED)     # Gruppen und Abbrüche
sum(duplicated(export$CASE))        # doppelte Nummern: sollte 0 sein

# ---- umbenennen ----
d <- export |>
  select(id = CASE, handy = ZG01, k1 = KO01_01, k2 = KO01_02, k3 = KO01_03,
         ort = KF01, unterbrochen = KF02, alter = SD01, FINISHED)

# ---- fehlend-zaehlen ----
d |>
  pivot_longer(-c(id, FINISHED), names_to = "variable", values_to = "wert") |>
  summarise(
    leer = sum(is.na(wert)),
    negativ = sum(wert < 0, na.rm = TRUE),
    .by = variable
  )

# ---- fehlend ----
d <- d |>
  mutate(across(c(k1, k2, k3, ort, unterbrochen, alter),
                \(x) if_else(x < 0, NA, x)))

# ---- beschriften ----
d <- d |>
  filter(!is.na(handy)) |>          # nur wer zugeteilt wurde
  mutate(
    handy = factor(handy, levels = 1:2, labels = c("Nebenraum", "Schreibtisch")),
    ort = factor(ort, levels = 1:3,
                 labels = c("Nebenraum", "Schreibtisch", "woanders")),
    unterbrochen = factor(unterbrochen, levels = 1:2, labels = c("nein", "ja")),
    alter = factor(alter, levels = 1:3, labels = c("18-24", "25-29", "30 oder älter"))
  )

# ---- umpolen ----
d <- d |>
  mutate(k2 = 8 - k2)               # genau einmal!

# ---- umpolen-pruefen ----
d |>
  select(k1, k2, k3) |>
  cor(use = "pairwise.complete.obs") |>
  round(2)

# ---- konz ----
d <- d |>
  mutate(
    beantwortet = rowSums(!is.na(pick(k1, k2, k3))),
    konz = if_else(beantwortet >= 2,
                   rowMeans(pick(k1, k2, k3), na.rm = TRUE), NA)
  )

# ---- markieren ----
d <- d |>
  mutate(
    status = case_when(
      !is.na(konz)  ~ "ausgewertet",
      FINISHED == 0 ~ "vor den Items abgebrochen",
      .default = "zu wenige Items beantwortet"
    ),
    anderer_ort = as.character(ort) != as.character(handy)
  )

# ---- zaehlen ----
d |>
  summarise(
    zugeteilt = n(),
    beendet = sum(FINISHED),
    ausgewertet = sum(!is.na(konz)),
    .by = handy
  )

# ---- gruende ----
d |> count(handy, status)

# ---- selbstpruefung ----
stopifnot(
  !anyDuplicated(d$id),                             # jede Person nur einmal
  all(c(d$k1, d$k2, d$k3) %in% c(1:7, NA)),         # nur gültige Antworten
  all(between(d$konz, 1, 7), na.rm = TRUE),         # Skala eingehalten
  nrow(d) == sum(!is.na(export$ZG01))               # niemand verloren
)

# ---- speichern ----
write_rds(d, datei_sauber)
