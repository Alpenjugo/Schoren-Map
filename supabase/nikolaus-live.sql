-- Nikolaus-Route: Stopps als erledigt markieren («live» sehen, wo der Nikolaus ist)
-- Einmal ausführen in Supabase: SQL Editor → New query → alles einfügen → Run.
-- Voraussetzung: supabase/nikolaus.sql (und für Besucher nikolaus-oeffentlich.sql) wurde schon ausgeführt.
-- Kann gefahrlos mehrmals ausgeführt werden.

-- Zeitpunkt, zu dem ein Stopp als erledigt markiert wurde (leer = noch offen)
alter table public.nikolaus_stopps add column if not exists erledigt_am timestamptz;

-- Angemeldete Konten dürfen die Spalte bereits lesen und ändern (Rechte gelten für die ganze Tabelle).
-- Besucher dürfen sie lesen, damit sie sehen, wo der Nikolaus gerade ist:
grant select (erledigt_am) on table public.nikolaus_stopps to anon;
