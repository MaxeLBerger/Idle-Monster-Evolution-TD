# Gesamtbefund Quelltal, 23.12.2026

Stand: `f89e125` (`origin/main`, Godot 4.7). Es wurde nichts am Spiel geändert.

**Versprechen des Spiels:** Du sammelst niedliche Monster, ziehst sie groß und verteidigst mit ihnen
ein lebendiges Tal, Karte für Karte und auch mit wenig Zeit.

**Urteil:** Optik, Einstieg und Technik sind weit. Zum Spaß fehlen vor allem drei Dinge: ein sauberer
erster Sieg, eine Kampagne mit Gegenwehr und mehr echte Entscheidungen im Kampf. Mehr Inhalt fehlt nicht.
"100 % zufrieden" kann dieser Bericht nicht bescheinigen: Bisher hat kein Mensch außerhalb der
Entwicklung gespielt.

## So wurde geprüft

- Neuer Spielstand, per Skript mit simulierten Mausklicks bei 1600x900: Titel, drei Kämpfe, Aufwerten,
  Beschwören. Bilder von jedem Schritt angesehen.
- Alle 15 Karten, Bosse und Fenster über `tools/shot.ps1`.
- `tools/test.ps1`: 359 bestanden, 0 fehlgeschlagen.
- `tools/balance/run.ps1` (Stunde und Kampagne), dazu eigene Laufbahnen durch die ganze Kampagne mit den
  echten Regeln für Gold, Rang, Beschwören und Verwandeln.

Die Laufbahnen spielt ein Rechner. Er gibt Belohnungen sofort aus und zögert nie, ein Mensch braucht
länger. Die Zeiten sind mit Kampftempo 2x plus 45 Sekunden Menü je Kampf gerechnet.

## Bewertung

| Achse | Note | Begründung | Was für +1 fehlt |
| --- | --- | --- | --- |
| Einstieg | 3 | Vier Klicks bis in den Kampf, aber direkt nach dem ersten Sieg treffen drei Fehler zusammen (siehe unten). | Die drei Fehler beheben |
| Steuerung und Game Feel | 4 | Aufstellen und Stärken gingen im Klick-Durchlauf immer. Verzögerung nicht gemessen. | Vibration auf Android, Touch-Ziele aus #138 |
| Feedback | 4 | Fast jedes Kampfsignal hat Klang und Effekt. | Klang für "Zauber unterbrochen" und "Geröll weggeräumt" |
| Animation | 4 | Figuren mit eigener Haltung, Beschwörung mit Ritual. Nur an Standbildern beurteilt. | Am laufenden Bild prüfen |
| Assets und Kunstrichtung | 4 | 15 klar verschiedene Karten, lesbare Monster. | Gemalte Kampagnenkarte und Gegnerbilder passen nicht zum Low-Poly-Tal |
| UI und Klicks | 3 | Ergebnisfenster ragt aus dem Bild, die Führung verdeckt Text. | Fenster begrenzen, Führung nie über Inhalt legen |
| Umfang | 3 | 24 Linien, 15 Karten, 30 Nebelwesen. Der Rechner ist nach 40 bis 42 Minuten durch. | Schwierigere Kampagne, die den Inhalt ausspielt |
| Tiefe und Progression | 3 | 15 Siege in 15 Kämpfen, kein Monster erreicht Stufe 3. | Gegenwehr ab Akt II, Gründe für andere Teams |
| Audio | offen | Musik und Effekte sind angebunden, aber nicht angehört (#124). | Abhören |
| Performance und Stabilität | offen | Tests grün, kein Absturz des Spiels. Bildrate nicht gemessen. | `tools/bench.ps1` und echtes Handy (#123) |
| Zugänglichkeit | 4 | Tastatur, ruhige Bewegung, Deutsch und Englisch. | Vorzeichen nicht nur über Farbe (#137) |

## Was schon stimmt

- Eigene, warme Optik mit Wiedererkennungswert.
- Sehr schneller Start ohne Textwand.
- Offene Beschwörungschancen mit Garantie, kein Verkaufsdruck.
- Bosse mit eigenen Fähigkeiten und Ansagen.
- Solide Technik: geprüfte Regeln, robustes Speichern, viele automatische Tests.

## Top 10 nach Wirkung pro Aufwand

| # | Befund | Was es den Spieler kostet | Stellen | Aufwand | Wirkung |
| --- | --- | --- | --- | --- | --- |
| 1 | Nach dem ersten Sieg ragt das Ergebnisfenster aus dem Bild. "Ins Lager" ist nur zu 23 % sichtbar. | Der schönste Moment sieht kaputt aus, der Ausgang ist kaum zu treffen. | `scripts/ui/screens/tal_result_screen.gd:19` | S | groß |
| 2 | Nach dem Sieg nennt das Lager "Mühlenbach", die Kampagne wählt aber wieder die Quellwiese. | Man spielt aus Versehen dieselbe Karte noch einmal. | `scripts/ui/screens/tal_map_screen.gd:161` | S | groß |
| 3 | "Kehre ins Lager zurück" erscheint nach Welle 1 von 10. Die Blase verdeckt auch Knöpfe und die Garantie-Anzeige. | Wer gehorcht, bricht den ersten Kampf ab. | `scripts/logic/meta/tutorial_guide.gd:18`, `scripts/ui/widgets/tal_guide.gd` | S | groß |
| 4 | Kampagne ohne Gegenwehr: ab Akt II fast immer 20 von 20 Leben. | Kein Grund, Monster zu verbessern oder anders zu spielen. | `scripts/data/`, `scripts/logic/meta/progression.gd` | M | groß |
| 5 | Das Balance-Werkzeug merkt das nicht. Es prüft Akt III mit Stufe 3 bei Level 24, möglich ist sie ab Level 30. | Neue Werte lassen sich nicht verlässlich beurteilen. | `tools/balance/kampagne.gd:10`, `tools/balance/laufbahn.gd` | S | mittel |
| 6 | Wenig Entscheidungen: 3 bis 5 Monster auf 10 bis 12 Plätzen, 11 bis 25 Aktionen je Kampf, Tau bleibt übrig. | Kämpfe laufen von selbst. | `scripts/logic/battle/battle_sim.gd:192` | L | groß |
| 7 | Der erste Sieg springt von Rang 1 auf 4 und schaltet fünf Funktionen und drei Karten zugleich frei, als Fließtext. | Acht Belohnungen fühlen sich an wie eine. | `scripts/logic/meta/account_level.gd`, `campaign_progress.gd:47` | M | groß |
| 8 | Zauber unterbrochen und Geröll weggeräumt sind stumm. | Zwei der besten Aktionen fühlen sich folgenlos an. | `scripts/audio/audio_director.gd:359` | S | mittel |
| 9 | Bosse haben nur den kleinen Balken über der Figur. | Im Getümmel fehlt die Spannung "gleich geschafft". | `scripts/ui/hud.gd`, `scripts/view/units/unit_figure.gd:392` | M | mittel |
| 10 | Gemalte Kampagnenkarte, dunkelblaue Gegnerbilder und sehr volle rechte Spalte. | Wirkt wie ein zweites Spiel und erschlägt neue Spieler. | `scripts/ui/screens/tal_map_screen.gd` | M | mittel |

### Zahlen zu Punkt 4 und 6

| Spielweise | Kämpfe bis zum Ende | Zeit | Sterne | Stufe 3 |
| --- | --- | --- | --- | --- |
| vernünftig | 15, alle gewonnen | 40 min | 43 von 45 | nie |
| gelegentlich | 15, alle gewonnen | 42 min | 39 von 45 | nie |
| absichtlich schlecht: schlechte Plätze, im Kampf nie stärken | nach 40 Kämpfen bei Windgrat (4-2) hängen geblieben | 103 min | 17 von 45 | nie |

Am Ende lagen bis zu 2466 Essenz ungenutzt herum. In den Kämpfen gab es 12 bis 82 % der Zeit nichts zu
entscheiden, am meisten bei Windgrat (82 %), Sternenwarte (64 %) und Glutkessel (56 %).

## Wenn ich nur drei Dinge machen dürfte

1. **Den ersten Sieg reparieren (Punkte 1 bis 3).** Kleiner Aufwand, und diese Stellen liegen auf dem Weg
   jedes neuen Spielers. Alles andere sieht nur, wer danach noch weiterspielt.
2. **Der Kampagne Gegenwehr geben (Punkte 4 und 5).** Der Inhalt ist da, wird aber nicht gebraucht.
   Zuerst das Messwerkzeug, dann die Werte.
3. **Belohnungen verteilen (Punkt 7).** Dieselben Freischaltungen, aber einzeln und als Moment. Das macht
   Lust auf den nächsten Kampf, ohne neuen Inhalt zu bauen.

Punkt 6 ist genauso wichtig, aber eine Grundsatzfrage und teurer. Er lohnt sich erst, wenn die Kampagne
fordert: Vorher ist nicht zu sehen, welche Entscheidung wirklich fehlt.

## Richtungen zur Auswahl

**Ergebnisfenster und Belohnungen**
- A, Aufdecken: Freischaltungen erscheinen nacheinander als große Karten, antippen für weiter.
- B, Kachelzeile: alles auf einen Blick als kleine Kacheln mit Symbol, Knöpfe fest am unteren Rand.

**Kampagnenkarte**
- A, Tal statt Gemälde: Hintergrund aus Aufnahmen des echten 3D-Tals, Gegnerbilder aus den 3D-Figuren.
- B, Gemälde behalten: gemalter Stil bleibt als Landkarte, nur Gegnerbilder und rechte Spalte angleichen.

**Mehr Entscheidungen im Kampf**
- A, mehr aufstellen: dasselbe Monster mehrfach oder kleine Helfer für die freien Plätze.
- B, mehr eingreifen: weniger Plätze, dafür Fähigkeiten von Hand und Wahl zwischen zwei Verstärkungen.

## Ungeprüft

- Spaß bei echten Menschen (#128). Das ist die wichtigste Lücke für die Ausgangsfrage.
- Echtes Android-Gerät, Bildrate, Akku (#123), Speicher über lange Sitzungen.
- Klang und Musik (#124).
- Ergebnisfenster in anderen Seitenverhältnissen als 16:9.
- Reaktionszeit auf Eingaben.

## Verdacht, nur aus dem Code

- Keine Vibration, keine Erinnerung bei voller Schatztruhe, keine Seite für Mitwirkende und Datenschutz,
  kein Zurücksetzen des Spielstands. Die Suche in `scripts/` fand dazu nichts.
- Der Store-Text (`docs/store/beschreibung-de.md`) nennt noch 12 Linien, 3 Karten und 10 Nebelwesen.

## Issues zu diesem Befund

| Punkt | Issue |
| --- | --- |
| 1 Ergebnisfenster | #139 |
| 2 Falsche Karte nach dem Sieg | #141 |
| 3 Führung schickt zu früh heim | #140 |
| 4 Kampagne zu leicht | #128 (ergänzt) |
| 5 Balance-Werkzeug | #143 |
| 6 Entscheidungen im Kampf | #144 |
| 7 Freischaltungen verteilen | #142 |
| 8 Stumme Aktionen | #145 |
| 9 Boss-Balken | #146 |
| 10 Kampagnenfenster | #147 |
| Mitwirkende, Datenschutz, Zurücksetzen | #148 |
| Vibration | #149 |
| Store-Text | #88 (ergänzt) |
