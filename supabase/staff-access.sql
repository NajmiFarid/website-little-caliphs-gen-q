-- Jalankan sekali dalam Supabase SQL Editor selepas projek dibuat.
-- Masukkan pengguna melalui Supabase Auth, kemudian tambah profil mereka di sini.
create table if not exists public.staff_profiles (
  user_id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null,
  role text not null check (role in ('staff', 'editor')),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.staff_profiles enable row level security;

drop policy if exists "Staff boleh lihat profil sendiri" on public.staff_profiles;
create policy "Staff boleh lihat profil sendiri"
  on public.staff_profiles
  for select
  to authenticated
  using (auth.uid() = user_id and is_active = true);

-- Akaun pengguna/profile dibuat oleh pentadbir melalui dashboard Supabase.
-- Polisi ini sengaja tidak membenarkan pengguna mengubah peranan sendiri.
