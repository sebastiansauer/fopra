# Simuliert die Daten für das Unterrichtsprojekt "Viele Teams, ein Datensatz".
# Alle Daten sind ausgedacht. Kapitel: "Modellieren praktisch"
# Achtung: Das Skript verrät die eingebaute Wahrheit.
# Ergebnis: viele-teams.csv, im aktuellen Ordner

library(tidyverse)

simuliere_viele_teams <- function(n = 300) {
  set.seed(2027)
  tibble(
    id = 1:n,
    # Konfundierer: Wer wenig weiß, sucht sich eher eine Lerngruppe
    vorwissen = pmin(pmax(round(rnorm(n, mean = 10, sd = 3)), 0), 20),
    lerngruppe = if_else(runif(n) < plogis(-0.4 * (vorwissen - 10)), "ja", "nein"),
    # Mediator: In der Lerngruppe lernt man 1.5 Stunden mehr pro Woche
    stunden = pmax(round(4 + 1.5 * (lerngruppe == "ja") + rnorm(n, sd = 1.2), 1), 0),
    # Klausur: 3 Punkte direkt und 1.5 * 2 = 3 Punkte über die Stunden, zusammen 6
    punkte = 30 + 3 * (lerngruppe == "ja") + 2 * stunden + 2 * (vorwissen - 10) +
      rnorm(n, sd = 6),
    # Kollision: Lerngruppe und Klausur machen beide zufrieden
    zufrieden = 4 + 1 * (lerngruppe == "ja") + 0.1 * (punkte - 40) + rnorm(n, sd = 0.7)
  ) |>
    mutate(
      punkte = pmin(pmax(round(punkte), 0), 90),
      zufrieden = pmin(pmax(round(zufrieden), 1), 7)
    ) |>
    select(id, lerngruppe, vorwissen, stunden, zufrieden, punkte)
}

# ---- speichern ----
write_csv(simuliere_viele_teams(), "viele-teams.csv")
