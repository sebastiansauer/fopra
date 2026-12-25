# Hinweise für Claude: Buch „Forschungsprojekt“ (fopra)

Quarto-Buch (HTML) mit zwei Foliendecks in `slides/`. Sprache: Deutsch.

## Rendern und Veröffentlichen

- Die GitHub-Action rendert ohne R aus `_freeze/`. Geänderte Kapitel also lokal rendern (`quarto render <kapitel>.qmd --to html`) und `_freeze/<kapitel>/` mit committen.
- Die Folien binden Abbildungen aus `_freeze/<kapitel>/figure-html/` ein. Labels von `fig-*`-Chunks daher nur zusammen mit dem Pfad in `slides/*.qmd` umbenennen.
- Wer `Material/*-vorlage/` ändert, aktualisiert auch die gleichnamige ZIP-Datei.

## Diagramme

Es gelten die Regeln aus *Start:Bayes* (Repo `04_start-bayes`), damit beide Bücher gleich aussehen. Sie stehen im Skill `ggplot-diagramme` und dort in `references/start-bayes.md`. **Vor jeder Arbeit an einem Diagramm diesen Skill laden.**

**Grundsatz:** Gestaltungsentscheidungen stehen zentral in `_common.R` (Theme, Farben, Automatik, Bausteine), nie im einzelnen Diagramm. `.Rprofile` lädt die Datei vor jedem Kapitel. Kein `theme_set()`, kein `theme_minimal()`/`theme_void()`, keine Hex-Codes oder Farbnamen in den Kapiteln.

Das Wichtigste in Kürze:

- **Farben:** Grau ist der Standard (`dunkelgrau`, `mittelgrau`). Farbe nur zum Hervorheben oder für Gruppen: 2 Gruppen `orange` und `blue`, sonst die Folge `okabe_linie`. Trendlinie blau. Kein Gelb. Text in `textfarbe(farbe)`, fett.
- **Gruppen nie nur über Farbe:** zusätzlich Symbol (`shape`) oder direkte Beschriftung.
- **Aussage ins `fig-cap`**, dann kein Plot-Titel. `fig-alt` immer setzen.
- **Direkt beschriften** statt Legende; Schlüssel im y-Titel mit `gruppen_schluessel()`.
- **Balken:** Werte an den Balken, dazu `theme_balken()`; bei liegenden Balken `theme_balken(liegend = TRUE)`.
- **Bezugslinien:** `referenzlinie()` und `referenz_text()`.
- **Zahlen in Beschriftungen:** `sprintf("%.2f", x)`, nicht `round()`. Dezimalpunkt.
- **Berechnete Kurven** (keine Rohdaten): `+ tufte_aus()`.

Ergänzungen dieses Buchs gegenüber *Start:Bayes*:

- **DAGs:** `zeichne_dag()` aus `funs/zeichne_dag.R`; für DAGs aus `dagify()` auch `gg_simple_dag()` und `gg_fancy_dag()`. Nicht `plot(dagitty)` (blasse Pfeile) oder `ggdag()` (schwarze Knoten). Kontrollierte Variablen sind grau.
- **Paketgrafiken:** `_common.R` gleicht auch `see`, `ggstatsplot`, `bayesplot`, `correlation` und `ggpubr` an den Buchstil an. Im Kapitel ist dafür nichts nötig, mit einer Ausnahme: `plot(hdi())` und `plot(rope())` bekommen `scale_fill_intervall()`, in sichtbarem Code `scale_fill_okabeito(order = c(5, 1))`. Beides ergibt Blau für das Intervall und Orange für die Ränder.
- **Sichtbarer Lehrcode** (`echo: true`) und die Vorlagen in `Material/` sollen bei Studierenden ohne `_common.R` laufen. Dort sind Hex-Codes der Palette erlaubt (`#0072B2`, `#E69F00`, `#999999`), eigene Bausteine und Konstanten dagegen zu vermeiden.
- `Material/poster-vorher.qmd` ist absichtlich ein schlechtes Beispiel. Nicht angleichen.

Nach Änderungen an Diagrammen: Kapitel rendern und die Abbildungen ansehen (abgeschnittene Labels, Überlappungen).
