create table if not exists public.pixora_customers (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 name text not null, phone text not null, note text, unique(user_id,phone)
);
alter table public.pixora_customers enable row level security;
grant select, insert, update, delete on public.pixora_customers to authenticated;
drop policy if exists own_rows on public.pixora_customers;
create policy own_rows on public.pixora_customers for all to authenticated using (user_id=auth.uid()) with check (user_id=auth.uid());
create table if not exists public.pixora_expenses (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 title text not null, amount numeric(12,2) not null check (amount>0), spent_on date not null
);
alter table public.pixora_expenses enable row level security;
grant select, insert, update, delete on public.pixora_expenses to authenticated;
drop policy if exists own_rows on public.pixora_expenses;
create policy own_rows on public.pixora_expenses for all to authenticated using (user_id=auth.uid()) with check (user_id=auth.uid());
create table if not exists public.pixora_favourites (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 pose text not null, unique(user_id,pose)
);
alter table public.pixora_favourites enable row level security;
grant select, insert, update, delete on public.pixora_favourites to authenticated;
drop policy if exists own_rows on public.pixora_favourites;
create policy own_rows on public.pixora_favourites for all to authenticated using (user_id=auth.uid()) with check (user_id=auth.uid());
