create table if not exists public.pixora_profiles (
 user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
 studio_name text, photographer_name text not null, city text,
 published boolean not null default false
);
create table if not exists public.pixora_photo_favs (
 user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 path text not null, primary key (user_id, path)
);
create table if not exists public.pixora_requests (
 id uuid primary key default gen_random_uuid(),
 from_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 to_id uuid not null references auth.users(id) on delete cascade,
 from_name text not null, to_name text not null, message text not null,
 status text not null default 'pending', phone text,
 unique (from_id, to_id)
);
alter table public.pixora_profiles enable row level security;
alter table public.pixora_photo_favs enable row level security;
alter table public.pixora_requests enable row level security;
revoke all on public.pixora_profiles, public.pixora_photo_favs, public.pixora_requests from anon, authenticated;
grant select, insert, update on public.pixora_profiles to authenticated;
grant select, insert, delete on public.pixora_photo_favs to authenticated;
grant select, insert, delete on public.pixora_requests to authenticated;
grant update (status, phone) on public.pixora_requests to authenticated;
drop policy if exists own_profile on public.pixora_profiles;
create policy own_profile on public.pixora_profiles for all to authenticated using (user_id=auth.uid()) with check (user_id=auth.uid());
drop policy if exists own_favs on public.pixora_photo_favs;
create policy own_favs on public.pixora_photo_favs for all to authenticated using (user_id=auth.uid()) with check (user_id=auth.uid());
drop policy if exists see_requests on public.pixora_requests;
create policy see_requests on public.pixora_requests for select to authenticated using (auth.uid() in (from_id,to_id));
drop policy if exists send_request on public.pixora_requests;
create policy send_request on public.pixora_requests for insert to authenticated with check (from_id=auth.uid() and to_id<>auth.uid() and status='pending' and phone is null);
drop policy if exists answer_request on public.pixora_requests;
create policy answer_request on public.pixora_requests for update to authenticated using (to_id=auth.uid()) with check (to_id=auth.uid());
drop policy if exists remove_request on public.pixora_requests;
create policy remove_request on public.pixora_requests for delete to authenticated using (from_id=auth.uid());
create or replace function public.pixora_explore()
returns table (owner uuid, studio_name text, photographer_name text, city text, path text)
language sql security definer set search_path = '' as $$
 select p.user_id, p.studio_name, p.photographer_name, p.city, o.name
 from public.pixora_profiles p
 join storage.objects o on o.bucket_id='pixora-portfolio' and split_part(o.name,'/',1)=p.user_id::text
 where p.published and auth.uid() is not null
 order by o.created_at desc limit 300
$$;
revoke all on function public.pixora_explore() from public, anon;
grant execute on function public.pixora_explore() to authenticated;
