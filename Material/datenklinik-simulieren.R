# Simuliert den fehlerhaften Export für das Unterrichtsprojekt "Datenklinik".
# Alle Daten sind ausgedacht. Kapitel: "Daten aufbereiten"
# Achtung: Das Skript verrät alle eingebauten Fehler.
# Ergebnis: datenklinik.csv, im aktuellen Ordner

library(tidyverse)

simuliere_datenklinik <- function() {
  set.seed(2027)
  n <- 84
  antwort <- function(x) pmin(pmax(round(x + rnorm(n, sd = 0.7)), 1), 7)

  d <-
    tibble(
      CASE = sort(sample(201:360, n)),
      MODE = "interview",
      ZG01 = sample(rep(1:2, each = n / 2)),
      # Wahrheit: am Schreibtisch (2) 0.8 Punkte weniger Konzentration
      wahr = 4.6 - 0.8 * (ZG01 == 2) + rnorm(n, sd = 0.8),
      KO01_01 = antwort(wahr),
      KO01_02 = 8 - antwort(wahr),     # umgepoltes Item, wie im Codebook
      KO01_03 = antwort(wahr),
      AL01 = as.character(sample(19:29, n, replace = TRUE)),
      TIME_SUM = round(rnorm(n, mean = 840, sd = 60)),   # Sekunden
      FINISHED = 1
    ) |>
    select(-wahr)

  # Jeder Fehler trifft andere Zeilen
  z <- sample(n)

  d$MODE[z[1:3]] <- "pretest"                              # Testläufe
  d[z[1:3], c("KO01_01", "KO01_02", "KO01_03")] <- 1       # nur durchgeklickt
  d$TIME_SUM[z[1:3]] <- c(41, 38, 55)
  d$KO01_01[z[4]] <- 55                                    # Tippfehler
  d$KO01_03[z[5:9]] <- -9                                  # nicht beantwortet
  d[z[10], c("KO01_01", "KO01_03")] <- -9                  # nur ein Item übrig
  d$AL01[z[11:13]] <- c("23 Jahre", "zweiundzwanzig", "2004")
  d$TIME_SUM[z[14]] <- 130                                 # schnell, kein Fehler
  d[z[15:16], c("KO01_01", "KO01_02", "KO01_03", "AL01")] <- NA   # Abbruch
  d$FINISHED[z[15:16]] <- 0
  d$ZG01[z[15]] <- NA                                      # Abbruch vor Zuteilung

  # Zwei Fälle stehen doppelt in der Datei
  bind_rows(d, d[z[17:18], ]) |>
    arrange(CASE)
}

# ---- speichern ----
write_csv(simuliere_datenklinik(), "datenklinik.csv", na = "")
