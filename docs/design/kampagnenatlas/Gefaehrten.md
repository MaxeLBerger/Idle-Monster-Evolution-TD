# Quelltals Gefährten

In der Sammlung findest du vier Monsterlinien je Element. Jedes Monster bringt ab Stufe 1 einen eigenen Grundangriff mit. Auf Stufe 2 kommt eine aktive Fähigkeit hinzu. Auf Stufe 3 ersetzt die stärkere Fähigkeit die vorherige.

![Je drei Formen der sechs neuen Monsterlinien, von Klettling bis Zeitweberin](gefaehrten.png)

## Sechs neue Linien

| Element | Entwicklung | Stufe 2 | Stufe 3 |
| --- | --- | --- | --- |
| Wald | Klettling → Fächerküken → Dornpfau | Federkranz bremst eine Gruppe. | Pfauenrad hält sie fest und markiert sie für das Team. |
| Feuer | Rußling → Ofensalamander → Vulkanmolch | Ofenstich entzündet ein Ziel. | Kraterherz lässt Lava unter einer Gruppe ausbrechen. |
| Wasser | Wogling → Wolkenwal → Gezeitenwal | Brandung drückt eine Gruppe zurück und bremst sie. | Tiefensog erfasst alle Gegner in Reichweite und markiert sie. |
| Stein | Schürfling → Tunnelgräber → Erzdachs | Bruchkante durchbricht die Verteidigung einer Gruppe. | Grubenchor zertrümmert Schilde und betäubt Gegner. |
| Sturm | Segling → Windrochen → Sturmsegler | Scherwind trifft eine ganze Reihe und schiebt sie zurück. | Orkanflug erfasst eine breitere Schneise und betäubt die Getroffenen. |
| Licht | Taktling → Glockenfee → Zeitweberin | Glockenruf beschleunigt Angriffe und verkürzt die Wartezeit anderer Fähigkeiten. | Stundenkreis hebt zusätzlich Benommenheit auf. |

## Zusammenspiel

**An der letzten Kurve** steht der Gezeitenwal hinter dem Dornpfau. Jeder vierte Treffer schiebt ein Ziel wieder in den Gefahrenbereich. Durch die Bremse von Tiefensog trifft der Pfau 60 % härter. Mit Pfauenrad hält er die Gruppe für den nächsten Flächenschuss fest.

**Auf einer Geraden** blickt der Sturmsegler den Gegnern entgegen. Seine Schüsse treffen alles entlang der Windschneise bis zur Reichweitengrenze. Lass den Erzdachs zuerst die Deckung aufbrechen. Sein Grundangriff verursacht am Schild dreifachen Schaden. Der Anteil, der nach dem Bruch auf die Lebenspunkte trifft, wird normal berechnet.

**Am Engpass** schießt der Vulkanmolch jeden dritten Schuss in die ganze Gruppe. Zünde Kraterherz unmittelbar danach, um den nächsten Flächentreffer vorzubereiten. Die Zeitweberin daneben verkürzt bei jedem dritten Schuss die längste verbleibende Wartezeit eines anderen Verbündeten in Reichweite um eine Sekunde.

## Freischalten und ausprobieren

Alle sechs Linien können aus der Quelle kommen. Mit dem Wunschruf erhöhst du das Gewicht deines Favoriten innerhalb seiner Seltenheit. Die Gesamtchance je Seltenheitsstufe bleibt gleich. Mehr Linien teilen sich jetzt die Chance ihrer Stufe.

Im Windows-Debug-Build öffnet `Quelltal.exe -- --schau` die Sammlung mit einem eigenen Vorführspielstand. Die sechs neuen Endformen findest du weiter unten in der Liste. Zum Ausprobieren im vollen Team erst ein Mitglied herausnehmen, dann den gewünschten Gefährten hinzufügen. Beim nächsten Start mit diesem Schalter wird der Vorführstand neu angelegt.

Für den Leistungstest mit den neuen Endformen gibt es `tools/bench.ps1 -Kampagne -Helden`. Der erste Kampf nutzt Dornpfau, Vulkanmolch, Gezeitenwal, Sturmsegler und Zeitweberin. Beim Ansturm übernimmt der Erzdachs den Platz des Gezeitenwals. `-Mobil` wählt den Mobile-Renderer und die mittlere Grafikstufe auf dem Testrechner.

## Prüfung am 17. Dezember 2026

Der Testlauf mit den Exportpaketen umfasste 300 Einzeltests, 30 Prüfungen der Umgebungsanimationen, 25 Spielabläufe und je 46 weitere Prüfungen für Windows und Android. Alle 447 bestanden. Der Einstiegstest kam in den ersten drei Kämpfen bis Welle 11, 15 und 18. Bei gleich teuren Leveln bevorzugt der simulierte Spieler das Monster, das sich anschließend sofort verwandeln kann.

Bei 1600 × 900 auf der RTX 4070 Ti SUPER blieben beide Teams in allen drei Szenen innerhalb der bestehenden Grenzwerte. Beim Ansturm an der Urquelle standen zeitweise 85 Gegner auf dem Feld.

| Renderer | Bildzeit p95 | Simulation p95 | Maximale Zeichenaufrufe |
| --- | ---: | ---: | ---: |
| Forward+ | 14,70 ms | 2,17 ms | 1271 |
| Mobile | 12,75 ms | 1,74 ms | 1108 |

Beide Messungen liefen bei hoher Hintergrundlast auf demselben PC. Die Bildzeiten sind Momentaufnahmen. Für eine Aussage über die Leistung auf Android fehlt die Messung auf einem Gerät.
