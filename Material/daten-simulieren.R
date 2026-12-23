# Simuliert einen SoSci-Export zur Beispielstudie "Handy und Konzentration".
# Alle Daten sind ausgedacht. Kapitel: "Generalprobe mit simulierten Daten"
# Ergebnis: daten-simuliert.csv (45 Zeilen, 9 Spalten), im aktuellen Ordner

# ---- simulieren ----
library(tidyverse)

# n = Personen PRO GRUPPE, die den Fragebogen beenden (Vielfaches von 20)
# effekt = Schreibtisch minus Nebenraum, in Punkten
simuliere_export <- function(n = 20, effekt = -0.5) {
  mal <- n / 20

  # Wer wird zugeteilt, und wer bricht wann ab?
  d <-
    tribble(
      ~ZG01, ~abbruch,        ~wie_viele,
      1,     "nie",           20,
      1,     "vor den Items", 1,
      1,     "nach den Items", 1,
      2,     "nie",           20,
      2,     "vor den Items", 1,
      NA,    "vor Zuteilung", 2
    ) |>
    uncount(wie_viele * mal) |>
    slice_sample(prop = 1)
  N <- nrow(d)

  # Antwort auf einer Skala von 1 bis 7, mit etwas Messfehler
  antwort <- function(x) pmin(pmax(round(x + rnorm(N, sd = 0.7)), 1), 7)

  d <-
    d |>
    mutate(
      CASE = sort(sample(100 + 1:(2 * N), N)),  # Nummern mit Lücken
      # Hier steckt die Wahrheit:
      wahr = 4.5 + if_else(ZG01 == 2, effekt, 0) + rnorm(N, sd = 0.9),
      KO01_01 = antwort(wahr),
      KO01_02 = 8 - antwort(wahr),              # umgepoltes Item
      KO01_03 = antwort(wahr),
      KF01 = ZG01,                              # Handy lag wie zugeteilt
      KF02 = sample(1:2, N, replace = TRUE, prob = c(0.85, 0.15)),
      SD01 = sample(1:3, N, replace = TRUE, prob = c(0.75, 0.20, 0.05)),
      FINISHED = if_else(abbruch == "nie", 1, 0)
    )

  # Makel 1: Nach einem Abbruch bleiben die Felder leer
  d <-
    d |>
    mutate(
      across(KO01_01:KO01_03, \(x) if_else(abbruch == "vor den Items", NA, x)),
      across(KF01:SD01, \(x) if_else(abbruch == "nie", x, NA))
    )

  # Zieht zufällige Zeilen unter den Personen, die fertig wurden
  ziehe <- function(gruppe, k) {
    sample(which(d$FINISHED == 1 & d$ZG01 %in% gruppe), k * mal)
  }

  # Makel 2: Das Handy lag nicht dort, wo es liegen sollte
  anders <- ziehe(1, 2)
  d$KF01[anders] <- rep(2:3, times = mal)
  d$KF01[ziehe(2, 2)] <- 3

  # Makel 3: Fragen gesehen, aber nicht beantwortet
  d$KO01_01[ziehe(1:2, 1)] <- -9
  d$KO01_03[ziehe(1:2, 2)] <- -9
  d[ziehe(2, 1), c("KO01_01", "KO01_02", "KO01_03")] <- -9
  d$KF01[ziehe(1:2, 1)] <- -9
  d$SD01[ziehe(1:2, 2)] <- -9

  d |>
    select(CASE, ZG01, KO01_01:KO01_03, KF01, KF02, SD01, FINISHED)
}

# ---- speichern ----
set.seed(42)
export <- simuliere_export()
write_csv(export, "daten-simuliert.csv", na = "")
