-- Fit-Boubaker Fitness — Supabase schema
-- Run once in the Supabase SQL editor (Dashboard → SQL → New query).

create extension if not exists pgcrypto;

-- ---------------------------------------------------------------- members
create table if not exists public.members (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  first_name text not null,
  last_name text not null,
  phone text not null,
  email text,
  birth_date date,
  gender text,
  blood_type text,
  height numeric,
  weight numeric,
  chronic_disease boolean not null default false,
  subscription_type text not null default 'monthly'
    check (subscription_type in ('monthly', 'quarterly', 'yearly')),
  group_name text,
  price numeric not null default 0,
  payment_date date,
  payment_period text,
  subscription_start date not null default current_date,
  subscription_end date not null,
  status text not null default 'active'
    check (status in ('active', 'expired', 'suspended')),
  is_paid boolean not null default false,
  notes text,
  subscription_history jsonb not null default '[]'::jsonb
);

create index if not exists idx_members_status on public.members(status);
create index if not exists idx_members_end on public.members(subscription_end);
create index if not exists idx_members_phone on public.members(phone);

-- --------------------------------------------------------------- payments
create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  member_id uuid not null references public.members(id) on delete cascade,
  amount numeric not null default 0,
  paid_at timestamptz not null default now(),
  method text not null default 'cash',
  note text
);
create index if not exists idx_payments_member on public.payments(member_id);
create index if not exists idx_payments_date on public.payments(paid_at);

-- ------------------------------------------------------------- attendance
create table if not exists public.attendance (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  member_id uuid not null references public.members(id) on delete cascade,
  checked_at timestamptz not null default now(),
  note text
);
create index if not exists idx_attendance_member on public.attendance(member_id);
create index if not exists idx_attendance_date on public.attendance(checked_at);

-- ---------------------------------------------------------- weight_entries
create table if not exists public.weight_entries (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  member_id uuid not null references public.members(id) on delete cascade,
  weight numeric not null,
  recorded_at timestamptz not null default now(),
  note text
);
create index if not exists idx_weight_member on public.weight_entries(member_id);

-- ---------------------------------------------------------- device_tokens
-- user_id stores auth.jwt()->>'sub'. For Firebase Third-Party Auth this is
-- the Firebase UID (text), not a Supabase auth.users UUID.
create table if not exists public.device_tokens (
  token text primary key,
  user_id text,
  platform text not null default 'android',
  updated_at timestamptz not null default now()
);

-- ------------------------------------------------------------------- RLS
alter table public.members enable row level security;
alter table public.payments enable row level security;
alter table public.attendance enable row level security;
alter table public.weight_entries enable row level security;
alter table public.device_tokens enable row level security;

-- Single-admin app: any authenticated Supabase user has full access.
-- If you later add staff accounts, restrict with a profiles.role check.
drop policy if exists "authenticated full access" on public.members;
create policy "authenticated full access" on public.members
  for all to authenticated using (true) with check (true);

drop policy if exists "authenticated full access" on public.payments;
create policy "authenticated full access" on public.payments
  for all to authenticated using (true) with check (true);

drop policy if exists "authenticated full access" on public.attendance;
create policy "authenticated full access" on public.attendance
  for all to authenticated using (true) with check (true);

drop policy if exists "authenticated full access" on public.weight_entries;
create policy "authenticated full access" on public.weight_entries
  for all to authenticated using (true) with check (true);

drop policy if exists "authenticated own tokens" on public.device_tokens;
create policy "authenticated own tokens" on public.device_tokens
  for all to authenticated
  using ((auth.jwt()->>'sub') = user_id)
  with check ((auth.jwt()->>'sub') = user_id);

-- Keep updated_at fresh on every write.
create or replace function public.touch_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end $$;

drop trigger if exists trg_members_updated on public.members;
create trigger trg_members_updated before update on public.members
  for each row execute function public.touch_updated_at();
