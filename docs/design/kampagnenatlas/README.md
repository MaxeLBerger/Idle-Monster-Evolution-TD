# Quelltal | Fünf Akte, fünfzehn eigene Schauplätze

[Interaktiven Atlas öffnen](index.html) · [Ortsbilder](orte.png) · [Gegner und Bosse](wesen.png) · [Panoramen](panoramen.png) · [Bildvorlagen](bildprompts.md)

**Stand vom 15. Dezember 2026** · [Spielbare Karten und Testprotokoll](Umsetzung.md)

Der Atlas im Browser zeigt die künstlerischen Entwürfe. Im Spiel öffnet **Spielfeld** die dazugehörige Aufnahme der 3D-Szene. Die folgende Planung bezieht sich auf die damalige Ausgangslage bei `1609cec`. Die eingezeichneten Skizzen weichen im Detail von den Spielwegen ab.

## Ausgangslage vor dem Umbau

- [MapData](../../../scripts/data/map_data.gd) und [CampaignCatalog](../../../scripts/data/campaign_catalog.gd) enthalten 5 Akte, 15 Orte, 169 reguläre Wellen, mehrere Tore, Sonderplätze, Mondlichtprüfungen und 5 eigene Aktbosse. Die Kampagne braucht keine neue Fortschrittsstruktur.
- Auf den Godot-Aufnahmen von Quellwiese, Bernsteinhain und Thron der Urquelle bei 1280 × 720 kehren dieselbe Wiesenfläche, der Wasserfall rechts, der Bach und der helle Kiesweg wieder. [ValleyLayout](../../../scripts/view/world/valley_layout.gd) plant überall Wasser. [ValleyView](../../../scripts/view/world/valley_view.gd) baut durchgehend Boden, Gewässer, Landmarken und Bewuchs. Erst danach ergänzt [ValleyCampaignDecor](../../../scripts/view/world/valley_campaign_decor.gd) die lokalen Motive. Genau hier muss die Trennung der Landschaften beginnen.
- Ausgezählt wurden die direkten Gruppen der regulären Wellen, ohne Beschwörungen, Teilungen und Endlosrunden. Dunstblase, Borkenkriecher, Irrlicht und Dunstklotz stehen auf **15 von 15 Karten**. Der normale Nebelfürst beendet 1-1, 2-1, 3-1 und 5-2. Auf 5-3 kehren in Welle 10 und 14 drei frühere Aktbosse zurück. Das nimmt dem Finale Eigenständigkeit.
- [TalMapScreen](../../../scripts/ui/screens/tal_map_screen.gd) zeigt auf drei großen Tafeln je einen Wegplan und rechts denselben Plan erneut. In der 15er-Leiste werden lange Aktnamen abgeschnitten. Bei einer geöffneten Bosskarte dominieren kurze Chips mit demselben Nebelsymbol. Die bereits vorhandenen Figuren und die Landschaft erzählen hier mehr als die Nummern.

## Die Reise

Ein Tropfen unter dem Apfelbaum ist das erste Bild. Auf dem letzten Schauplatz fließt ein ganzer Strom aufwärts durch den zerbrochenen Ring. Nach dem Sieg fällt ein Tropfen zurück auf die Quellwiese und der Baum blüht. Die Quelle bleibt als Ziel überall türkis. Ihre Fassung, der Weg dorthin und die Welt darum wechseln.

**Entwurfsregel** · Jedes Feld muss ohne Beschriftung, ohne Gegner und in Graustufen allein an der Geländeform erkennbar sein. Man erkennt die Basaltbrücke am Loch unter dem Weg, den Spiegelteich an der ausgedehnten Wasserfläche und den Glutkessel am offenen Ofenring. Eine andere Beleuchtung allein reicht bei der Abnahme nicht aus.

**Umfang** · Karten-IDs, Reihenfolge, Wellenzahlen, Sterne, Truhen, erster Monstergewinn, Relikte, Mondlicht und alte Spielstände bleiben erhalten. Die folgenden Begegnungen sind Vorschläge. Jede Karte hat einen eigenen Schlussmoment. Nur die jeweils dritte erhält den großen mehrphasigen Boss und die garantierte Monsterbelohnung.

## Akt I | Das Erwachende Tal

Der Spieler lernt, wo ein Monster zweimal angreifen kann, wann sich Flächenschaden lohnt und für welchen Gegner er eine Fähigkeit zurückhält. Holz, Wiesenblumen, warmes Abendlicht. Vom Plätschern unter den Wurzeln geht es über das Mühlrad zum hellen Ton des Sonnenrads.

| Karte | Spielbarer Ort und Entscheidung | Aufbau und Abschluss |
|---|---|---|
| [1-1 Quellwiese](index.html#1) · 10 Wellen | Offener Obstgarten mit zwei runden Bögen. Ein knorriger Apfelbaum wächst direkt über dem Quellbecken. Die innere Biegung lässt den Starter dieselbe Gruppe zweimal erreichen. Keine Felswand im Hintergrund. | W1 Neblinge mit viel Abstand, W3 erster Huschschatten, W6 dichter Pulk, W10 zwei versetzte Gruppen mit einem großen Blattträger als Anführer. Keine Bossregeln im Tutorial. Die Quelle beginnt zu sprudeln. |
| [1-2 Mühlenbach](index.html#2) · 9 | Der Bach durchquert die Bildmitte. Zwei Holzstege und ein Wehr bilden eine schmale Insel. Zentral beide Ufer bedienen oder die schnellen Läufer schon am ersten Steg bremsen. | W2 Sprint mit angelegten Ohren, W4 Motten, W7 beide nacheinander. W9 eine Lücke zwischen Schwarm und Sprintern zum Reagieren. Die Schaufeln greifen ins Wasser und in der Mühle geht Licht an. |
| [1-3 Sonnenhang](index.html#3) · 10 | Drei gestaffelte Getreideterrassen mit niedrigen Trockenmauern. Auf den Stufen zeichnen sich Sonnenstrahlen ab. Die untere Rune verstärkt Angriffe, die obere erweitert die Reichweite. | W4 Motten über den unteren Feldern, W7 Sprint zur Kuppe, W10 Nebelhirsch. Das Sonnenrad öffnet den Blick hinab in die Klamm. Erstgewinn Rankling. |

**Nebelhirsch** · Die Verästelungen seines Geweihs zeichnen sich im Getreide ab. Erst ruft er Schattenmotten. Bei 50 % Leben senkt er den Kopf, schirmt sich ab und beschleunigt. Eine Fähigkeit auf der letzten Terrasse abpassen oder bereits unten die Motten beseitigen. Alvas und Vaels Tipps anpassen. Im aktuellen Katalog besitzt der Hirsch keine im Tipp erwähnte Heilung.

## Akt II | Die Donnernden Klammen

Spieler entscheiden zwischen frühem Ausbau, einem gemeinsamen Engpass und einer zweiten Verteidigungslinie. Das Geräusch von fallendem Wasser wird auf der Brücke zu einem hohlen Schritt und im Becken zu rhythmischem Zischen.

| Karte | Spielbarer Ort und Entscheidung | Aufbau und Abschluss |
|---|---|---|
| [2-1 Wasserfallklamm](index.html#4) · 10 | Schmale Felsbänder zwischen zwei senkrechten Wasserfällen. Die erste Geröllstelle deckt beide Gischtkehren, die zweite den trockenen Auslauf. Der Wasserfall bleibt hinter den Einheiten. | W1 Gischtgeister, W4 erste Kneifer, W7 schneller Nachzug. W10 ein schweres Paar mit versetztem Gischtschwall. Ein Regenbogen steht zwischen den Fällen. |
| [2-2 Basaltbrücke](index.html#5) · 10 | Ein Y aus sechseckigen Steinsäulen. Unter dem gemauerten Bogen ist freie Tiefe sichtbar. Zwei offene Zufahrten und ein gemeinsamer Pfeiler zwingen zur Wahl zwischen früher Trennung und Flächenschaden. | W1 und W2 zeigen die Tore einzeln. W4 beide gleichzeitig. W6 erste Blasenkugel, W10 erreichen zwei Kugeln versetzt den Zusammenschluss. Laternen laufen über den Bogen. |
| [2-3 Geysirbecken](index.html#6) · 12 | Ockerweiße Sinterränder um türkisfarbene Thermalbecken. Die Route umkreist die Dampfzone und endet in einem sichtbaren Abfluss. Hier einen letzten Platz für schnelle Kerne reservieren. | W2 erster Sprühstoß, W5 Teilung, W9 Panzer und Tropfen, W12 Gischtkoloss. Nach dem letzten Kern legt sich der Dampf. Erstgewinn Frostling. |

**Gischtkoloss** · Platten lösen sich bei 66 und 33 % Leben. Das bestehende Acht-Sekunden-Intervall erhält eine Blasenwarnung und eine am Becken ausgerichtete Wirkfläche. Beim Ausbruch öffnen sich die Fugen des Kolosses für einen kurzen Angriffszeitraum. Beim Zerfall bleiben zwei schnelle Kerne auf dem Weg. Der Wellenabschluss wartet auf beide. Eine schmale zweite Linie kann den Kampf noch retten.

## Akt III | Der Verwunschene Mondhain

Erst lesen Spieler den Wechsel am Himmel, dann die Deckung eines einzelnen Gegners, schließlich die Verbindung zwischen zwei Ufern. Der Klang wandert vom hellen Laternenklirren zu tiefem Tropfenhall und einzelnen Harfentönen.

| Karte | Spielbarer Ort und Entscheidung | Aufbau und Abschluss |
|---|---|---|
| [3-1 Mondhain](index.html#7) · 10 | Ein spiralförmiger Wurzelsteg unter einer sichelförmigen Weide. Der Mond spiegelt sich in der Quelle. Alle drei Wellen wechselt der Segen zwischen Angriffstempo und kürzerer Wartezeit für Fähigkeiten. | W1 Räuber mit leuchtender Laterne, W4 erster Wechsel, W7 Rückwechsel, W10 ein Laternenzug durch die innere Spirale. Die Lichter bilden ein Sternbild. |
| [3-2 Glühpilz-Grotte](index.html#8) · 11 | Zwei dunkle Höhlenkammern ohne freien Himmel. Riesige Pilzkappen rahmen den Durchlass. Helle Kreise am Boden sind sichere Positionen für kurze Reichweite. | W1 ein Sporenflüsterer im Licht, W3 einer in Deckung, W6 Räuber als Ablenkung, W9 ein Schwan mit sichtbarem Faden. W11 beide Kammern im Wechsel. Ein Leuchtband wächst bis zur Quelle. |
| [3-3 Spiegelteich](index.html#9) · 12 | Fast die gesamte Fläche ist stilles Wasser. Zwei helle Seerosenstege umschließen die freie Sicht auf ein Marmortor. Das besser verteidigte Ufer darf bewusst wechseln. | W2 Einzelfaden, W5 erster Uferwechsel, W9 zwei versetzte Paare, W12 Schleierkönigin. Die Spiegelung des Marmortors schließt sich. Erstgewinn Glimmer. |

**Schleierkönigin** · Sie öffnet einen Flügel in Richtung des geschützten Ufers. Ein sichtbarer Faden führt zu einem Spiegelschwan. Sein Schildbruch löst die Verbindung, alternativ endet sie nach einem festen Zeitfenster. Bei 66 und 33 % wechselt sie die Seite. Keine dauerhafte Unverwundbarkeit. Für kleine Geräte reicht eine gespiegelte Tor-Silhouette im Wasser.

## Akt IV | Herbsthöhen und Glutöfen

Der Schwerpunkt wechselt vom gezielten Tau-Gewinn über eine schnelle Abkürzung zum richtigen Moment für einen starken Treffer. Raschelnde Blätter, gespannte Seile und das Atmen des Blasebalgs ersetzen die Bachkulisse.

| Karte | Spielbarer Ort und Entscheidung | Aufbau und Abschluss |
|---|---|---|
| [4-1 Bernsteinhain](index.html#10) · 11 | Der Weg verläuft über freiliegende Wurzeln unter einem gebrochenen Aquädukt. Ein haushoher Bernstein ersetzt die Dorfkulisse. Die beiden Harzsockel machen den letzten Treffer wertvoll. | W1 Harzschnecken, W4 kleine Begleiter, W7 erster Wirbel, W11 ein langsamer Zug unter schnellem Druck. Ein Tropfen fließt durch das Aquädukt. |
| [4-2 Windgrat](index.html#11) · 12 | Eine dünne Schneide über dem Wolkenmeer. Das gleiche Tor führt gerade über den schnellen Grat oder um den langen Felssporn. Vor jeder Welle weisen Wimpel auf die belegte Spur. | W1 lange Schleife, W2 einzelne Wirbel oben, W5 beide Spuren, W8 erster Kohlenpanzer unten, W12 kurzer Sprint direkt vor dem langsamen Zug. Die Wimpel öffnen sich zum Krater. |
| [4-3 Glutkessel](index.html#12) · 12 | Ein durchbrochener Gusseisenring um einen offenen Ofen. Kupfernähte und abgekühlte Schlacke zeichnen die Rampe. Der äußere Schmiedeplatz trifft Gruppen, der innere die letzte Kurve. | W2 Abkühlung eines Panzers, W6 Wechsel im Takt, W10 Begleiter über die Rampe, W12 Aschefürst. Die Lava wird zu schwarzem Glas. Erstgewinn Bernling. |

**Aschefürst** · Orange Fugen und schwere Platten signalisieren den Start mit Schwäche gegen Wasser und Stein. Bei 66 % schließt sich ein kantiger Eisschild, anfällig für Feuer und Licht. Bei 33 % bricht der Panzer auf und Wasser und Sturm helfen. Der Ofen kündigt jede Phase mit einem Blasebalgstoß an. Ein Team ohne genau passende Elemente kann die Abkühlung abwarten und dann seine Fähigkeiten bündeln.

## Akt V | Über dem Wolkenmeer

Entscheidend ist der Blick auf die nächste Gefahr. Die Spieler lernen gemeinsame Reichweite, wandernde Verstärkung und die Reihenfolge der Risse. Ein einzelner Ton der Heimatquelle kehrt am Ende als vollständiges Motiv wieder.

| Karte | Spielbarer Ort und Entscheidung | Aufbau und Abschluss |
|---|---|---|
| [5-1 Wolkensteg](index.html#13) · 12 | Drei frei schwebende Inseln, Hängebrücken und riesige weiße Segel. Von der Mitte sind beide Landungen erreichbar. Auf den äußeren Inseln bleibt mehr Zeit für jeden einzelnen Gegner. | W1 ein Rochen, W3 Gegenrichtung, W6 Kristallschemen, W9 wechselnde Landungen, W12 gemeinsamer Anflug. Die Segel tragen die Inseln höher. |
| [5-2 Sternenwarte](index.html#14) · 13 | Ring aus blauem Stein über einem offenen Sternenschacht. Goldene Speichen bilden die Plätze. Ein Zeiger markiert schon während der aktuellen Welle die nächste Sternenrune. | W1 verstärkter Startplatz, W4 Schildgruppe, W7 erster Finsterniskern, W10 Wahl zwischen Kern und Schild, W13 eine Kette versetzter Kerne. Die Uhr zeigt zum Thron. |
| [5-3 Thron der Urquelle](index.html#15) · 15 | Drei eigenständige Marmordämme in einem zerbrochenen Amphitheater, in der Mitte eine aufwärts fließende Quelle. Durch die Lücken sieht man weit unten das Tal. Genug Sicht auf jedes Tor. | W1 bis 4 erster Arm, W5 bis 10 zweiter Arm dazu, W11 bis 14 alle drei. Vor W5 und W11 leuchtet der nächste Bogen. W15 Uralter Nebelfürst. Der Ring schließt sich. Erstgewinn Zunderling. |

**Uralter Nebelfürst** · Vier Phasen behalten. Der erste Ring ruft Kristallschemen, der zweite kündigt eine Rochenlandung an, der dritte öffnet einen Finsterniskern am schwächeren Arm, der vierte legt das Herz frei. Ein sichtbarer Ringabschnitt und das Torsymbol in der Wellenvorschau markieren die Richtung. Kein unangekündigter Wechsel des Laufwegs. Die Wellen 10 und 14 bekommen eigene Vorboten aus Akt V. Die besiegten Wächter erscheinen erst nach dem Kampf als Lichter am Horizont.

## Gegnerproduktion und Wellen

Die vier Spalten von [wesen.png](wesen.png) zeigen pro Akt drei Hauptgegner und rechts den Boss. Jeder neue Gegner erhält eine eigene Silhouette, Bewegung, ein lesbares Vorzeichen und eine Gegenmaßnahme. Die Formen orientieren sich an der [Kunstbibel](../kunstbibel.md). Helle Augen und ein auslaufender Nebelsaum halten die Gegner optisch zusammen.

| Akt | Vorhandene Figuren weiterentwickeln | Neue Figuren und Gegenmittel |
|---|---|---|
| I | Nebling mit Blattbüschel, Huschschatten mit angelegten Ohren, Schattenmotte mit Fächerfühlern | Keine weitere Grundfigur. Aufstellung am Doppelbogen, Verlangsamung und Fläche einzeln lehren. |
| II | Gischtgeist mit Schaumkamm, Gischtkerne als Teilprodukte | Basaltkneifer öffnet die Scheren nach der Biegung. Blasenkugel zerplatzt in zwei Tropfen, die eine hintere Linie abfängt. |
| III | Laternenräuber mit Beutellicht, Sporenflüsterer mit Leuchtkappe | Spiegelschwan bindet genau einen Partner. Schild brechen oder Trennung abwarten. Der Faden verschwindet sofort, wenn ein Partner fällt. |
| IV | Sturmwirbel mit Wimpelschweif | Harzschnecke verliert die Schale kurz vor dem Ende. Kohlenpanzer zeigt seine Abkühlung an offenen Fugen. Beide belohnen zeitlich gezielten Schaden. |
| V | Kristallschemen mit einer klar sichtbaren Schildfacette | Wolkenrochen beschleunigt zwischen zwei markierten Punkten auf dem Weg. Der Finsterniskern kündigt eine Verstärkung an, die bei rechtzeitiger Niederlage entfällt. |

Damit sind **acht vorhandene und sieben neue Hauptgegner** vorgesehen. Die fünf bestehenden Boss-IDs bleiben. Borkenkriecher, Irrlicht, Dunstblase und andere bisher allgegenwärtige Figuren bleiben für Endlosspiel, Ereignisse und bestehende Chronikeinträge verfügbar. Die fünf regulären Aktfamilien bleiben voneinander getrennt, einschließlich der Helfer in den Bossphasen. Für die Schlusswellen der ersten beiden Karten pro Akt werden vorhandene Familienmitglieder in besonderen Formationen verwendet. Große Varianten erhalten ein erkennbares Merkmal, keine zusätzliche Bossleiste.

### Erstes spielbares Beispiel für 2-2

Ziel ist eine Entscheidung vor der Brücke. Der obere Arm ist länger, der untere beginnt näher am Pfeiler. Die Pfeilerposition erreicht beide. Die Gruppenstärken sind Startwerte für den Test. Den bisherigen Tau-Ertrag und die Laufzeit je Welle vor dem Umbau protokollieren.

| Welle | Oberer Arm | Unterer Arm | Was man daran lernen kann |
|---|---|---|---|
| 1 | 6 Gischtgeister | frei | Reichweite am Bogen sehen |
| 2 | frei | 3 Kneifer | Offene Scheren nach der Kehre erkennen |
| 3 | 2 Kneifer | frei | Trefferfenster auf dem anderen Arm testen |
| 4 | 4 Gischtgeister | 2 Kneifer | Erste gemeinsame Welle |
| 5 | 3 Kneifer | 5 Geister mit Verzögerung | Ankunft am Pfeiler bündeln |
| 6 | 1 Blasenkugel | frei | Zwei Tropfen am freien Auslauf verfolgen |
| 7 | 5 Geister | 1 Kugel | Reserven am Auslauf prüfen |
| 8 | 2 Kneifer, 1 Kugel | 3 Kneifer | Schildfenster oder Teilung zuerst lösen |
| 9 | 6 Geister | 6 Geister | Flächenschaden am Bogen nutzen |
| 10 | 3 Kneifer, 1 Kugel | 1 Kugel, danach 4 Geister | Zweite Teilung erst nach der ersten abfangen |

Die Verzögerung aus Wegstrecke bis zum Pfeiler und tatsächlichem Tempo bestimmen. Bei W5 startet die schnellere Gruppe um die Differenz der Ankunftszeiten später. Bei W10 sollen zwischen den beiden Teilungen etwa zwei Sekunden Spielzeit liegen, wenn gleich viel Schaden auf beide Arme wirkt. Bei abweichendem Team bleibt der Zeitpunkt des Zerplatzens vom Kampf abhängig.

## Kampagnenpunkte im Spiel

1. **Orientierung.** Je Akt ein Panorama mit drei großen Bildmedaillons auf einem geschwungenen Reisepfad. Das Motiv sitzt auch in der 3D-Karte an einem wiedererkennbaren Ort. Oben bleiben Aktwahl, Gesamtsterne und Chronik. Die jetzige schmale 15er-Leiste wird zur aufklappbaren Schnellreise mit fünf Zeilen und drei bebilderten Zielen pro Zeile. Keine abgeschnittenen Aktnamen.
2. **Auswahl.** Ein Tipp wählt den Ort aus. Ein Messingring und ein kleiner Zeiger markieren ihn. Die rechte Seite zeigt Name, Wellen, genau einen taktischen Plan aus den echten Wegdaten, Hauptgegner-Porträts, eine kurze Empfehlung und die Erstbelohnung. Team, Relikt, Mondlicht und Kampfstart bleiben erreichbar. Die Auswahl allein startet keinen Kampf. Die Akt-Truhen bei 3, 6 und 9 Sternen bleiben unter der Landschaft.
3. **Zustände.** Gesperrte Orte zeigen ein gedämpftes Motiv mit Schloss und Freischaltbedingung. Die Vorschau bleibt zugänglich. Das nächste Ziel trägt eine Fahne, abgeschlossene Orte zeigen die tatsächlich verdienten Sterne und die reparierte Landmarke, bestandene Mondlichtprüfungen eine Sichel. Ein Boss erhält eine eigene Krone und vor der Begegnung eine Silhouette. Die Chronik zeigt nur entdeckte Figuren im Detail. Die HTML-Vorschau legt alle Entwürfe offen.
4. **Rückkehr.** Beim ersten Sieg läuft ein Lichtpunkt zum nächsten Ort. Für die freigeschaltete Karte wird das jeweilige Detail aus der Spalte „Aufbau und Abschluss“ dauerhaft sichtbar. Den Zustand aus den vorhandenen Sternen ableiten. Bei erneuten Siegen die Sequenz überspringen. Im Modus für ruhige Bewegung sofort auf das fertige Bild umschalten.
5. **Lesbarkeit.** Figuren, Weg, Türme und Effekte brauchen Vorrang. Unruhige Details an die Ränder legen. Das Bild enthält keinen eingebrannten Text. Deutsch und Englisch getrennt setzen. Ziele mindestens 64 × 64 bei 1600 × 900. Kurztexte, sichtbarer Tastaturfokus und eindeutige Symbole zusätzlich zur Farbe. Die Tutorialtafel darf keinen Ort und keinen Startknopf verdecken.

## Umsetzung in Godot

| Reihenfolge | Arbeitspaket | Abnahme vor dem nächsten Schritt |
|---|---|---|
| 1 | **Ausgangslage sichern.** Alle 15 Karten samt Wellenvorschau, Wegen, Laufzeiten, Tau und Platzabdeckung erfassen. Den vorhandenen Screenshot-Lauf von drei Kampffeldern auf alle Orte erweitern. | Zu jeder ID gibt es eine vergleichbare Aufnahme und Messwerte für einen frühen und einen ausgebauten Spielstand. |
| 2 | **Zwei Gegenproben bauen.** Quellwiese und Basaltbrücke mit echten 3D-Flächen, je einem Gegnertrupp, Kamera und bebilderter Auswahl bis zum Siegbild durchspielen. Danach am Thron drei Tore und die Sicht auf den Innenring erproben. | Die Brücke hat sichtbar freien Raum unter dem begehbaren Deck. Auf beiden Armen bleiben die Figuren auf dem Weg. Der erste Ort bleibt ohne Spezialteam gewinnbar. |
| 3 | **Akt I und II abschließen.** Alle sechs Karten mit vollständigen Wellensets, neuen Figuren, Animation, Klang und beiden Bossen ausstatten. Die Schnellreise, Erstgewinne, Niederlage und erneute Auswahl testen. | Starterteam und alternative Aufstellung funktionieren. Die Aktbosse rufen nur passende Diener. Der Gischtkoloss zahlt die Belohnung erst nach dem letzten Kern aus. |
| 4 | **Akt III, IV und V nacheinander ausarbeiten.** Erst Deckung und Verbindungen, dann Rüstung und Tempo, danach Risse und Mehrweg-Finale. Pro Akt zuerst die Bossmechanik an einem Einzelgegner prüfen. | Jeder Akt ist mit bereits verfügbaren Monstern zu schaffen. Keine seltene Beschwörung ist Pflicht. Jede Spezialregel wird vor dem Boss in Ruhe gezeigt. |
| 5 | **Bild und Spiel zusammenführen.** Finale Ortsbilder aus der fertigen 3D-Szene mit eigener Vorschaukamera ohne HUD aufnehmen. Dieselben Blickpunkte wie in den Bildvorlagen verwenden. Die fünf Panoramen und Porträts darauf abstimmen. | Aus der Auswahl gelangt man erkennbar an denselben Ort. Ein Bildvergleich bei kleinen Vorschaumaßen und unter Last ist bestanden. |

### Technische Stellen mit besonderem Risiko

- **Gelände.** In `scripts/view/world/` pro Karte festlegen, wo tragender Boden, Weg, Wasser, Abgrund, Hintergrund und große Bauwerke liegen. `ValleyLayout._plan_water()` und die Standardaufrufe für Flora und Landmarken nur für geeignete Karten aktivieren. `ValleyGround.terrain()` erzeugt derzeit ein durchgehendes Mesh. Für Brücken, Inseln, Ofen und Tempel echte Aussparungen mit eigenen Decks und Seitenwänden bauen. Die Spielflächen zunächst bei Höhe 0 halten. Stufen und Tiefen entstehen durch Mauern, tieferliegende Flächen und freie Kanten. So bleiben Eingabe und Reichweiten konsistent.
- **Wegtreue.** `ValleyGround.field_map()` zeichnet derzeit nur `layout.path` in den Wegkanal. Auch jeden Eintrag aus `extra_paths` zeichnen. `ValleyView.landmarks()` bei der Kameraplanung um zusätzliche Tore erweitern. In `MapData.coverage()` die Abdeckung je Weg berechnen. Zusammenlaufende Abschnitte bei der Gesamtbewertung gewichten. Auf dem Windgrat gibt es zwei Wege mit einem gemeinsamen Start. In `TalMapPreview.legend_items()` getrennte Startpunkte zählen.
- **Kurven.** Die Skizzen geben die Silhouette vor. Für Rundungen eine gemeinsame abgetastete Linie in Simulation, Wegdarstellung und Vorschau verwenden. Derzeit erwartet `test_battle_karten.gd` achsparallele Abschnitte. Für gekrümmte Karten die Geradenprüfung durch Feldgrenzen, Abstände und Kontinuität ersetzen. Untergrund, Quelle, Pfadende und Trefferposition dürfen nicht auseinanderlaufen.
- **Kampflogik.** Werte und Formationen in `scripts/data/`, Verhalten in `scripts/logic/battle/`, sichtbare Reaktionen in `scripts/view/`. Aktuell gilt Gischt als globaler Bonus, die Geysirzone liegt fest bei (0, 2), der Wind gibt dauerhaft Tempo. Die Ortsdaten sollen dieselben Flächen und Zeitfenster für Berechnung und Anzeige liefern. Nähe enttarnt im derzeitigen Schadenscode noch keine Sporenflüsterer. Die neuen Lichtkreise und die Schildverbindung der Königin brauchen eigene Regeln und Tests.
- **Wellen und Fortschritt.** Die Quellwiese greift aktuell auf `WaveCatalog.CAMPAIGN` zurück. Die neuen Kampagnenwellen samt passender Vorschau separat führen und das Verhalten für Endlosspiel und Ereignisse ausdrücklich testen. Bestehende Gegner-IDs lesbar halten. `CampaignProgress` bleibt für Freischaltung, alte Bestwellen, Truhen, Sterne und Erstgewinne zuständig. `map_hp_scale` sowie Wellenwachstum bei allen Vergleichsläufen berücksichtigen.
- **Bilder und Figuren.** Die PNG-Bögen hier sind Konzeptmaterial und durch `.gdignore` vom Spielimport getrennt. Für die Produktion je Ort einen quadratischen Bildausschnitt und eine breite Fassung vorbereiten. Nur das aktuelle Panorama und die zugehörigen Texturen vorhalten. Keine 15 parallel gerenderten 3D-Vorschauen. Die sieben neuen Gegner in `EnemyCatalog`, `EnemyModels`, Chronik, Übersetzung und Klang ergänzen. Gemeinsame Materialien und begrenzte Effekte verwenden.
- **Navigation.** `TalMapScreen.choose_buttons`, `world_pins`, `inspect()` und die Signale für Team, Auswahl und Kampf erhalten. Das Panorama und die Schaltflächen beziehen die Position aus denselben Ankern. Die Lageransicht bleibt auf der Heimatwiese. Für gesperrte Karten gibt es keine startbare Aktion.

### Fertig, wenn diese Prüfungen bestanden sind

- [ ] Ohne Namen und Farbe lassen sich alle 15 Spielfelder anhand ihrer Silhouette zuordnen. In einem kurzen Spieltest erkennen neue Spieler nach dem Blick auf den Kampagnenpunkt die Landmarke im Kampf wieder.
- [ ] Alle Wege jeder Karte führen zu derselben Quelle. Je Weg mindestens 401 Stichproben auf sichtbare Deckung prüfen, maximal 0,65 m Abweichung gemäß bestehendem Welttest. Die Abstände zu Bauplätzen gelten für sämtliche Wege. Wasser unter einer Brücke ist zulässig, sofern das Deck überall trägt.
- [ ] 169 normale Wellen und die Mondlichtvarianten haben gültige Gegner und Pfadindizes. Helfer, Teilungen, bei hohem Schaden übersprungene Schwellen, frühe Folgewellen sowie 1×, 2× und 4× testen. Keine Warnung darf erst im Moment des Treffers erscheinen.
- [ ] Je Karte zwei verschiedene gewinnbare Aufstellungen mit bis dahin erreichbaren Teams nachspielen. Probeläufe für Tau, Dauer, Restleben und erste Niederlage auswerten. Zu starke Engpässe durch Wegführung oder Spawn-Abstand korrigieren, bevor Lebenspunkte erhöht werden.
- [ ] Frisches und altes Profil, Weiterreise, Wiederholung, 45 Sterne, Truhen, Chronik und einmalige Belohnungen prüfen. Die Tests für den bisherigen Nebelfürsten in Welle 10 dort erhalten, wo der klassische Modus weiterläuft.
- [ ] Godot-Tests und Autotest über `tools/test.ps1`, Bildvergleich über `tools/shot.ps1`, Balance über `tools/balance/run.ps1`, Leistung über `tools/bench.ps1`. Deutsch und Englisch bei 1280 × 720, 1600 × 900 und breitem Android-Querformat prüfen. Ziel sind 60 FPS am PC mit 80 Gegnern und mindestens 30 FPS auf einem Mittelklasse-Android-Gerät.
