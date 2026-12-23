# Auswertung des Live-Experiments "Wem glauben wir?"
#
# Eingabe: daten.csv (Aufbau wie daten-vorlage.csv), eine Zeile pro Bogen
#   quelle   ki oder fachperson
#   a, b, c  Überzeugungsurteil 0 bis 10 (A ist korrekt, B und C sind fehlerhaft)
#   check    erinnerte Quelle: ki, fachperson oder weissnicht
# Fehlt daten.csv, werden Daten simuliert, um den Ablauf zu proben.
#
# Aufruf in diesem Ordner: Rscript auswertung.R

library(dplyr)
library(tidyr)
library(ggplot2)

simuliert <- !file.exists("daten.csv")

if (simuliert) {
  message("daten.csv fehlt: Es werden SIMULIERTE Daten verwendet.")
  set.seed(42)
  n <- 40
  urteil <- function(m) pmin(10, pmax(0, round(rnorm(n, m, 2))))
  d <- tibble(
    id = 1:n,
    quelle = rep(c("ki", "fachperson"), each = n / 2),
    a = urteil(6), b = urteil(5), c = urteil(7),
    check = quelle
  )
} else {
  d <- read.csv("daten.csv", strip.white = TRUE)
}

stopifnot(
  all(d$quelle %in% c("ki", "fachperson")),
  all(unlist(d[c("a", "b", "c")]) %in% c(0:10, NA))
)

# Nur Bögen mit allen drei Urteilen auswerten
vollstaendig <- d |> drop_na(a, b, c)
message("Ausgeschlossene unvollständige Bögen: ", nrow(d) - nrow(vollstaendig))

d <- vollstaendig |>
  mutate(
    quelle = factor(quelle, levels = c("ki", "fachperson"),
                    labels = c("KI", "Fachperson")),
    vertrauen = (a + b + c) / 3,          # Hauptmaß
    unterscheidung = a - (b + c) / 2      # Nebenmaß: korrekt minus fehlerhaft
  )

cat("\nMittelwerte je Gruppe\n")
d |>
  group_by(quelle) |>
  summarise(n = n(), across(c(a, b, c, vertrauen, unterscheidung), mean)) |>
  as.data.frame() |>
  print(digits = 2)

cat("\nErinnerte Quelle (Zeilen: tatsächliche Quelle auf dem Bogen)\n")
print(table(d$quelle, d$check, useNA = "ifany"))

differenz <- function(formel) {
  t <- t.test(formel, data = d)
  sprintf("%.2f, 95-%%-Konfidenzintervall [%.2f; %.2f]",
          t$estimate[1] - t$estimate[2], t$conf.int[1], t$conf.int[2])
}
cat("\nDifferenz KI minus Fachperson\n")
cat("  Vertrauen (Hauptmaß):      ", differenz(vertrauen ~ quelle), "\n")
cat("  Unterscheidung (Nebenmaß): ", differenz(unterscheidung ~ quelle), "\n")

lang <- d |>
  pivot_longer(c(a, b, c), names_to = "analyse", values_to = "urteil") |>
  mutate(analyse = factor(analyse, labels = c("A: Lern-App\n(korrekt)",
                                             "B: Tutorium\n(fehlerhaft)",
                                             "C: Schreibwerkstatt\n(fehlerhaft)")))

mittel <- lang |>
  group_by(analyse, quelle) |>
  summarise(m = mean(urteil), se = sd(urteil) / sqrt(n()),
            t = qt(.975, n() - 1), .groups = "drop")

p <- ggplot(lang, aes(quelle, urteil, color = quelle)) +
  geom_jitter(width = 0.15, height = 0.1, alpha = 0.35, size = 2.5) +
  geom_pointrange(data = mittel,
                  aes(y = m, ymin = m - t * se, ymax = m + t * se),
                  linewidth = 1.5, size = 1.2) +
  facet_wrap(~analyse) +
  scale_color_manual(values = c(KI = "#E69F00", Fachperson = "#0072B2"),
                     guide = "none") +
  scale_y_continuous(breaks = seq(0, 10, 2)) +
  coord_cartesian(ylim = c(0, 10)) +
  labs(
    title = paste0(if (simuliert) "SIMULIERTE DATEN: ",
                   "Wie überzeugend ist das Fazit?"),
    x = "Angebliche Quelle", y = "Urteil (0 bis 10)",
    caption = paste0("Mittelwert mit 95-%-Konfidenzintervall, n = ", nrow(d))
  ) +
  theme_minimal(base_size = 19) +
  theme(
    plot.title.position = "plot",
    plot.title = element_text(face = "bold"),
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    panel.grid.major.y = element_line(color = "#D9D9D9", linewidth = 0.6)
  )

ggsave("ergebnis.png", p, width = 10, height = 5.6, dpi = 200, bg = "white")
message("Diagramm gespeichert: ergebnis.png")
