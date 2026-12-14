# Anschlüsse der Effekt-Session

Stand nach Runde 2. Verbunden sind in `main.gd`: verzögerte Niederlage, `fx.tempo`, `fx.tau_target`, `fx.tau_arrived` und `fx.calm` (beim Start des Kampfs). `FxView` hört nur auf Signale von `BattleSim` und liest den Zustand, es schreibt nie in die Simulation.

## Was `FxView` zeigt
- Angriffe je Monsterlinie und Stufe (`fx_attacks.gd`).
- Die zwölf Fähigkeiten aus `AbilityCatalog` (`fx_abilities.gd`). Zahlen und Tautropfen warten bis zum Einschlag, `FxAbilities.IMPACT` nennt die Sekunden je Fähigkeit.
- Dauerhafte Zeichen aus dem Zustand (`fx_states.gd`): Aura, Verlangsamung, Wurzeln, Betäubung, Brand, Marke, Panzerbruch, Schild, Sprint, Rückstoß, Schwäche des Nebelfürsten, Benommenheit, Eile, "Fähigkeit bereit" bei Handbedienung.
- Einmalige Ereignisse (`fx_events.gd`): Fähigkeit bereit, Schild fort und zurück, Heilung mit "+N", Teilen, Sprint, Bossphase, Gefolge, Atem, Lebenspunkt zurück, Kampagne geschafft.
- Brandschaden nur klein in Orange, anfällige Treffer größer und heller, widerstandene kleiner und grauer, vom Schild geschluckte blassblau.
- Verpuffen, Lebensbalken und Treffer-Blitzen der Gegner macht die Figur; hier kommen nur Bodenring und Tautropfen dazu (beim Boss das große Ende).

## Offen: Figuren (`scripts/view/units/unit_views.gd`)
`_on_enemy_damaged` ruft `figure.hurt()` sofort auf, also schon beim Abschuss und bei jedem Brandtick. Passend wäre:
- bei `e.last_kind == "brand"` kein `hurt()`,
- bei `"treffer"` eine Wartezeit von `FxStyle.of(element).flight / tempo` (Sturm: 0),
- bei `"faehigkeit"` eine Wartezeit von `FxAbilities.IMPACT[source.ability] / sqrt(tempo)`.

Ebenso verschwindet die Figur eines besiegten Gegners beim Abschuss und nicht erst beim Einschlag (höchstens 0,34 s früher als die Zahl).

## Annahmen über fremde Teile
- Figurenmaße kommen aus `UnitFactory` und `UnitViews.FIELD_SCALE` (`fx_sizes.gd`).
- Quelle und Nebeltor liegen wie in `ValleyLayout` jenseits der Wegenden (`SPRING_OFFSET`, `GATE_OFFSET`).
- Bodenzeichen liegen 0,12 bis 0,2 m hoch, damit Gras und Kiesel sie nicht verdecken.
- Kamerawackeln verschiebt nur `Camera3D.h_offset` und `v_offset`, nie die Position.
- `ability_used` liefert bei Segen `MonsterUnit`, sonst `EnemyUnit`.

## Messung
80 Gegner, vierfaches Tempo, jede Fähigkeit sobald bereit, `mobile`-Renderer, 1600x900, RTX 4070 Ti SUPER, Rechner nebenbei belegt:

| | ohne Effekte | mit Effekten |
|---|---|---|
| Bildzeit Mittel | 3,9 bis 4,7 ms | 5,4 bis 6,0 ms |
| Bildzeit p95 | 6,3 bis 7,9 ms | 8,4 bis 9,2 ms |
| Skript der Effekte | | 1,3 bis 1,4 ms (p95 2,6, höchstens 5,7) |
| Teilchen höchstens | | 1914 |

Auf Android ist nichts gemessen.

Nachstellen: `scripts/view/fx/fx_lab.gd` (`--bilder <Ordner> [--nur=<Teil>]` oder `--messen`), nur unter dem Godot-Mutex aus `tools/godot.ps1` starten.
