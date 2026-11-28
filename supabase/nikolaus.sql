-- Nikolaus-Route Schoren: Tabelle für die Stopps
-- Einmal ausführen in Supabase: SQL Editor → New query → alles einfügen → Run.
-- Kann gefahrlos mehrmals ausgeführt werden. Die Wichtelweg-Tabellen bleiben unberührt.

-- Ein Eintrag pro Stopp (EGAID aus dem amtlichen Gebäudeadressverzeichnis)
create table if not exists public.nikolaus_stopps (
  egaid         bigint primary key,
  reihenfolge   integer not null check (reihenfolge > 0),
  zeit          time,
  notiz         text not null default '' check (char_length(notiz) <= 200),
  geaendert_am  timestamptz not null default now(),
  geaendert_von uuid default auth.uid()
);

alter table public.nikolaus_stopps enable row level security;

-- Nur angemeldete Konten sehen und bearbeiten die Route. Besucher (anon) sehen nichts.
revoke all on table public.nikolaus_stopps from anon, authenticated;
grant select, insert, update, delete on table public.nikolaus_stopps to authenticated;

drop policy if exists "Angemeldete duerfen Route lesen" on public.nikolaus_stopps;
drop policy if exists "Angemeldete duerfen Stopps einfuegen" on public.nikolaus_stopps;
drop policy if exists "Angemeldete duerfen Stopps aendern" on public.nikolaus_stopps;
drop policy if exists "Angemeldete duerfen Stopps loeschen" on public.nikolaus_stopps;

create policy "Angemeldete duerfen Route lesen" on public.nikolaus_stopps
  for select to authenticated using (true);
create policy "Angemeldete duerfen Stopps einfuegen" on public.nikolaus_stopps
  for insert to authenticated with check (true);
create policy "Angemeldete duerfen Stopps aendern" on public.nikolaus_stopps
  for update to authenticated using (true) with check (true);
create policy "Angemeldete duerfen Stopps loeschen" on public.nikolaus_stopps
  for delete to authenticated using (true);

create or replace function public.nikolaus_stopps_geaendert()
returns trigger language plpgsql set search_path = '' as $$
begin
  new.geaendert_am := pg_catalog.now();
  new.geaendert_von := auth.uid();
  return new;
end $$;

drop trigger if exists nikolaus_stopps_geaendert on public.nikolaus_stopps;
create trigger nikolaus_stopps_geaendert
  before insert or update on public.nikolaus_stopps
  for each row execute function public.nikolaus_stopps_geaendert();
