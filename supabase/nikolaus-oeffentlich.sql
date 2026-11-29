-- Nikolaus-Route öffentlich anzeigen (ohne Anmeldung)
-- Einmal ausführen in Supabase: SQL Editor → New query → alles einfügen → Run.
-- Voraussetzung: supabase/nikolaus.sql wurde schon ausgeführt.
--
-- Besucher dürfen nur LESEN, und nur Stopp, Reihenfolge und Zeit.
-- Die Notiz bleibt für Besucher gesperrt. Ändern dürfen weiterhin nur angemeldete Konten.
-- Achtung: Wird nikolaus.sql später nochmals ausgeführt, ist die Route wieder privat;
-- dann dieses Skript erneut ausführen.

grant select (egaid, reihenfolge, zeit) on table public.nikolaus_stopps to anon;

drop policy if exists "Alle duerfen Route lesen" on public.nikolaus_stopps;
create policy "Alle duerfen Route lesen" on public.nikolaus_stopps
  for select to anon using (true);

-- Rückgängig machen (Route wieder nur für Angemeldete):
--   revoke select on table public.nikolaus_stopps from anon;
--   drop policy if exists "Alle duerfen Route lesen" on public.nikolaus_stopps;
