// Wegskizzen im Format 320 x 140. Jede Linie führt vom Tor zur Quelle.
// Ein goldener Punkt kennzeichnet die im Text beschriebene Schlüsselposition.
const akte = [
  ["Das Erwachende Tal", "Tal", "Rankling", [
    ["Nebling", "Die Blätter zittern, wenn der Pulk dichter wird. Warte mit dem Flächentreffer bis zur zweiten Kurve."],
    ["Huschschatten", "Legt die Ohren an und sprintet über den Steg. Bremse ihn vor der ersten Planke oder fange ihn am Auslauf ab."],
    ["Schattenmotte", "Folgt dem Schatten des Hirsches im Schwarm. Ein Flächentreffer bei der Landung räumt die Gruppe ab."],
    ["Nebelhirsch", "Ruft Motten. Bei halbem Leben senkt er das Geweih und sprintet unter einem Schild los. Hebe eine Fähigkeit für die obere Terrasse auf."]
  ]],
  ["Die Donnernden Klammen", "Klammen", "Frostling", [
    ["Gischtgeist", "Gleitet schnell durch den Sprühregen. An der Engstelle treffen Sturm und Wasser eine ganze Gruppe."],
    ["Basaltkneifer", "Schließt die Scheren vor dem Körper und wird zäh. Nach der Kehre öffnet er sie. Dort lohnt sich hoher Einzelschaden."],
    ["Blasenkugel", "Zerplatzt in zwei schnelle Tropfen. Lass hinter der ersten Verteidigung noch Platz für ein zweites Monster."],
    ["Gischtkoloss", "Seine Platten reißen im Dampftakt auf. Er zerfällt am Ende in zwei Gischtkerne. Halte den Abfluss bis zum letzten Tropfen besetzt."]
  ]],
  ["Der Verwunschene Mondhain", "Mondhain", "Glimmer", [
    ["Laternenräuber", "Eine volle Laterne verrät den Schild. Früh aufbrechen und am inneren Bogen die zusätzliche Tau-Beute sichern."],
    ["Sporenflüsterer", "Sein Hut glüht beim Tarnen. Aus der Nähe, mit Licht oder einer Markierung wird er wieder verwundbar."],
    ["Spiegelschwan", "Ein Silberfaden verbindet ihn mit einem Verbündeten. Brich seinen Schild oder warte, bis die Wege auseinanderlaufen."],
    ["Schleierkönigin", "Webt einen Schild zu einem Ufer. Brich den sichtbaren Anker am Schwan oder nutze das freie Ufer. Beim Flügelaufschlag wechselt sie die Seite."]
  ]],
  ["Herbsthöhen und Glutöfen", "Herbsthöhen", "Bernling", [
    ["Harzschnecke", "Die schwere Schale splittert kurz vor dem Ende. Plane den letzten Treffer im Bereich eines Bernstein-Sockels ein."],
    ["Sturmwirbel", "Ein flatterndes Band kündigt den kurzen Weg an. Verlass dich auf Reichweite und direkten Schaden, denn Bremsen hilft wenig."],
    ["Kohlenpanzer", "Vorm Ofen glühen die Fugen. Nach dem Abkühlen fällt sein Schutz kurz ab. Spare dafür den stärksten Angriff auf."],
    ["Aschefürst", "Der Ofen wechselt von orange glühender Rüstung zu einem Eisschild und zurück. Wasser, dann Feuer oder Licht, dann wieder Wasser einsetzen."]
  ]],
  ["Über dem Wolkenmeer", "Wolkenmeer", "Zunderling", [
    ["Wolkenrochen", "Breitet die Flügel aus und gleitet in einem Schub über die Lücke. Vom mittleren Pfeiler aus erreichst du beide Landungen."],
    ["Kristallschemen", "Seine Facetten zeigen den Schildaufbau. Stein oder Licht vor der nächsten Aufladung einsetzen."],
    ["Finsterniskern", "Sein Goldring markiert den nächsten Riss. Zerstöre den Kern früh, dann bleibt die angekündigte Verstärkung aus."],
    ["Uralter Nebelfürst", "Vier Phasen führen von der Kristallwache über Gleitflug und Finsternis zum offenen Nebelherz. Die Bruchstücke des Rings zeigen den nächsten aktiven Arm."]
  ]]
];
// Name, Wellen, Entscheidung, Veränderung nach dem Sieg, Wege, Schlüsselposition, Fokusfigur
const orte = [
  ["Quellwiese",10,"Zwei weite Bögen durch den Obstgarten. Setze dein erstes Monster an die Innenkurve unter dem Apfelbaum. Dort erwischt es den Pulk zweimal.","Die Quelle sprudelt und die ersten Äpfel reifen.",["M16 32 H106 Q148 32 148 72 T190 112 H244 Q299 112 299 55 V24"],[172,78],0],
  ["Mühlenbach",9,"Das Mühlrad teilt den Bach. Baue auf der Insel für beide Stege oder fange die schnellen Huschschatten direkt hinter dem Wehr ab.","Das Rad dreht sich und die Mühle leuchtet.",["M16 106 H94 V28 H154 V109 H301"],[124,63],1],
  ["Sonnenhang",10,"Drei erntereife Terrassen führen zum Sonnentor. Die untere Rune räumt Motten ab. Die obere deckt den letzten Sprint des Hirsches.","Das Sonnenrad geht auf und wirft Licht in die Klamm.",["M16 120 H239 V73 H85 V21 H302"],[113,45],3],
  ["Wasserfallklamm",10,"Unter den Zwillingsfällen liegen zwei Geröllplätze. Öffne zuerst den Blick auf die Sprühzone oder sichere die trockene Kehre am Ausgang.","In der Gischt erscheint ein Regenbogen.",["M16 112 H78 V24 H132 V111 H203 V41 H257 V96 H302"],[106,64],0],
  ["Basaltbrücke",10,"Zwei Felstore münden auf einen schmalen Bogen über dem Abgrund. Schalte die Kneifer vor der Brücke aus oder bündele beide Trupps am Pfeiler.","Goldene Laternen laufen über den Brückenbogen.",["M16 23 H95 V70 H302","M46 117 H95 V70 H302"],[130,43],1],
  ["Geysirbecken",12,"Der mittlere Krater bremst alle acht Sekunden. Nutze den Dampf für Flächenschaden und besetze den Abfluss gegen die beiden Kerne.","Der Dampf sinkt, türkisfarbene Becken bleiben zurück.",["M16 37 H65 Q88 37 88 64 Q88 116 147 116 H197 Q249 116 249 70 Q249 22 199 22 H154 V69 H192"],[130,69],3],
  ["Mondhain",10,"Ein Laternenpfad windet sich unter der Sichelweide ein. Nach drei Wellen wechselt der Segen. Plane die Fähigkeiten für den inneren Bogen ein.","Die Laternen spiegeln ein Sternbild im Gras.",["M16 93 Q45 15 158 15 Q302 15 302 73 Q302 124 169 124 Q82 124 82 75 Q82 49 150 49 H211 V82 H165"],[117,88],0],
  ["Glühpilz-Grotte",11,"In zwei Pilzkammern liegen sichere Lichtkreise. Setze ein Monster nah an den Felsspalt oder markiere getarnte Ziele schon am Eingang.","Die Pilze leuchten vom Eingang bis zur Quelle auf.",["M16 32 H106 V107 H157 V44 H245 V109 H302"],[181,80],1],
  ["Spiegelteich",12,"Zwei Seerosenstege umschließen den See. Brich den Schildfaden am Schwan oder konzentriere deine Angriffe auf das ungeschützte Ufer.","Die Spiegelung des Marmortors schließt sich.",["M16 22 H251 V70 H163","M16 118 H198 V70 H163"],[225,46],3],
  ["Bernsteinhain",11,"Der Weg folgt zwei Wurzeln unter dem Aquädukt. Setze die letzten Treffer an den Harzsockeln für mehr Tau oder investiere früh in Geröll.","Ein goldener Tropfen läuft durch das Aquädukt.",["M16 72 H65 V19 H149 V118 H233 V72 H302"],[173,94],0],
  ["Windgrat",12,"Am Wimpelmast teilt sich der Grat. Die Fahnen zeigen die schnelle Spur. Decke sie von oben und lass schwere Gegner die lange Schleife laufen.","Die Wimpel entfalten sich und weisen zum Krater.",["M16 30 H83 V112 H241 V30 H302","M16 30 H302"],[109,54],1],
  ["Glutkessel",12,"Ein gebrochener Ring aus Gusseisen umschließt den Ofen. Nutze den äußeren Schmiedeplatz für Gruppen und die innere Rampe für den Phasenwechsel.","Die Lava erstarrt zu schwarzem Glas.",["M16 111 H249 Q302 111 302 64 Q302 23 244 23 H102 Q53 23 53 60 H191"],[222,62],3],
  ["Wolkensteg",12,"Zwei Hängebrücken verbinden drei schwebende Inseln. Der mittlere Pfeiler erreicht beide Landungen. Die äußeren Inseln bieten längere Angriffszeit.","Die Segel öffnen sich und die Inseln steigen auf.",["M16 23 H117 V72 H218 V38 H302","M16 118 H218 V38 H302"],[185,95],0],
  ["Sternenwarte",13,"Ein goldener Zeiger kündigt den nächsten verstärkten Platz an. Besetze mehrere Speichen, bevor die Kristallschemen den Innenring erreichen.","Die Sternenuhr richtet sich auf die Urquelle aus.",["M16 69 H60 Q60 17 161 17 Q274 17 274 69 Q274 121 161 121 V70 H213"],[136,69],2],
  ["Thron der Urquelle",15,"Drei Dämme laufen im offenen Tempel zusammen. Vor Welle 5 und 11 kündigt der Ring ein neues Tor an. Halte eine Fähigkeit für das Nebelherz zurück.","Das Wasser steigt zum Himmel. Auf der Quellwiese blüht der Baum.",["M16 21 H111 V72 H161","M16 119 H161 V72","M302 23 H248 V72 H161"],[190,99],3]
];
