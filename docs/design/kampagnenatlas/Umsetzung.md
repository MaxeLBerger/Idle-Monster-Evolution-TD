# Quelltal in Godot

Über **Kampagne** öffnet sich die Reisekarte. Ein Klick auf ein Medaillon zeigt Wege, Bauplätze, Gegner und Belohnungen. **Spielfeld** öffnet die 3D-Aufnahme, auch bei gesperrten Orten. **Reisekarte** führt zurück. Über die Porträts gelangt man in die Chronik. Erst **In den Kampf** startet den Einsatz.

[Gefährten und Teamtaktiken](Gefaehrten.md) zeigt die sechs neuen Monsterlinien mit ihren Entwicklungsstufen und erklärt, wie ihre Angriffe zusammenspielen.

## Alle fünfzehn Spielorte

Die Bilder stammen aus dem Godot-Lauf bei 1600 × 900. Im Spiel wird jeweils die gewählte Aufnahme geladen. Bei einem erneuten Besuch kann die Landschaft von der Vorschau abweichen. So leuchten nach einem Sieg die Fenster der Wassermühle und die Lava am Glutkessel kühlt ab.

| Einstieg | Vertiefung | Aktboss |
| --- | --- | --- |
| **1-1 Quellwiese**<br>[![Quellwiese](../../../assets/ui/kampagne/felder/quellwiese.webp)](../../../assets/ui/kampagne/felder/quellwiese.webp) | **1-2 Mühlenbach**<br>[![Mühlenbach](../../../assets/ui/kampagne/felder/muehlenbach.webp)](../../../assets/ui/kampagne/felder/muehlenbach.webp) | **1-3 Sonnenhang**<br>[![Sonnenhang](../../../assets/ui/kampagne/felder/sonnenhang.webp)](../../../assets/ui/kampagne/felder/sonnenhang.webp) |
| **2-1 Wasserfallklamm**<br>[![Wasserfallklamm](../../../assets/ui/kampagne/felder/wasserfallklamm.webp)](../../../assets/ui/kampagne/felder/wasserfallklamm.webp) | **2-2 Basaltbrücke**<br>[![Basaltbrücke](../../../assets/ui/kampagne/felder/basaltbruecke.webp)](../../../assets/ui/kampagne/felder/basaltbruecke.webp) | **2-3 Geysirbecken**<br>[![Geysirbecken](../../../assets/ui/kampagne/felder/geysirbecken.webp)](../../../assets/ui/kampagne/felder/geysirbecken.webp) |
| **3-1 Mondhain**<br>[![Mondhain](../../../assets/ui/kampagne/felder/mondhain.webp)](../../../assets/ui/kampagne/felder/mondhain.webp) | **3-2 Glühpilz-Grotte**<br>[![Glühpilz-Grotte](../../../assets/ui/kampagne/felder/gluehpilzgrotte.webp)](../../../assets/ui/kampagne/felder/gluehpilzgrotte.webp) | **3-3 Spiegelteich**<br>[![Spiegelteich](../../../assets/ui/kampagne/felder/spiegelteich.webp)](../../../assets/ui/kampagne/felder/spiegelteich.webp) |
| **4-1 Bernsteinhain**<br>[![Bernsteinhain](../../../assets/ui/kampagne/felder/bernsteinhain.webp)](../../../assets/ui/kampagne/felder/bernsteinhain.webp) | **4-2 Windgrat**<br>[![Windgrat](../../../assets/ui/kampagne/felder/windgrat.webp)](../../../assets/ui/kampagne/felder/windgrat.webp) | **4-3 Glutkessel**<br>[![Glutkessel](../../../assets/ui/kampagne/felder/glutkessel.webp)](../../../assets/ui/kampagne/felder/glutkessel.webp) |
| **5-1 Wolkensteg**<br>[![Wolkensteg](../../../assets/ui/kampagne/felder/wolkensteg.webp)](../../../assets/ui/kampagne/felder/wolkensteg.webp) | **5-2 Sternenwarte**<br>[![Sternenwarte](../../../assets/ui/kampagne/felder/sternenwarte.webp)](../../../assets/ui/kampagne/felder/sternenwarte.webp) | **5-3 Thron der Urquelle**<br>[![Thron der Urquelle](../../../assets/ui/kampagne/felder/urquelle.webp)](../../../assets/ui/kampagne/felder/urquelle.webp) |

## Bewegung und Landschaft

| Akt | Bewegung in den drei Spielorten |
| --- | --- |
| 1 | Bienen kreisen um den Obstgarten. Enten folgen ihrer Mutter an der Wassermühle. Über den Sonnenblumen drehen sich die Flügel der Windmühle. |
| 2 | Vögel ziehen durch die Wasserfallklamm. Wasser fällt zwischen den Kristallsäulen der Basaltbrücke in die Tiefe. Die Randbecken der Geysire sprudeln zeitversetzt. |
| 3 | Laternen schweben im Mondhain. In der Grotte tropft Wasser zwischen die Leuchtpilze. Koi ziehen zwischen den Seerosen ihre Bahnen. |
| 4 | Herbstlaub wirbelt durch den Bernsteinhain. Eine Gondel fährt über die Schlucht am Windgrat. Zahnräder und Lavaguss beleben die Gießerei am Glutkessel. |
| 5 | Ein Luftschiff gleitet unter dem Wolkensteg. Planeten und Messringe drehen sich an der Sternenwarte. Am Thron der Urquelle kreisen Lichtstrahlen über den hängenden Gärten. |

Die Bewegungen sind Teil der Kulisse. Die Positionen für Gegner, Bauplätze und Gefahren kommen weiterhin aus den Kartendaten. **Ruhige Bewegung** stoppt die beweglichen Modelle und dämpft Effekte wie Wind und Wellen. Die sparsame Grafikstufe reduziert unter anderem Wolken, Blattwerk und Lavablasen.

## Wächter und ihr Gefolge

Jeder dritte Ort endet mit einem Kapitelwächter. Die normalen Gegner im Kapitel tragen das Motiv ihrer Umgebung, etwa Glutadern im Kohlenpanzer und schwebende Gestirne am Finsterniskern. Der klassische Nebelfürst behält seinen eigenen Auftritt und schützt sich mit einem Nebelwall.

Der erste Zauber beginnt frühestens nach 3,2 Sekunden. Die Warnung dauert 1,8 Sekunden Spielzeit. Eine Betäubung bricht den Zauber ab, eine normale Bewegungsblockade hält ihn nur an. Der Zielkreis bleibt beim Aufladen an derselben Stelle.

| Ort | Wächter | Zauber | Wirkung |
| --- | --- | --- | --- |
| Sonnenhang | Nebelhirsch | Sonnenlauf | Der Hirsch senkt das Geweih und sprintet 1,65 Sekunden lang. |
| Geysirbecken | Gischtkoloss | Quellflut | Wasser spült Frost, Verlangsamung und Rückstoß fort. Entblößte Gegner bleiben verwundbar. |
| Spiegelteich | Schleierkönigin | Mondseide | Ungeschützte Diener erhalten einen Schild über 16 % ihrer maximalen Leben. Markieren verhindert ihn. |
| Glutkessel | Aschefürst | Schmiedeschlag | Ein fallender Feuer- oder Eiskern macht Monster im Kreis für 1,3 Sekunden benommen. |
| Thron der Urquelle | Uralter Nebelfürst | Sternensog | Die erste Begleitfigur jedes aktiven Wegs wird 2,25 Sekunden lang um 38 % schneller. |

Die Werte und Signale liegen in `GuardianArts`. Die Vorwarnung und die Effekte in `FxGuardians` verwenden dieselbe Uhr. `tests/test_waechterkunst.gd` prüft die Zauber und ihre Unterbrechung.

## Kampfbalance

Die Probe spielt die Simulation in festen Schritten von 1/60 s mit automatisierten Platzierungen. Sie verwendet weder Forschung noch Relikte oder Wochenboni. Für den ersten Ort spielen Moosling, Glutfunk und Tröpfling auf Stufe 1, Level 1. Für den Rest gelten je Akt die Paare Stufe und Level 1/8, 2/14, 3/24, 3/32 und 3/45. Die zweite Strategie nimmt andere Bauplätze und bevorzugt den günstigsten Ausbau.

Die Tabelle zeigt die Restleben von 20. Zeit und übriger Tau beziehen sich auf die erste Strategie. Die Zeit ist reine Simulationszeit ohne Pausen im Menü. Für die spätere Mondlichtprüfung werden mindestens Stufe 2 und Level 14 verwendet. In Akt V ergänzen Frostling und Glimmer aus vorangegangenen Akten das Team.

| Karte | Wellen | Gezielt | Alternativ | Mondlicht bei Rückkehr | Sekunden | Tau |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1-1 Quellwiese | 10 | 10 | 9 | 20 | 258 | 281 |
| 1-2 Mühlenbach | 9 | 8 | 11 | 20 | 233 | 106 |
| 1-3 Sonnenhang | 10 | 17 | 10 | 20 | 484 | 235 |
| 2-1 Wasserfallklamm | 10 | 20 | 20 | 20 | 415 | 302 |
| 2-2 Basaltbrücke | 10 | 20 | 20 | 16 | 213 | 129 |
| 2-3 Geysirbecken | 12 | 20 | 20 | 20 | 386 | 378 |
| 3-1 Mondhain | 10 | 20 | 20 | 20 | 104 | 1146 |
| 3-2 Glühpilz-Grotte | 11 | 20 | 20 | 20 | 179 | 1372 |
| 3-3 Spiegelteich | 12 | 20 | 20 | 20 | 385 | 2581 |
| 4-1 Bernsteinhain | 11 | 20 | 20 | 20 | 302 | 653 |
| 4-2 Windgrat | 12 | 20 | 20 | 20 | 164 | 1748 |
| 4-3 Glutkessel | 12 | 20 | 20 | 20 | 184 | 1680 |
| 5-1 Wolkensteg | 12 | 20 | 20 | 20 | 191 | 1221 |
| 5-2 Sternenwarte | 13 | 20 | 20 | 20 | 185 | 2017 |
| 5-3 Thron der Urquelle | 15 | 20 | 17 | 20 | 340 | 3246 |

Die Probe enthält zwei weitere Vergleichsläufe je Karte. Sie zeigen, wie weit ein unverändertes Startteam kommt und ob die erste Aufstellung auch sofort die Mondlichtregel schafft. Auf Quellwiese und Mühlenbach scheitert die frühe Mondlichtprobe nach Welle 7, am Thron nach Welle 11. Die beiden regulären Aufstellungen und die spätere Mondlichtprobe bestehen alle Karten. Viele der späteren Siege kosten keine Leben. Ein Spieltest mit neuen Spielern bleibt für das Feintuning sinnvoll.

## Technik und Prüfung

- [Kartendaten](../../../scripts/data/map_data.gd) liefern die Wege für Spiel, Vorschau und Gelände. 401 Stichproben je Arm vergleichen Bewegung und Weglinie. Gemeinsame Abschnitte zählen bei der Beurteilung einer Position anteilig nach der Zahl der Wege.
- [Landschaft](../../../scripts/view/world/campaign_landscape.gd) und [Untergrund](../../../assets/world/shaders/basin.gdshader) bauen die Schauplätze. Die Wege bleiben für die Eingabe auf Höhe null. Inseln, Pfeiler, Felskanten und tiefe Flächen schaffen die Höhenunterschiede.
- [Wellen](../../../scripts/data/campaign_catalog.gd) trennen die fünf Gegnergruppen. Jede dritte Karte beendet einen Akt mit einem mehrphasigen Boss. Nach dem Kartenziel übernimmt der klassische Endloszyklus. Die ID des Ortes und der bisherige Fortschritt bleiben erhalten.
- [Regressionstests](../../../tests/test_kampagnenatlas.gd) prüfen unter anderem die Vorschauen beider Modi, Verstärkungen, Schildverbindungen, Mondwechsel, das Ende nach den Gischtkernen, vorgezogene Wellen, das Spieltempo, die drei Tore, die Schnellreise und die 45 Sterne.

## Erneut prüfen

Im Godot-Projektverzeichnis unter Windows ausführen. Die Werkzeuge teilen sich die Godot-Sperre. Der Bilderlauf schreibt neben den PNG-Aufnahmen je eine WebP-Datei ohne HUD pro Schauplatz. Die Dateien in `assets/ui/kampagne/felder` werden erst nach dem Bildvergleich ersetzt.

```powershell
.\tools\test.ps1 -Export
.\tools\balance\run.ps1 -Nur kampagne
.\tools\shot.ps1 -Out "$env:TEMP\Quelltal-Bilder" -Size 1600x900
.\tools\bench.ps1 -Kampagne
.\tools\bench.ps1 -Kampagne -Mobil
.\tools\export.ps1 -Platform all
```

Mit `-Felder` beschränkt sich `tools/shot.ps1` auf die 15 Spielfelder ohne Bedienoberfläche. Die PNG-Dateien dienen der Sichtprüfung. Die gleichnamigen WebP-Dateien sind für `assets/ui/kampagne/felder` bestimmt.

Der Kampagnenbenchmark misst das Lager, den Spiegelteich und einen künstlichen Ansturm mit 80 Gegnern aus mehreren Akten am Thron. Die Option `-Mobil` wählt auf dem PC den mobilen Renderer und mittlere Grafikqualität. Die Bildrate auf einem Android-Gerät muss separat gemessen werden.


## Prüflauf nach dem Ausbau der Landschaften am 15. Dezember 2026

Godot 4.7.2, Windows, NVIDIA GeForce RTX 4070 Ti SUPER. Die Testsuite meldete 428 bestandene Prüfungen ohne Fehler oder Warnungen. Davon waren 281 Einzeltests, 30 Bewegungsprüfungen, 25 Prüfungen im Projekt und je 21 Paketprüfungen und 25 Spielprüfungen in den Windows- und Android-Paketen. Der Pakettest verwendet beide Ressourcenpakete auf dem Windows-Rechner.

`tests/ambient_motion.gd` vergleicht auf jeder Karte die Transformationen der direkt im Tal platzierten Modelle über 65 Bilder. Im normalen Modus muss sich mindestens ein Modell bewegen. In der ruhigen, sparsamen Ansicht nach dem Sieg müssen alle diese Modelle stillstehen. Die Prüfung erfasst keine Veränderungen einzelner Bildpunkte durch Shader.

Die Bildkontrolle der Landschaften umfasste 1280 × 720 und 1600 × 900. Für alle Orte liegen Ansichten mit und ohne Kampfanzeige vor. Die fünf Schlusswellen wurden separat aufgenommen. Die englische Stichprobe am Thron führte zu einer angepassten Schriftgröße für lange Ortsnamen.

| Belastung am Thron bei 1600 × 900 | Gegner in der Spitze | Bildzeit für 95 % der Bilder | Simulationszeit für 95 % der Schritte | Zeichenaufrufe in der Spitze |
| --- | ---: | ---: | ---: | ---: |
| Forward+ | 81 | 7,23 ms | 1,00 ms | 1285 |
| Mobile auf demselben PC | 81 | 6,64 ms | 0,98 ms | 1057 |

Die Tabelle enthält den ersten vollständigen Lauf je Renderer. Der erste Versuch mit dem mobilen Renderer endete nach der Lagermessung mit einem Prozessabsturz. Die Ursache ist offen. Zwei weitere Durchläufe mit dem mobilen Renderer hielten wie Forward+ alle drei PC-Grenzwerte je Szene ein. Eine zusätzliche Bildkontrolle mit dem mobilen Renderer bei 1280 × 720 und reduzierten Details erfasste alle 15 Karten. Wegen erhöhter Hintergrundlast sind die Zeiten nur Richtwerte. Die Modellprüfung am Rechner deckt weder die Wärmeentwicklung noch die Bedienung auf einem echten Telefon ab.

Der Debug-Export erzeugte `export/Quelltal.exe` und `export/Quelltal.apk`. Im fertigen Windows-Programm bestanden zusätzlich alle 25 Spielprüfungen. Das Android-Werkzeug `apksigner` bestätigte die Signatur der APK nach Schema v2 und v3. Ein physisches Android-Gerät war nicht angeschlossen.

## Prüflauf zu den Nebelwesen am 16. Dezember 2026

Alle 437 Prüfungen in `tools/test.ps1 -Export` bestanden ohne Fehler und Warnungen. Dazu gehören die 290 Einzeltests mit neun neuen Tests für Figuren und Zauber sowie die 30 Bewegungsprüfungen, die 25 Spielprüfungen und je 46 Prüfungen der beiden Ressourcenpakete. Von 75 simulierten Kampagnenpartien bestanden alle 45 vorgesehenen Aufstellungen für gezieltes Spiel, alternative Plätze und die Rückkehr bei Mondlicht.

| Belastung am Thron bei 1600 × 900 | Gegner in der Spitze | Bildzeit für 95 % der Bilder | Simulationszeit für 95 % der Schritte | Zeichenaufrufe in der Spitze |
| --- | ---: | ---: | ---: | ---: |
| Forward+ | 81 | 15,33 ms | 1,89 ms | 1289 |
| Mobile auf demselben PC | 81 | 11,50 ms | 1,50 ms | 1122 |

Beide Renderer bestanden die Grenzwerte im Lager, am Spiegelteich und am Thron. Die hohe Hintergrundlast beim Start der Messungen schränkt die Aussagekraft der Zeitwerte ein. Beim Ansturm mit Forward+ dauerten zwei Einzelbilder länger als 50 ms. Die Messung mit Mobile lief auf derselben RTX 4070 Ti SUPER.

Die fünf Schlusswellen wurden mit der normalen Kampfkamera bei 1280 × 720 aufgenommen. Beim Sonnenhang und am Thron lief die Simulation mit vierfachem Tempo, an den übrigen Orten mit einfachem Tempo. Bei allen fünf Wächtern erschien der passende Hinweis während der Aufladung.

Die Windows-Anwendung bestand nach dem Debug-Export 25 weitere Spielprüfungen. Die APK wurde mit den Signaturschemata v2 und v3 verifiziert. Es war kein Android-Gerät angeschlossen.
