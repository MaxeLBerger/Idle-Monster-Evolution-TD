# Anschlüsse der Figuren-Session

## 1. Reichweite beim Antippen zeigen (Integration, `scripts/main.gd`)

`UnitViews.show_range(slot)` zeichnet den Reichweitenkreis; -1 oder ein leerer Platz blendet ihn aus.

```gdscript
# bei den übrigen Feldern
var units: UnitViews

# in start_battle(): statt `var units := UnitViews.new()`
units = UnitViews.new()

# am Ende von tap(slot)
units.show_range(slot)
```

## 2. Porträts (Oberfläche)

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

## 3. Einstellung "ruhige Bewegung" (Oberfläche oder Integration)

`UnitFigure.calm_motion = true` dämpft Blitzen und Zittern. Die Einstellung selbst und ihr
Speicherplatz im `Profile` fehlen noch.

## 4. Für die Effekt-Session

`UnitViews.figure_at(slot)` und `figure_of(enemy)` liefern die Figur; `figure.height`,
`figure.radius` und `figure.position` helfen beim Zielen. Verpuffen, Lebensbalken,
Stärkungsring und Treffer-Aufblitzen erledigt die Figur selbst, das braucht kein FX doppelt.

## 5. Größe auf dem Spielfeld (Welt-Session / Integration)

`UnitViews.FIELD_SCALE` vergrößert Stufe 1 und 2 im Kampf (1,25 / 1,12 / 1,0). Rückt die
Kamera näher an das Feld, kann alles auf 1,0 zurück.
