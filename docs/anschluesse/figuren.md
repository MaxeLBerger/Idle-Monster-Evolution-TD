# Anschlüsse der Figuren-Session

`UnitViews.show_range` ist angeschlossen (`scripts/main.gd`). Für die zweite Runde ist an
fremden Ordnern nichts nötig: Zustände, Flugzeit und Spielfeldgröße regelt `UnitViews` selbst.

## Porträts (Oberfläche)

```gdscript
var view := SubViewport.new()
view.size = Vector2i(256, 256)
view.own_world_3d = true
view.transparent_bg = true
view.msaa_3d = Viewport.MSAA_4X
var figure := UnitFactory.monster(id, stage)
view.add_child(figure)
UnitFactory.portrait_setup(view, figure)  # Licht und passende Kamera
```

Die Figur atmet und blinzelt von selbst. Nach Verwandlung oder Levelaufstieg passt
`figure.celebrate()`, zum Auftauchen `figure.appear()`. Viele gleichzeitige Porträts mit
`UPDATE_ALWAYS` kosten Leistung: in Listen lieber `UPDATE_ONCE`.

Der Bodenschatten entsteht erst im ersten Bild nach dem Einhängen. Wer für Silhouetten alle
Teile direkt nach `add_child` umfärbt (`TalPortrait`), trifft ihn deshalb nicht mehr.

## Was die Figur selbst zeigt (Effekt-Session: bitte nicht doppeln)

| Zustand | Anzeige an der Figur |
|---|---|
| Leben | Balken, sobald verletzt; heller Streifen für den Restschild |
| Schild | Kuppel, je weniger Schild desto blasser; weg, wenn gebrochen |
| `stun_kind` "wurzel" / "betaeubt" | Wurzeln am Boden / Sterne über dem Kopf, Augen halb zu |
| `daze_left` der Monster | Sterne wie bei "betaeubt" |
| Boss-Phase 2 / 3 | Frostschilde kreisen / Zornflammen, rotes Glühen, kurzes Aufbäumen |
| Stärkung | wächst 6 % je Stufe; ab 2 Ring und Funken, 4 Krone, 5 Lichtkranz und zweiter Ring |
| Treffer, Verpuffen | Zucken beim Einschlag, Funken beim Verschwinden |

Brand, Verlangsamung, Markierung, gebrochene Panzerung, Heilung, Teilung und Atem zeigt die
Figur nicht eigens; dafür sind die Signale der Simulation da.

`UnitViews.figure_at(slot)` und `figure_of(enemy)` liefern die Figur; `figure.height`,
`figure.radius` und `figure.position` helfen beim Zielen.

## Verpuffen und Zeichenaufrufe (Plattform-Session)

Alle Funken und Wölkchen eines Elternknotens teilen sich `FigurePoof.of(parent)`: zwei
`MultiMesh` mit festem Vorrat (je 240), also höchstens zwei Zeichenaufrufe. `UnitViews` lässt
höchstens `MAX_VANISHING` (10) Gegner zugleich schrumpfen, weitere verschwinden sofort in ihren
Funken. Auch die Bodenschatten aller Gegner sind ein einziger Aufruf (`FigureShadows`). Reicht
das Budget einmal nicht mehr: die Lebensbalken sind noch je Gegner ein eigener Aufruf und
ließen sich ebenso bündeln.

## Trefferzeitpunkt

`UnitViews` wartet bei `last_kind == "treffer"` die Flugzeit `FxStyle.of(element).flight / tempo`
ab. `tempo` liest es bei der `FxView` im selben Elternknoten; wer das anders will, setzt
`UnitViews.tempo`.

## Einstellung "ruhige Bewegung"

`UnitFigure.calm_motion` dämpft Blitzen und Zittern, `scripts/main.gd` setzt es.

## Größe auf dem Spielfeld

`UnitViews.FIELD_SCALE` vergrößert die Monster im Kampf je Stufe (1,65 / 1,38 / 1,12), dazu
kommen Umriss und hellerer Saum (`UnitFigure.set_field`). Rückt die Kamera näher an das Feld,
kann die Vergrößerung kleiner werden.
