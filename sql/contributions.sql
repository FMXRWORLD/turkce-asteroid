-- contributions: voice, art, photo, translation, test, dialect, recruit. Run once in the Supabase SQL editor.
create table if not exists contributions (id uuid primary key default gen_random_uuid(), user_id uuid references auth.users, kind text check (kind in ('voice','art','photo','translation','test','dialect','recruit')), title text, file_path text, licence text default 'CC-BY-4.0', consent boolean not null default false, consent_at timestamptz, status text default 'pending', credit_name text, region text, created_at timestamptz default now());
alter table contributions enable row level security;
create policy contrib_insert on contributions for insert to authenticated with check (user_id = auth.uid() and consent);
create policy contrib_read_own on contributions for select to authenticated using (user_id = auth.uid() or exists (select 1 from admins a where a.user_id = auth.uid()));
create policy contrib_read_public on contributions for select to anon using (status = 'approved');
create policy contrib_admin_update on contributions for update to authenticated using (exists (select 1 from admins a where a.user_id = auth.uid()));
grant select on contributions to anon; grant select, insert, update on contributions to authenticated; grant select on admins to authenticated;
insert into storage.buckets (id, name, public) values ('contributions', 'contributions', false) on conflict do nothing;
create policy contrib_files_insert on storage.objects for insert to authenticated with check (bucket_id = 'contributions' and (storage.foldername(name))[1] = auth.uid()::text);