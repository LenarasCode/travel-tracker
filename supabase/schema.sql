-- Travel Tracker: выполните в Supabase SQL Editor (одним скриптом).
-- 1. Authentication → Providers → включите Anonymous sign-in.
-- 2. Storage → создайте bucket place-photos (public) или выполните блок STORAGE ниже.

-- Таблица мест
create table if not exists public.places (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  title text not null,
  notes text,
  visited_at timestamptz,
  planned_for timestamptz,
  latitude double precision not null,
  longitude double precision not null,
  photo_url text,
  is_visited boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.places enable row level security;

drop policy if exists "places_select_own" on public.places;
drop policy if exists "places_insert_own" on public.places;
drop policy if exists "places_update_own" on public.places;
drop policy if exists "places_delete_own" on public.places;

create policy "places_select_own"
  on public.places for select
  using (auth.uid() = user_id);

create policy "places_insert_own"
  on public.places for insert
  with check (auth.uid() = user_id);

create policy "places_update_own"
  on public.places for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "places_delete_own"
  on public.places for delete
  using (auth.uid() = user_id);

-- STORAGE: публичный bucket для фото
insert into storage.buckets (id, name, public)
values ('place-photos', 'place-photos', true)
on conflict (id) do update set public = excluded.public;

drop policy if exists "place_photos_public_read" on storage.objects;
drop policy if exists "place_photos_insert_own" on storage.objects;
drop policy if exists "place_photos_update_own" on storage.objects;
drop policy if exists "place_photos_delete_own" on storage.objects;

create policy "place_photos_public_read"
  on storage.objects for select
  using (bucket_id = 'place-photos');

create policy "place_photos_insert_own"
  on storage.objects for insert
  with check (
    bucket_id = 'place-photos'
    and auth.role() = 'authenticated'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "place_photos_update_own"
  on storage.objects for update
  using (
    bucket_id = 'place-photos'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "place_photos_delete_own"
  on storage.objects for delete
  using (
    bucket_id = 'place-photos'
    and (storage.foldername(name))[1] = auth.uid()::text
  );
