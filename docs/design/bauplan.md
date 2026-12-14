# Bauplan

## Ablauf im Spiel
Lager (`Hub`) -> Kampf (`BattleSim` + Darstellung) -> Heimkehr (`Progression.apply_battle`) -> Lager.
`scripts/main.gd` verbindet die Teile. Spielfeld: `MapData`, `Vector2(x, y)` = `Vector3(x, 0, y)`, die Spielebene ist flach bei Höhe 0.

## Wer welche Dateien ändert

| Session | Darf ändern |
|---|---|
| kampf | `scripts/logic/battle/`, `scripts/data/`, `tests/test_battle_*.gd`, `tools/balance/` |
| meta | `scripts/logic/meta/`, `tests/test_meta_*.gd` |
| welt | `scripts/view/world/`, `scripts/view/camera/`, `assets/world/`, `tools/blender/welt_*`, `tests/test_welt_*.gd` |
| figuren | `scripts/view/units/`, `assets/units/`, `tools/blender/figur_*`, `tests/test_figur_*.gd` |
| effekte | `scripts/view/fx/`, `assets/fx/`, `tests/test_fx_*.gd` |
| oberflaeche | `scripts/ui/`, `assets/ui/`, `tests/test_ui_*.gd` |
| klang | `scripts/audio/`, `assets/audio/`, `tools/audio/`, `tests/test_klang_*.gd` |
| plattform | `.github/`, `export_presets.cfg`, `project.godot`, `tools/*.ps1`, `tools/*.sh`, `scripts/platform/`, `scripts/dev/bench.gd` |
| Integration (Fundament) | `scripts/main.gd`, `scripts/dev/autotest.gd`, `scripts/dev/screenshots.gd`, `docs/design/`, `CLAUDE.md`, `README.md` |

Braucht eine Session etwas aus fremden Dateien (neuer Aufruf in `main.gd`, neues Signal), ändert sie die nicht, sondern schreibt den Wunsch mit genauem Code unter "Anschlüsse" in ihren Abschlussbericht und, falls möglich, in `docs/anschluesse/<session>.md`.

## Verträge (nur erweitern, nie umbenennen oder entfernen)
- `BattleSim`: öffentliche Signale, Felder und Methoden. Darstellung und Klang hören nur auf Signale und lesen Zustand, sie schreiben nie.
- `MapData`: `waypoints`, `slots`, `bounds`, `position_at`, `slot_at`.
- `MonsterCatalog.ALL` / `stats` / `stage_name`, `EnemyCatalog.ALL`, `WaveCatalog.groups` / `hp_factor`. Neue IDs sind erlaubt; Darstellung muss unbekannte IDs mit einem Ersatz zeigen statt abzustürzen.
- `Profile` (Spielstand: alte Stände müssen ladbar bleiben) und `Progression`.
- `UnitFactory.monster(id, stage)` / `enemy(id)` liefern `UnitFigure` (Füße im Ursprung, Blick +Z, `attack`, `hurt`, `celebrate`).
- `ValleyView.build(map)`, `highlight_slots(hovered, occupied, picking)`.
- `CameraRig.setup(bounds)`, `ground_point(screen)`. Schwenk und Zoom verarbeitet `CameraRig` selbst und darf dabei Tipps auf Bauplätze nicht verschlucken.
- `Hud.bind(sim)`, `show_slot(slot)` und seine Signale; `Hub.open(profile, message)`, `battle_requested`, `profile_changed`.
- `AudioDirector.play_hub()`, `bind(sim)`, `ui(name)`. Knopfklänge hängt die Klang-Session selbst an (`SceneTree.node_added`).

## Sprachen
Deutsch ist die Ausgangssprache und zugleich der Schlüssel (`msgid`); Englisch steht in `assets/sprache/en.po`.
- Jeder neue sichtbare Text braucht dort seinen Eintrag, sonst schlägt `tests/test_sprache.gd` fehl.
- Feste Texte an Knöpfen und Beschriftungen übersetzt Godot selbst. Zusammengesetzte Texte gehen über `tr()`, in `logic/` und `data/` über `Sprache.t()` / `Sprache.n()` (Mehrzahl), und werden bei `NOTIFICATION_TRANSLATION_CHANGED` neu gesetzt.

## Fertig heißt
1. `tools/test.ps1` grün, neue Regeln mit eigenen Tests.
2. Sichtbares selbst angesehen (`tools/shot.ps1` oder eigene Bildläufe) und so lange verbessert, bis es zur Kunstbibel passt.
3. Keine Fehler und Warnungen in der Godot-Ausgabe.
4. Auf dem eigenen Zweig committet. Kein Push, kein PR, kein Merge.
5. Abschlussbericht: was gebaut ist, was geprüft wurde (Zahlen), Anschlüsse, offene Punkte. GitHub-Issues legt die Integration an.
