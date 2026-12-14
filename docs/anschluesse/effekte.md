# Anschlüsse der Effekt-Session

`FxView` läuft ohne jede Änderung außerhalb von `scripts/view/fx/`. Die folgenden Punkte verbinden es besser mit dem Rest. Nach Wichtigkeit sortiert.

## 1. Niederlage sichtbar machen (`scripts/main.gd`, Integration)
`battle_lost` ruft heute sofort `end_battle` auf, der Nebel über der Quelle ist damit nie zu sehen. Statt

```gdscript
sim.battle_lost.connect(func(_wave: int) -> void: end_battle.call_deferred())
```

besser

```gdscript
sim.battle_lost.connect(func(_wave: int) -> void:
	var lost_sim := sim
	get_tree().create_timer(2.4).timeout.connect(func() -> void:
		if sim == lost_sim:
			end_battle()))
```

## 2. Tempo durchreichen (`scripts/main.gd`)
Damit Geschosse bei 2x und 4x entsprechend schneller fliegen:

```gdscript
hud.speed_changed.connect(func(factor: float) -> void:
	speed = factor
	fx.tempo = factor)
```

## 3. Tau-Anzeige als Ziel der Tropfen (Oberfläche und Integration)
Standardziel ist `Vector2(350, 52)` (die Tau-Zahl der heutigen Platzhalter-Anzeige). Wunsch an `Hud`: `func tau_anchor() -> Vector2` (Mitte des Tau-Symbols in Bildschirmkoordinaten) und eine Methode zum kurzen Aufhüpfen. In `main.gd` nach `hud.bind(sim)`:

```gdscript
fx.tau_target = hud.tau_anchor()
fx.tau_arrived.connect(func(amount: int) -> void:
	hud.pulse_tau()
	audio.ui("tau"))
```

`tau_arrived(amount)` meldet jeden angekommenen Tropfen (Klang und Puls bitte drosseln, es kommen viele).

## 4. Ruhige Bewegung (Stand, Oberfläche, Integration)
Es gibt noch keine Einstellung. Vorschlag: `Profile.calm_motion: bool = false`, ein Schalter im Lager, in `main.gd` `fx.calm = profile.calm_motion`. `FxView` dämpft dann Wackeln, Blitze, Randleuchten und das Flackern des Kettenblitzes.

## 5. Zucken beim Einschlag statt beim Abschuss (Figuren, optional)
Die Simulation meldet den Schaden sofort, `FxView` zeigt Zahl und Verpuffen erst beim Einschlag (bis 0,3 s später), `UnitViews` ruft `hurt()` aber schon beim Abschuss auf. Passend wäre in `UnitViews._on_enemy_damaged` eine Wartezeit von `FxStyle.of(String(source.stats["element"])).flight / tempo` (Sturm: 0). Besiegte Gegner stellt `FxView` bis zum Einschlag selbst als Nebelschemen dar, dafür ist nichts zu tun.

## Annahmen über fremde Teile
- Geschosse starten in Höhe 0,8 / 1,05 / 1,3 m (Stufe 1 bis 3), siehe `FxMoments.mouth`. Weicht die Schnauze der Figuren stark ab, dort anpassen.
- Treffer auf die Quelle und Niederlage spielen am letzten Wegpunkt.
- Kamerawackeln verschiebt nur `Camera3D.h_offset` und `v_offset`, nie die Position. `CameraRig` sollte diese zwei Werte nicht selbst benutzen.
- Die Verwandlung im Lager hat kein Signal der Simulation und ist hier nicht enthalten.
