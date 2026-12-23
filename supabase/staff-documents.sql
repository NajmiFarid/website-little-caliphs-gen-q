-- Jalankan sekali dalam SQL Editor projek Supabase GenQ.
-- Bucket private: fail hanya boleh dicapai melalui polisi di bawah.
insert into storage.buckets (id, name, public, allowed_mime_types)
values ('staff-documents', 'staff-documents', false, array['application/pdf'])
on conflict (id) do update
set public = false,
    allowed_mime_types = array['application/pdf'];

drop policy if exists "Staf aktif boleh lihat PDF staf" on storage.objects;
create policy "Staf aktif boleh lihat PDF staf"
  on storage.objects
  for select
  to authenticated
  using (
    bucket_id = 'staff-documents'
    and exists (
      select 1
      from public.staff_profiles p
      where p.user_id = auth.uid()
        and p.is_active = true
        and p.role in ('staff', 'editor')
    )
  );

drop policy if exists "Editor boleh muat naik PDF staf" on storage.objects;
create policy "Editor boleh muat naik PDF staf"
  on storage.objects
  for insert
  to authenticated
  with check (
    bucket_id = 'staff-documents'
    and exists (
      select 1
      from public.staff_profiles p
      where p.user_id = auth.uid()
        and p.is_active = true
        and p.role = 'editor'
    )
  );

drop policy if exists "Editor boleh kemas kini PDF staf" on storage.objects;
create policy "Editor boleh kemas kini PDF staf"
  on storage.objects
  for update
  to authenticated
  using (
    bucket_id = 'staff-documents'
    and exists (
      select 1
      from public.staff_profiles p
      where p.user_id = auth.uid()
        and p.is_active = true
        and p.role = 'editor'
    )
  )
  with check (
    bucket_id = 'staff-documents'
    and exists (
      select 1
      from public.staff_profiles p
      where p.user_id = auth.uid()
        and p.is_active = true
        and p.role = 'editor'
    )
  );

drop policy if exists "Editor boleh padam PDF staf" on storage.objects;
create policy "Editor boleh padam PDF staf"
  on storage.objects
  for delete
  to authenticated
  using (
    bucket_id = 'staff-documents'
    and exists (
      select 1
      from public.staff_profiles p
      where p.user_id = auth.uid()
        and p.is_active = true
        and p.role = 'editor'
    )
  );
