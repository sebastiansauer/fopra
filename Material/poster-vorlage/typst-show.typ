// Reicht die Angaben aus dem Kopf von poster.qmd weiter. Bitte nicht ändern.
#show: doc => poster(
$if(title)$ title: [$title$], $endif$
$if(autoren)$ autoren: [$autoren$], $endif$
$if(einrichtung)$ einrichtung: [$einrichtung$], $endif$
$if(kernaussage)$ kernaussage: [$kernaussage$], $endif$
$if(hinweis)$ hinweis: [$hinweis$], $endif$
$if(quellen)$ quellen: [$quellen$], $endif$
$if(qr)$ qr: "$qr$", $endif$
$if(qr-text)$ qr-text: [$qr-text$], $endif$
$if(fontsize)$ fontsize: $fontsize$, $endif$
$if(lang)$ lang: "$lang$", $endif$
  doc,
)
