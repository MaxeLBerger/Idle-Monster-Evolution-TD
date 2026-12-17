# Kunstbibel: das Quelltal

## Stimmung
Ein verwunschenes Bergtal am frühen Abend: warm, friedlich, lebendig. In der Mitte des Weges liegt am Ende die Quelle, die alles nährt. Der Nebel, der sie verschlucken will, ist kühl und blass, nie gruselig. Man soll das Bild als Hintergrund haben wollen.

## Farben
| Rolle | Farbe |
|---|---|
| Wiese hell / dunkel | `#8fbf5a` / `#5f9a4c` |
| Fels | `#a79f96`, Schattenseite `#7d7688` |
| Weg | `#d9c193`, Kante `#b89a6e` |
| Wasser / Quelle | `#4fb8c9`, Leuchten `#9ff0e4` |
| Holz / Dach | `#9a6b45` / `#d96a45` |
| Sonnenlicht / Schatten | `#ffe3b0` / kühles Blauviolett, nie grau oder schwarz |
| Nebel und Gegner | entsättigte Blau- und Violetttöne (`EnemyCatalog`) |
| Oberfläche | dunkles Holzbraun `#2b1d14`, Messingrand `#d8a94a`, Pergamentschrift `#fff3d6` |

Monsterfarben stehen in `MonsterCatalog` und sind das Sattteste im Bild.

## Form
- Low-Poly mit weichen, gerundeten Silhouetten, flache Farbflächen, sichtbare Facetten bei Fels und Laub.
- Monster: großer Kopf, große glänzende Augen, kurze Beine. Jede Linie ist aus der Kamera an der Silhouette erkennbar.
- Stufe 1 ist ein Knirps (rund 0,8 m), Stufe 2 ein Halbstarker (1,2 m, neue Merkmale), Stufe 3 majestätisch (1,7 m, Krone/Geweih/Flügel, eigenes Leuchten). Verwandlung ist Wachstum derselben Figur, kein Austausch.
- Gegner: halb durchscheinende Nebelgestalten mit leuchtenden Augen, klar von Monstern unterscheidbar.
- Spielfeld (`MapData.bounds`) bleibt ruhig und lesbar. Reichtum (Bäume, Felsen, Bach, Wasserfall, Ruinen, Berge am Horizont, Glühwürmchen) liegt ringsum und verdeckt nie Weg, Bauplätze oder Figuren.

## Bewegung
Nichts steht still: Atmen und Blinzeln, Wind in Gras und Laub, fließendes Wasser, ziehender Nebel. Angriffe mit Ausholen, Vorschnellen, Nachschwingen (Squash and Stretch). Treffer und Tod geben sofort Rückmeldung (Aufblitzen, Verpuffen, Tau fliegt zur Anzeige). Übergänge zwischen Lager und Kampf sind geblendet, nie ein harter Schnitt. Eine Einstellung "ruhige Bewegung" dämpft Wackeln und Blitzen.

## Oberfläche
Große Ziele für Finger (mindestens 64 px bei 1600x900), Symbole neben Zahlen, Schrift mit Kontur oder auf Tafeln, nichts Graues aus dem Godot-Standardthema. Höchstens fünf Hauptknöpfe im Lager.

## Klang
Holz, Zupfinstrumente, Flöte, Glocken, Wasser. Lager: ruhig und warm. Kampf: treibender, wird mit der Welle dichter, Boss mit eigenem Motiv. Jede Monsterlinie hat einen erkennbaren Angriffsklang.
