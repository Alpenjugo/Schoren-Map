# Wichtelweg-Karte Schoren

Interaktive Karte für den Wichtelweg des Freizeitclubs Schoren (St. Gallen): Besucher sehen die teilnehmenden Häuser, die Verwaltung trägt sie nach dem Anmelden direkt auf der Karte ein. Diese Anleitung führt in vier Schritten zur Karte auf der Website. Rechne mit etwa 45 Minuten.

**Inhalt des Pakets**

| Datei / Ordner | Zweck |
|---|---|
| `public/` | Die fertige Karte. Diesen Ordner veröffentlicht Cloudflare. |
| `public/config.js` | Verbindung zur Datenbank. Hier kommen in Schritt 2 zwei Werte hinein. |
| `supabase/einrichtung.sql` | Richtet die Datenbank samt Zugriffsschutz ein. |
| `jimdo-einbettung.html` | Code-Schnipsel für die Jimdo-Seite. |
| `src/` | Quelle der Karte und Daten. Daraus baut `npm install && npm run build` die Datei `public/index.html`. |

Tipp: Öffne `public/index.html` vorher einmal per Doppelklick. Ohne Datenbank läuft die Karte im Demo-Modus, und du kannst die Verwaltung ausprobieren (Menü oben links → «Anmelden (Organisation)», beliebige E-Mail und beliebiges Passwort). Die Demo-Daten bleiben nur in deinem Browser.

---

## Schritt 1: Datenbank bei Supabase einrichten

1. Auf [supabase.com](https://supabase.com) ein kostenloses Konto anlegen. Wenn möglich mit einer Vereinsadresse, damit die Karte nicht an einer Person hängt.
2. **New project** anlegen:
   - Name z. B. `wichtelweg-schoren`
   - Region **Central EU (Frankfurt)**
   - Ein sicheres Datenbank-Passwort wählen und gut aufbewahren. Es wird für die Karte nicht gebraucht.
3. Warten, bis das Projekt bereit ist (1–2 Minuten).
4. Links **SQL Editor** öffnen → **New query** → den ganzen Inhalt von `supabase/einrichtung.sql` einfügen → **Run**. Es muss «Success» erscheinen.
5. **Selbstregistrierung ausschalten:** Unter **Authentication** in den Einstellungen für die Anmeldung (Sign In / Providers) die Option **Allow new users to sign up** deaktivieren und speichern. So kann niemand selbst ein Konto anlegen.
6. **Konten anlegen:** **Authentication → Users → Add user → Create new user**.
   - E-Mail und Passwort eingeben.
   - Die Option zur automatischen Bestätigung (**Auto Confirm User**) anhaken.
   - Für die zweite Person dasselbe wiederholen.

## Schritt 2: Karte mit der Datenbank verbinden

1. In Supabase oben auf **Connect** klicken, oder unter **Project Settings → API Keys** nachsehen. Dort stehen:
   - die **Project URL**, z. B. `https://abcdefgh.supabase.co`
   - der **Publishable key**, beginnt mit `sb_publishable_`. Falls nur ein «anon key» angezeigt wird, geht auch dieser.
2. Auf GitHub die Datei `public/config.js` öffnen, auf das Stift-Symbol (**Edit**) klicken und beide Werte zwischen die Anführungszeichen setzen:

   ```js
   window.WICHTELWEG_CONFIG = {
     supabaseUrl: 'https://abcdefgh.supabase.co',
     supabaseKey: 'sb_publishable_…'
   };
   ```

   Die Zeile `zeitraum` ist nur der Ersatztext, falls die Datenbank keinen Text liefert. Ändern kannst du den Text bequemer direkt in der Karte (siehe «Titel und Text unter dem Titel ändern»).

   Dieser Schlüssel ist öffentlich und darf in der Karte stehen. **Niemals** den «secret» oder «service_role» Key eintragen.
3. **Commit changes** klicken. Alternativ schickst du mir die beiden Werte, und ich trage sie ein.

## Schritt 3: Mit Cloudflare Pages verbinden (automatisch aus GitHub)

1. Auf [cloudflare.com](https://dash.cloudflare.com/sign-up) ein kostenloses Konto anlegen.
2. Im Dashboard **Workers & Pages → Create application → Pages → Import an existing Git repository** wählen und GitHub verbinden. Dabei nur dieses Repository freigeben.
3. Repository `Schoren-Map` auswählen und die Einstellungen so setzen:
   - **Framework preset:** None
   - **Build command:** leer lassen
   - **Build output directory:** `public`
4. **Save and Deploy**. Die Karte ist danach unter `<projektname>.pages.dev` erreichbar.
5. Prüfen:
   - Menü oben links öffnen, «Anmelden (Organisation)», ein Haus antippen und **Hinzufügen**.
   - In einem anderen Browser kontrollieren, dass es rot erscheint.

**Spätere Änderungen an der Karte:** Jede Änderung im Branch `main` wird automatisch veröffentlicht, nach etwa einer Minute ist sie online. Eine fehlerhafte Version lässt sich bei Cloudflare unter **Deployments** mit **Rollback** zurücknehmen.

**Häuser ein- und austragen** geht jederzeit direkt auf der Karte, ohne GitHub.

## Titel und Text unter dem Titel ändern

Nach dem Anmelden erscheinen im Menü oben die Felder **Titel** (z. B. «Wichtelweg») und **Text unter dem Titel** (z. B. «1. bis 24. Dezember, täglich ab 17 Uhr»). Anpassen und **Speichern** klicken. Die Änderung ist sofort für alle sichtbar.

**Einmalig nötig** (auch erneut, falls du die Ergänzung schon für den Text allein ausgeführt hast): In Supabase unter **SQL Editor → New query** den Inhalt von `supabase/ergaenzung-einstellungen.sql` einfügen und **Run** klicken. Bis dahin zeigt die Karte den Text aus `public/config.js`, und Speichern im Menü meldet einen Hinweis.

## Datum und Zeit pro Haus

Wenn ein Haus aufgenommen ist, erscheinen im Popup zusätzlich:

- **Datum** mit Auswahl **Ab** oder **Am**, Eingabe als TT.MM.JJ (z. B. `05.12.26`; `5.12.` geht auch)
- **Zeit von** und **bis**, Eingabe als HH.MM (z. B. `17.30`; `17` geht auch)

Alle Felder sind freiwillig. Besucher sehen nur, was ausgefüllt ist, z. B. «am 05.12.26, 17.00–20.30 Uhr» oder «ab 01.12.26, jeweils ab 18.30 Uhr».

**Aktiv oder noch nicht:** Ein Haus ist aktiv, sobald sein Datum erreicht ist (bei «Ab») bzw. genau an seinem Tag (bei «Am»); ohne Datum ist es immer aktiv. Aktive Häuser sind kräftig eingefärbt, die übrigen teilnehmenden Häuser hell mit gestricheltem Rand. Die Uhrzeit zählt dabei nicht.

**Einmalig nötig:** In Supabase unter **SQL Editor → New query** den Inhalt von `supabase/ergaenzung-datum-zeit.sql` einfügen und **Run** klicken. Falls du eine frühere Fassung schon ausgeführt hast, einfach nochmals ausführen: Bestehende Einträge bleiben erhalten, neu kommt die Auswahl «Am» dazu.

## Nikolaus-Route

Unter `/nikolaus` (z. B. `https://schoren.kovacevic.sg/nikolaus`) liegt eine zweite Karte für die Route des Nikolaus. Sie nutzt dieselbe Datenbank und dieselben Konten wie der Wichtelweg.

- **Öffentlich lesbar:** Besucher sehen Stopps, Reihenfolge, Zeiten und Route, aber keine Notizen. Bearbeiten können nur angemeldete Konten. Wer schon beim Wichtelweg angemeldet ist, ist es hier auch (gleiche Adresse vorausgesetzt).
- **Stopp hinzufügen:** Haus antippen → **Zur Route**. Der Stopp kommt ans Ende der Route.
- **Reihenfolge:** im Popup unter **Stopp Nr.** oder in der Liste mit ▲ / ▼.
- **Zeit und Notiz:** im Popup, Zeit als HH.MM (z. B. `17.30`).
- **Weg:** Die Karte zeichnet den kürzesten Fussweg entlang Strassen und Fusswegen (ohne Treppen) und schätzt Distanz und Gehzeit. Die Liste warnt, wenn zwischen zwei Stopps weniger Zeit eingeplant ist als der Weg dauert. Eine gepunktete Linie bedeutet: kein Weg im Netz gefunden, Luftlinie.
- **Liste für Excel** lädt die Route als CSV herunter.
- **Live unterwegs:** Angemeldet tippt der Nikolaus nach jedem Besuch auf **Erledigt** (in der Liste oder im Popup). Alle sehen dann, welche Stopps besucht sind, welcher als Nächstes kommt und um wie viel er früher oder später dran ist; die Zeiten der folgenden Stopps verschieben sich entsprechend. Die Seite lädt alle 30 Sekunden nach, solange sie offen ist. Nach dem Anlass oder einem Probelauf setzt **Erledigt-Häkchen zurücksetzen** alles zurück. Einmalig nötig: `supabase/nikolaus-live.sql` in Supabase ausführen.

**Einmalig nötig:** In Supabase unter **SQL Editor → New query** den Inhalt von `supabase/nikolaus.sql` einfügen und **Run** klicken. Für die öffentliche Anzeige danach zusätzlich `supabase/nikolaus-oeffentlich.sql` ausführen. Ohne dieses zweite Skript sehen Besucher nur den Anmeldeknopf.

## Schritt 4: In die Jimdo-Seite einbetten

1. In Jimdo die gewünschte Seite öffnen (z. B. eine neue Unterseite «Wichtelweg» unter «Aktuell 2026»).
2. **Inhalt hinzufügen → Weitere Inhalte & Add-ons → Widget/HTML**.
3. Den Inhalt von `jimdo-einbettung.html` einfügen und darin `wichtelweg-schoren` durch euren tatsächlichen Projektnamen ersetzen.
4. Speichern und die Seite auf Computer und Handy ansehen.

Hinweise zur Einbettung:

- Oben rechts in der eingebetteten Karte erscheint ein Knopf für die **Vollbild-Ansicht**. Unterwegs ist das auf dem Handy angenehmer.
- Für den QR-Code auf dem Flyer entweder die Jimdo-Seite oder direkt die `pages.dev`-Adresse verwenden. Für Leute unterwegs empfehle ich die direkte Adresse.
- **Zum Bearbeiten** besser die direkte `pages.dev`-Adresse öffnen, nicht die Jimdo-Seite. Manche Browser (v. a. Safari) merken sich die Anmeldung in eingebetteten Seiten nicht.
- Falls Jimdo das Element «Widget/HTML» in eurem Abo nicht anbietet: einfach einen normalen Link oder Knopf auf die `pages.dev`-Adresse setzen.

---

## Gut zu wissen

- **Kosten:** Supabase und Cloudflare Pages sind in den Gratis-Tarifen kostenlos. Ein Supabase-Gratisprojekt wird pausiert, wenn es längere Zeit (rund eine Woche) nicht genutzt wird. Vor dem nächsten Wichtelweg im Supabase-Dashboard wieder aktivieren.
- **Was gespeichert wird:** Nur die Adress-Kennung (EGAID) der teilnehmenden Häuser und euer Hinweistext. Keine Namen und keine Besucherdaten. Der Standort im Knopf «Mein Standort» bleibt auf dem Handy der Besucher und wird nirgends übertragen.
- **Sicherheit:** Lesen darf jede und jeder, ändern nur die angelegten Konten. Das regelt die Datenbank selbst, nicht nur die Karte.
- **Datenstand:** Adressen und Strassen sind amtliche Daten von swisstopo, Stand 3. November 2026. Die Hausumrisse sind von 2022 (swissBUILDINGS3D). Schorenstrasse 42 fehlt dort und ist aus dem Plan der amtlichen Vermessung nachgezeichnet (Genauigkeit etwa ±1 m).
