-- QRSH foundation schema — VERSION-CONTROLLED TEMPLATE ONLY.
-- STATUS: PROPOSAL. This migration has NOT been applied to any database.
-- No Supabase project, table, bucket, branch or credential was created.
-- No financial tables or money columns are included in Sprint 0.

begin;

-- Updated-at helper (idempotent template definition).
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- User profile: one row per Supabase Auth user.
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text check (char_length(display_name) between 1 and 120),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

-- QR library item. Payload is text only in Sprint 0; no image storage,
-- scanning state, merchant data or financial data is modelled.
create table if not exists public.qr_items (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users (id) on delete cascade,
  title text not null check (char_length(title) between 1 and 120),
  payload text not null check (char_length(payload) between 1 and 4096),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists qr_items_owner_created_idx
  on public.qr_items (owner_id, created_at desc);

drop trigger if exists qr_items_set_updated_at on public.qr_items;
create trigger qr_items_set_updated_at
before update on public.qr_items
for each row execute function public.set_updated_at();

-- Row Level Security: every user may access only their own rows.
alter table public.profiles enable row level security;
alter table public.qr_items enable row level security;

drop policy if exists profiles_select_own on public.profiles;
create policy profiles_select_own
  on public.profiles for select to authenticated
  using (auth.uid() = id);

drop policy if exists profiles_insert_own on public.profiles;
create policy profiles_insert_own
  on public.profiles for insert to authenticated
  with check (auth.uid() = id);

drop policy if exists profiles_update_own on public.profiles;
create policy profiles_update_own
  on public.profiles for update to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

drop policy if exists qr_items_select_own on public.qr_items;
create policy qr_items_select_own
  on public.qr_items for select to authenticated
  using (auth.uid() = owner_id);

drop policy if exists qr_items_insert_own on public.qr_items;
create policy qr_items_insert_own
  on public.qr_items for insert to authenticated
  with check (auth.uid() = owner_id);

drop policy if exists qr_items_update_own on public.qr_items;
create policy qr_items_update_own
  on public.qr_items for update to authenticated
  using (auth.uid() = owner_id)
  with check (auth.uid() = owner_id);

drop policy if exists qr_items_delete_own on public.qr_items;
create policy qr_items_delete_own
  on public.qr_items for delete to authenticated
  using (auth.uid() = owner_id);

commit;
